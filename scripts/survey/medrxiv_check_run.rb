# Outside checks for one medRxiv survey read run, and the bookkeeping for the counting rule.
#
# Derived from check_run.rb (bioRxiv Q3), with the defect recorded on 2026-10-15 fixed: a position the
# Workflow tool ran more than once (a read cut by a usage limit and retried) now keeps every transcript,
# not only the last one read from disk. Three outcomes per position, decided from transcripts:
#
#   fallback     any response from a real model other than the registered one  -> excluded, never re-read
#   interrupted  more than one transcript, or a `<synthetic>` usage-limit notice -> set aside, re-read at
#                the same position in a fresh run (the operator's 2026-10-14 option C, pre-registered here)
#   valid        otherwise, if the report passes every check
#
# Counting rule (pre-registration medRxiv 2025 v1.0 §4): the reported set is the first TARGET valid
# positions in draw order. Valid reads beyond that are kept as surplus and not counted.
#
#   ruby medrxiv_check_run.rb --transcripts DIR [--transcripts DIR2 ...] --items survey_medrxiv_2025/medrxiv_order.json \
#        --positions 1-1020 --tree survey_medrxiv_2025/by_paper --date 2026-11-03 --label mx1 \
#        [--date-alt 2026-11-04] [--quarantine survey_medrxiv_2025/model_fallback_quarantine] [--target 1000]
require 'json'
require 'digest'
require 'fileutils'
require 'optparse'
require 'json_schemer'

ROOT = File.dirname(File.expand_path(__FILE__))
SCHEMA = File.join(ROOT, 'survey_medrxiv_2025', 'report_schema_v0_2_5.json')
RUBRIC = '4024d4d8817abb0feb76ca9e91effcb11fcea53b1caae2a2ee4efc985e4ca3b1'
MODEL = 'claude-opus-5-5'
SYNTHETIC = '<synthetic>'
ASSESSOR = 'claude (stage1 subagent, rater3) + masaomi'

o = { target: 1000, tx: [], dates: [] }
OptionParser.new do |p|
  p.on('--transcripts DIR') { |v| o[:tx] << v }
  p.on('--items FILE') { |v| o[:items] = v }
  p.on('--positions SPEC', 'e.g. 1-1020') { |v| o[:pos] = v }
  p.on('--tree DIR') { |v| o[:tree] = v }
  p.on('--date DATE') { |v| o[:dates] << v }
  p.on('--date-alt DATE', 'a run that crosses midnight writes two dates') { |v| o[:dates] << v }
  p.on('--label LABEL') { |v| o[:label] = v }
  p.on('--quarantine DIR') { |v| o[:q] = v }
  p.on('--target N', Integer) { |v| o[:target] = v }
end.parse!
abort 'missing --transcripts' if o[:tx].empty?
abort 'missing --date' if o[:dates].empty?
%i[items pos tree label].each { |k| abort "missing --#{k}" unless o[k] }

positions = o[:pos].split(',').flat_map { |r| a, b = r.split('-').map(&:to_i); (a..(b || a)).to_a }
order = JSON.parse(File.read(o[:items]))
by_idx = order.to_h { |x| [x['idx'], x] }
schema = JSONSchemer.schema(JSON.parse(File.read(SCHEMA)))
tree_abs = File.expand_path(o[:tree])

# --- transcripts: every attempt per position, model per response, isolation ------------
agents = {}
o[:tx].flat_map { |d| Dir.glob(File.join(d, 'agent-*.jsonl')) }.sort.each do |f|
  meta = f.sub(/\.jsonl\z/, '.meta.json')
  next unless File.exist?(meta)
  desc = JSON.parse(File.read(meta))['description'].to_s
  pos = desc[/pos-(\d+)/, 1]&.to_i or next
  own = by_idx[pos] && by_idx[pos]['safe_id']
  a = (agents[pos] ||= { 'attempts' => 0, 'transcripts' => [], 'models' => Hash.new(0), 'refusals' => 0, 'isolation_hits' => [] })
  a['attempts'] += 1
  a['transcripts'] << f
  seen = {}
  File.foreach(f) do |line|
    m = JSON.parse(line) rescue next
    if m['type'] == 'assistant'
      a['refusals'] += 1 if m.dig('message', 'stop_reason') == 'refusal'
      id = m.dig('message', 'id')
      unless id && seen[id]
        seen[id] = true if id
        a['models'][m.dig('message', 'model')] += 1
      end
    end
    content = m.dig('message', 'content')
    next unless content.is_a?(Array)
    content.each do |c|
      next unless c.is_a?(Hash) && c['type'] == 'tool_use'
      s = JSON.generate(c['input'])
      other_tree = s.scan(%r{#{Regexp.escape(tree_abs)}/([0-9A-Za-z_.\-]+)}).flatten
                    .map { |x| x.sub(/\.+\z/, '') }.reject { |x| x == own }
      if s =~ %r{survey_v1_1|survey_q3_2025|repro_survey_2026_07/collection|model_fallback_quarantine} || !other_tree.empty? ||
         (c['name'] == 'Bash' && c.dig('input', 'command').to_s =~ /(^|[;&|\s])(grep\s+-\w*[rR]|rg\s|find\s+\/(Users|$))/)
        a['isolation_hits'] << s[0, 160]
      end
    end
  end
end

# --- per position: fallback / interrupted / report checks -----------------------------
bad = Hash.new { |h, k| h[k] = [] }
fallback = []; interrupted = []; valid = []
positions.each do |pos|
  it = by_idx[pos] or (bad[:unknown_position] << pos; next)
  s = it['safe_id']; dir = File.join(o[:tree], s); f = File.join(dir, "#{s}__stage1__v0.2.5__rater3.json")
  ag = agents[pos]
  bad[:no_transcript] << pos unless ag
  bad[:isolation] << pos if ag && !ag['isolation_hits'].empty?
  other = ag ? ag['models'].reject { |m, _| m == MODEL || m == SYNTHETIC } : {}
  if !other.empty?
    fallback << { 'position' => pos, 'safe_id' => s, 'title' => it['title'].to_s[0, 110],
                  'other_model_responses' => other, 'refusals' => ag['refusals'] }
    next
  end
  if ag && (ag['attempts'] > 1 || ag['models'].key?(SYNTHETIC))
    interrupted << { 'position' => pos, 'safe_id' => s, 'attempts' => ag['attempts'],
                     'synthetic_notices' => ag['models'][SYNTHETIC] }
    next
  end
  unless File.exist?(f)
    bad[:missing_report] << pos
    next
  end
  r = JSON.parse(File.read(f))
  probs = []
  probs << :schema unless schema.validate(r).none?
  l = r.dig('assessor_stack', 'llm') || {}
  probs << :assessor_stack unless l['model'] == MODEL && l['effort'] == 'xhigh' && l['provider'] == 'claude_code'
  probs << :id_or_date unless r['assessor_id'] == ASSESSOR && o[:dates].include?(r['assessed_at'])
  probs << :canonical_id unless r.dig('canonical_id', 'value') == it['canonical_id']
  b1 = Digest::SHA256.hexdigest([r.dig('canonical_id', 'value'), r['rubric_hash'], r['assessor_id'], r['assessed_at']].join('|'))
  probs << :b1_hash unless b1 == r.dig('manifest', 'b1_manifest_hash')
  probs << :rubric unless r['rubric_hash'] == RUBRIC
  probs << :signed unless r.dig('human_signoff', 'signed') == false
  probs << :fetch_manifest unless File.exist?(File.join(dir, 'fetch_manifest.json'))
  probs.each { |k| bad[k] << pos }
  valid << pos if probs.empty? && ag && ag['isolation_hits'].empty?
end

# --- quarantine: fallbacks are excluded, interrupted reads are set aside for a re-read --
moved = { 'fallback' => [], 'interrupted' => [] }
if o[:q]
  { 'fallback' => fallback, 'interrupted' => interrupted }.each do |kind, list|
    next if list.empty?
    qdir = File.join(o[:q], "#{kind}_#{o[:label]}")
    FileUtils.mkdir_p(qdir)
    list.each do |x|
      src = File.join(o[:tree], x['safe_id'])
      next unless Dir.exist?(src)
      FileUtils.mv(src, File.join(qdir, x['safe_id']))
      moved[kind] << x
    end
  end
  readme = File.join(o[:q], 'README.json')
  doc = File.exist?(readme) ? JSON.parse(File.read(readme)) : {}
  doc[o[:label]] = { 'transcripts' => o[:tx], 'fallback' => moved['fallback'], 'interrupted' => moved['interrupted'] }
  File.write(readme, JSON.pretty_generate(doc) + "\n")
end

# --- counting rule (tree-wide, after the moves above) -----------------------------------
# Pass the transcripts of ONE run only: a re-read run's transcripts together with the original run's
# would make every re-read position look interrupted again.
idx_of = order.to_h { |x| [x['safe_id'], x['idx']] }
tree_positions = Dir.glob(File.join(o[:tree], '*', '*__rater3.json'))
                    .map { |f| idx_of[File.basename(File.dirname(f))] }.compact.sort
counted = tree_positions.first(o[:target])
surplus = tree_positions.drop(o[:target])
reread_in_place = (interrupted.map { |x| x['position'] } + bad.fetch(:missing_report, [])).sort
need = [o[:target] - tree_positions.size - reread_in_place.size, 0].max
quarantined = o[:q] ? Dir.glob(File.join(o[:q], '*', '*')).map { |d| idx_of[File.basename(d)] }.compact : []
max_seen = (positions + tree_positions + quarantined).max || 0
next_positions = order.map { |x| x['idx'] }.select { |i| i > max_seen }.first(need)

models = agents.values.each_with_object(Hash.new(0)) { |a, h| a['models'].each { |m, k| h[m] += k } }
puts JSON.pretty_generate(
  'label' => o[:label], 'positions_checked' => positions.size, 'problems' => bad,
  'model_responses' => models,
  'fallback_reads' => fallback, 'interrupted_reads' => interrupted,
  'quarantined_now' => moved.transform_values { |l| l.map { |x| x['position'] } },
  'valid_in_this_run' => valid.size, 'reports_in_tree' => tree_positions.size, 'target' => o[:target],
  'counted_last_position' => counted.last, 'surplus_positions' => surplus,
  'reread_in_place' => reread_in_place,
  'replacements_needed' => need, 'next_unused_positions' => next_positions)

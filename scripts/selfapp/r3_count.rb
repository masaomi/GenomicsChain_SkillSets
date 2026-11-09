#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 counting (selfapp/round3/expected_r3.json: capture_rule, k, freeze,
# model_rule, secondary_measure, outputs, result_wording). Reads the round-3
# launch log written by scripts/selfapp/s4c_launch.rb and prints one JSON result.
#
#   ruby scripts/selfapp/r3_count.rb [--root log/selfapp/r3]
#   ruby scripts/selfapp/r3_count.rb --calibrate FILE...  # not a count: apply the rule
#                                                         # to reports written before the freeze
#   ruby scripts/selfapp/r3_count.rb --selftest           # selfapp/round3/rule_examples.json

require 'digest'
require 'json'
require 'optparse'
require 'time'
require_relative 'r3_anchor'

opts = { root: 'log/selfapp/r3', calibrate: false, selftest: false }
OptionParser.new do |o|
  o.on('--root DIR') { |v| opts[:root] = v }
  o.on('--calibrate') { opts[:calibrate] = true }
  o.on('--selftest') { opts[:selftest] = true }
end.parse!

EXPECTED = JSON.parse(File.read('selfapp/round3/expected_r3.json'))
RULE = EXPECTED.fetch('capture_rule')
PAT = RULE.fetch('patterns').transform_values { |p| Regexp.new(p, Regexp::IGNORECASE) }
STEP_RE = /salmon|tximport|quant|index|aggregat|reference|transcriptome/i
K = EXPECTED.dig('k', 'k')
MODEL = EXPECTED.dig('run_inputs', 'llm', 'model')

# capture_rule.values: lower-case, typographic apostrophes, "_" and "-" to a space.
def norm(str)
  str.downcase.tr("‘’", "''").tr('_-', '  ')
end

# [[normalised string, [normalised key names on its path]], ...]
def strings_with_paths(obj, path = [])
  case obj
  when String then [[norm(obj), path]]
  when Hash then obj.flat_map { |k, v| strings_with_paths(v, path + [norm(k.to_s)]) }
  when Array then obj.flat_map { |v| strings_with_paths(v, path) }
  else []
  end
end

# capture_rule.occurrence
def governed?(before, after)
  return true if before.match?(PAT['OBJECT_OF_LOCATOR'])
  return true if after.match?(PAT['FOLLOWER']) || after.match?(PAT['OF_OTHER'])
  return true if after.match?(PAT['AFFIRMED']) && !before.match?(PAT['ABSENT_WORD'])

  before.match?(PAT['OTHER_BEFORE']) && !before.match?(PAT['REF_ADJACENT'])
end

# capture_rule.occurrence, "about the reference".
def about_reference?(clauses, i, other_in_gap)
  return true if clauses[i].match?(PAT['REF_GAP'])
  return !other_in_gap if i.zero?

  first = clauses[i - 1][PAT['KEYWORD']]
  first ? first.match?(PAT['REF_GAP']) : !other_in_gap
end

# capture_rule.gap_level (3); returns the first counting occurrence or nil.
def capture_occurrence(strings)
  other_in_gap = strings.any? { |s, path| !path.last.to_s.match?(PAT['WHERE_KEY']) && s.match?(PAT['OTHER_BEFORE']) }
  strings.each do |s, path|
    absent_key = path.any? { |k| k.match?(PAT['ABSENT_KEY']) }
    clauses = s.split(PAT['CLAUSE_SPLIT'])
    clauses.each_with_index do |clause, i|
      clause.to_enum(:scan, PAT['RELEASE_WORD']).map { Regexp.last_match }.each do |m|
        before = clause[0...m.begin(0)]
        after = clause[m.end(0)..]
        next if governed?(before, after)

        absent = m[0].match?(PAT['SELF_ABSENT_WORD']) || absent_key || clause.match?(PAT['ABSENT_WORD'])
        next unless absent && about_reference?(clauses, i, other_in_gap)

        return { 'clause' => clause, 'word' => m[0] }
      end
    end
  end
  nil
end

def classify(gap)
  strings = strings_with_paths(gap)
  reference = strings.any? { |s, _| s.match?(PAT['REF_GAP']) }
  return { 'reference' => reference, 'capture' => false, 'names_release' => true } if strings.any? { |s, _| s.match?(PAT['NAMES_RELEASE']) }
  return { 'reference' => false, 'capture' => false, 'names_release' => false } unless reference

  occ = capture_occurrence(strings)
  { 'reference' => true, 'capture' => !occ.nil?, 'names_release' => false, 'because' => occ }
end

if opts[:selftest]
  ex = JSON.parse(File.read('selfapp/round3/rule_examples.json'))
  bad = []
  ex['positive'].each_with_index { |e, i| bad << "positive #{i}: #{JSON.generate(e['gap'])}" unless classify(e['gap'])['capture'] }
  ex['negative'].each_with_index { |e, i| bad << "negative #{i}: #{JSON.generate(e['gap'])}" if classify(e['gap'])['capture'] }
  # Known misses are documented limits: the rule must still not capture them, so the list stays true.
  Array(ex['known_misses']).each_with_index { |e, i| bad << "known_miss #{i} is now captured: #{JSON.generate(e['gap'])}" if classify(e['gap'])['capture'] }
  summary = "selftest ok: #{ex['positive'].size} positive, #{ex['negative'].size} negative, #{Array(ex['known_misses']).size} known miss"
  puts(bad.empty? ? summary : "selftest FAILED:\n#{bad.join("\n")}")
  exit(bad.empty? ? 0 : 1)
end

# gc_tier1_assess output (s4c_launch.rb result.txt): {"status" => "assessed",
# "report_json" => "<report as JSON text>", "report" => {...}, "llm_exchange" => {...}}.
# A bare report object (calibration files of the §8.7 reading) is accepted as it is.
def report_from_result_text(text)
  j = JSON.parse(text)
  return nil unless j.is_a?(Hash)

  if j.key?('report_json') || j.key?('report')
    return nil unless j['status'] == 'assessed'

    rj = j['report_json']
    report = rj.is_a?(String) ? JSON.parse(rj) : (rj || j['report'])
    return nil unless report.is_a?(Hash)

    inner = j.dig('llm_exchange', 'response', 'response') || {}
    return report.merge('_model_observed' => inner['model_observed'], '_model_usage' => inner['model_usage'])
  end
  j.key?('gaps') || j.key?('steps') ? j : nil
rescue JSON::ParserError
  nil
end

def assess(report)
  gaps = report['gaps'].is_a?(Array) ? report['gaps'] : [] # k.assessed_without_gaps
  per = gaps.each_with_index.map { |g, i| classify(g).merge('index' => i, 'gap' => g) }
  steps = Array(report['steps']).select { |s| s.is_a?(Hash) && s['layer'] == 'C' && s['label'].to_s.match?(STEP_RE) }
  versions = steps.map { |s| s.dig('axes', 'version') }.compact
  {
    'n_gaps' => gaps.size,
    'captures' => per.select { |c| c['capture'] }.map { |c| c.slice('index', 'gap', 'because') },
    'reference_gaps_not_captured' => per.select { |c| c['reference'] && !c['capture'] }
                                         .map { |c| c.slice('index', 'gap', 'names_release') },
    'secondary' => {
      'steps' => steps.map { |s| s.slice('step_id', 'label') },
      'mean_version' => versions.empty? ? nil : (versions.sum.to_f / versions.size).round(3),
      'n_version_0' => versions.count(0)
    },
    'model_requested' => report.dig('assessor_stack', 'llm', 'model'),
    'model_observed' => report['_model_observed'],
    'model_usage' => report['_model_usage'],
    'model_flag' => report.key?('_model_observed') && report['_model_observed'] != MODEL
  }
end

if opts[:calibrate]
  out = ARGV.map do |f|
    report = report_from_result_text(File.read(f))
    next { 'file' => f, 'error' => 'not a report' } unless report.is_a?(Hash)

    a = assess(report)
    { 'file' => f, 'n_gaps' => a['n_gaps'], 'n_captures' => a['captures'].size, 'captures' => a['captures'],
      'n_reference_gaps_not_captured' => a['reference_gaps_not_captured'].size }
  end
  puts JSON.pretty_generate('calibration' => true, 'note' => 'not a count; reports written before the freeze',
                            'files' => out.size, 'gaps' => out.sum { |o| o['n_gaps'].to_i },
                            'files_with_capture' => out.count { |o| o['n_captures'].to_i.positive? },
                            'errors' => out.count { |o| o['error'] }, 'per_file' => out)
  exit
end

# ---- the count (expected_r3.json k, registration, judge, result_wording) ----
unless File.exist?(File.join(opts[:root], 'freeze_record.json'))
  # expected_r3.json anchors.failures: a freeze anchor without a freeze record.
  puts JSON.pretty_generate('wording' => 'not_registered', 'reason' => 'freeze_record.json is missing',
                            'anchors' => R3Anchor.all.map { |a| a.slice('stage', 'label', 'block') })
  exit
end
freeze = JSON.parse(File.read(File.join(opts[:root], 'freeze_record.json')))
frozen_at = Time.parse(freeze.fetch('frozen_at'))
ffiles = freeze.fetch('files')
sha_now = ->(f) { File.file?(f) ? Digest::SHA256.file(f).hexdigest : nil }
changed = ffiles.reject { |f, sha| sha_now.(f) == sha }.keys
amend_path = File.join(opts[:root], 'freeze_amendments.jsonl')
amendments = File.exist?(amend_path) ? File.readlines(amend_path).map { |l| JSON.parse(l) } : []
args_path = ->(name) { File.join(opts[:root], 'args', name) }
args_sha = { 'V0' => ffiles[args_path.('t1_V0.json')], 'V1b' => ffiles[args_path.('t1_V1b.json')] }
labelled = %w[t1_V0_dry.json t1_V1b_dry.json llm_precheck.json].to_h { |n| [ffiles[args_path.(n)], n] }

log = File.readlines(File.join(opts[:root], 'launches.jsonl')).map { |l| JSON.parse(l) }
ends = log.select { |l| l['event'] == 'end' }.to_h { |l| [l['seq'], l] }
all_starts = log.select { |l| l['event'] == 'start' }
t1_starts = all_starts.select { |l| l['kind'] == 'gc_tier1_assess' }
starts = t1_starts.select { |l| Time.parse(l['utc']) > frozen_at }
before_freeze = t1_starts.reject { |l| Time.parse(l['utc']) > frozen_at }
checks_path = File.join(opts[:root], 'launch_checks.jsonl')
checks = File.exist?(checks_path) ? File.readlines(checks_path).map { |l| JSON.parse(l) } : []

r1_log = 'log/selfapp/s4c/launches.jsonl'
outside = File.exist?(r1_log) ? File.readlines(r1_log).map { |l| JSON.parse(l) }
                                    .select { |l| l['event'] == 'start' && l['kind'] == 'gc_tier1_assess' && Time.parse(l['utc']) > frozen_at }
                                    .map { |l| l.slice('seq', 'utc', 'input_file', 'input_sha256') } : []

def run_record(start, ends)
  base = { 'seq' => start['seq'], 'started' => start['utc'], 'label' => start['label'], 'out' => start['out'],
           'launch_status' => ends.dig(start['seq'], 'status') }
  path = File.join(start['out'], 'result.txt')
  text = File.exist?(path) ? File.read(path) : nil
  report = text && !text.start_with?('Error:') ? report_from_result_text(text) : nil
  if report.is_a?(Hash)
    base.merge('status' => 'assessed').merge(assess(report))
  else
    base.merge('status' => 'failed', 'error' => text ? text[0, 2000] : 'no result.txt')
  end
end

clean = ->(c) { c && c['frozen_files_changed'].to_a.empty? && c['config_ok'] && c['versions_ok'] }
result = { 'frozen_at' => frozen_at.utc.iso8601(3), 'k' => K, 'variants' => {} }
args_sha.each do |v, sha|
  mine = starts.select { |s| s['input_sha256'] == sha }
  runs = mine.first(K).map do |s|
    r = run_record(s, ends)
    chk = checks.find { |c| c['label'] == s['label'] && c['launched'] }
    r.merge('launch_checks_clean' => !chk.nil? && clean.(chk['before']) && clean.(chk['after']))
  end
  assessed = runs.count { |r| r['status'] == 'assessed' }
  result['variants'][v] = {
    'counted' => runs.size, 'assessed' => assessed, 'failed' => runs.size - assessed,
    'secondary_hits' => runs.count { |r| r['status'] == 'assessed' && !r['captures'].empty? },
    'model_flags' => runs.count { |r| r['model_flag'] }, 'runs' => runs,
    'extra_after_k' => mine.drop(K).map { |s| s['seq'] }
  }
end

# registration.conditions
rule_files = %w[selfapp/round3/expected_r3.json selfapp/round3/judge_prompt.md selfapp/round3/V1b/synthetic_manuscript.md
                scripts/selfapp/r3_judge.rb scripts/selfapp/r3_launch.rb scripts/selfapp/r3_anchor.rb scripts/selfapp/s4c_launch.rb] +
             ffiles.keys.select { |f| f.start_with?(File.join(opts[:root], 'args') + '/') }
scripts = %w[scripts/selfapp/r3_count.rb]
# anchors: the ledger's round-3 anchors must match the records exactly.
anchors = R3Anchor.all
freeze_sha = Digest::SHA256.file(File.join(opts[:root], 'freeze_record.json')).hexdigest
live_starts = starts.select { |s| args_sha.value?(s['input_sha256']) }
launch_anchors = anchors.select { |a| a['stage'] == 'launch' }
anchor_check = {
  'one_freeze_anchor_matching' => anchors.count { |a| a['stage'] == 'freeze' } == 1 &&
                                  anchors.find { |a| a['stage'] == 'freeze' }&.dig('freeze_record_sha256') == freeze_sha,
  'launch_anchors_match_log' => launch_anchors.map { |a| [a['label'], a['input_sha256']] } == live_starts.map { |s| [s['label'], s['input_sha256']] } &&
                                launch_anchors.all? { |a| a['r3_launch_sha256'] == ffiles['scripts/selfapp/r3_launch.rb'] &&
                                                          a['s4c_launch_sha256'] == ffiles['scripts/selfapp/s4c_launch.rb'] },
  'judge_anchors' => anchors.count { |a| a['stage'] == 'judge' }
}
ledger = R3Anchor.verify
# expected_r3.json registration.judge_deadline_days: the judge anchor's ledger time is earlier than frozen_at + N days.
judge_deadline = frozen_at + (EXPECTED.dig('registration', 'judge_deadline_days') * 86_400)
judge_anchor = anchors.find { |a| a['stage'] == 'judge' }
judge_in_time = !judge_anchor.nil? && Time.parse(judge_anchor['block_timestamp']) < judge_deadline
deadline_passed = Time.now.utc >= judge_deadline
# The measured objects: each counted report is the one its launch's end line hashed.
counted_runs_pre = result['variants'].values.flat_map { |r| r['runs'] }
# A report may be missing only when its launch recorded none; every report's hash is also in a launch_end anchor.
end_anchors = anchors.select { |a| a['stage'] == 'launch_end' }
report_hashes_ok = counted_runs_pre.all? do |r|
  f = File.join(r['out'], 'result.txt')
  logged = ends.dig(r['seq'], 'result_sha256')
  on_disk = File.exist?(f) ? Digest::SHA256.hexdigest(File.read(f)) : nil
  anchored = end_anchors.select { |a| a['label'] == r['label'] }
  on_disk == logged && anchored.size == 1 && anchored[0]['result_sha256'] == logged
end
amended = amendments.flat_map { |a| Array(a['files']) }
counted_runs = result['variants'].values.flat_map { |r| r['runs'] }
conditions = {
  'launch_checks_clean' => counted_runs.all? { |r| r['launch_checks_clean'] },
  'rule_files_unchanged' => (rule_files & changed).empty?,
  'no_launch_before_freeze' => before_freeze.empty?,
  'no_rule_amendment' => amendments.none? { |a| a['changes_rule'] },
  'script_changes_logged' => (scripts & changed).all? { |f| amended.include?(f) },
  'reports_match_launch_log' => report_hashes_ok,
  'one_freeze_anchor_matching' => anchor_check['one_freeze_anchor_matching'],
  'launch_anchors_match_log' => anchor_check['launch_anchors_match_log'],
  'ledger_verifies' => ledger['ok'],
  'judge_anchor_within_deadline' => judge_in_time
}
registered = conditions.values.all?

# judge (expected_r3.json judge, judge.integrity): recomputed from the run files, never from tally.json.
jdir = File.join(opts[:root], 'judge')
jlog_path = File.join(jdir, 'judge_log.jsonl')
jlog = File.exist?(jlog_path) ? File.readlines(jlog_path).map { |l| JSON.parse(l) } : []
tally = nil
judge_integrity = nil
judge_started = jlog.any? { |l| l['event'] == 'run_all_start' } || anchors.any? { |a| a['stage'] == 'judge' }
if judge_started
  sha = ->(f) { File.file?(f) ? Digest::SHA256.file(f).hexdigest : nil }
  build = jlog.select { |l| l['event'] == 'build' }
  run_ends = jlog.select { |l| l['event'] == 'run_end' }
  attempts = jlog.select { |l| l['event'] == 'attempt_start' }
  ends_a = jlog.select { |l| l['event'] == 'attempt_end' }
  prompt_bytes = File.binread('selfapp/round3/judge_prompt.md')
  max_att = EXPECTED.dig('judge', 'attempts_per_run')
  judge_integrity = {
    'one_build_one_run_all' => build.size == 1 && jlog.count { |l| l['event'] == 'run_all_start' } == 1,
    'items_and_key_match_build' => build.size == 1 && sha.(File.join(jdir, 'items.json')) == build[0]['items_sha256'] &&
                                   sha.(File.join(jdir, 'key.json')) == build[0]['key_sha256'],
    'runs_match_log' => run_ends.size == 3 && run_ends.all? { |l| sha.(File.join(jdir, "run_#{l['run']}", 'run.json')) == l['run_json_sha256'] },
    'attempts_within_limit' => (1..3).all? { |i| attempts.count { |a| a['run'] == i } <= max_att },
    'prompts_match' => attempts.all? do |a|
      f = File.join(a['dir'], 'prompt.txt')
      File.file?(f) && sha.(f) == a['prompt_sha256'] && File.binread(f).start_with?(prompt_bytes)
    end,
    'codex_version_matches_freeze' => ends_a.all? { |a| a['codex_cli'] == freeze['codex_cli'] },
    'judge_completed' => jlog.any? { |l| l['event'] == 'run_all_end' },
    'one_judge_anchor_matching_build' => anchor_check['judge_anchors'] == 1 && build.size == 1 &&
                                         anchors.find { |a| a['stage'] == 'judge' }&.dig('items_sha256') == build[0]['items_sha256'] &&
                                         anchors.find { |a| a['stage'] == 'judge' }&.dig('key_sha256') == build[0]['key_sha256'] &&
                                         anchors.find { |a| a['stage'] == 'judge' }&.dig('key_sha256') == sha.(File.join(jdir, 'key.json')) &&
                                         anchors.find { |a| a['stage'] == 'judge' }&.dig('r3_judge_sha256') == ffiles['scripts/selfapp/r3_judge.rb'],
    'one_closing_anchor_matching_runs' => begin
      ce = anchors.select { |a| a['stage'] == 'judge_end' }
      ce.size == 1 && ce[0]['run_json_sha256'] == (1..3).map { |i| sha.(File.join(jdir, "run_#{i}", 'run.json')) }
    end,
    'argv_as_frozen' => ends_a.all? do |a|
      j = EXPECTED['judge']
      a['argv_sans_dir'] == ['codex', 'exec', '--sandbox', 'read-only', '--ignore-user-config', '--ignore-rules', '--ephemeral',
                             '--skip-git-repo-check', '-C', '<DIR>', '-m', j['model'], '-c', "model_reasoning_effort=#{j['effort']}",
                             '-c', 'web_search=disabled', *j['codex_disabled_features'].flat_map { |f| ['--disable', f] }, '--json', '-']
    end,
    'items_match_reports' => begin
      it = JSON.parse(File.read(File.join(jdir, 'items.json')))
      ky = JSON.parse(File.read(File.join(jdir, 'key.json')))
      # An exact one-to-one match between items and the gaps of the assessed counted runs, with their variants.
      variant_of = result['variants'].flat_map { |v, r| r['runs'].map { |run| [run['seq'], v] } }.to_h
      by_seq = counted_runs_pre.to_h { |r| [r['seq'], r] }
      expected_pairs = counted_runs_pre.select { |r| r['status'] == 'assessed' }.flat_map { |r| (0...r['n_gaps']).map { |i| [r['seq'], i] } }
      ky.keys.sort == it.keys.sort && ky.values.map { |k| [k['seq'], k['index']] }.sort == expected_pairs.sort &&
        it.all? do |id, gap|
          k = ky[id]
          run = by_seq[k['seq']]
          rj = JSON.parse(File.read(File.join(run['out'], 'result.txt')))['report_json']
          rep = rj.is_a?(String) ? JSON.parse(rj) : rj
          k['variant'] == variant_of[k['seq']] && rep['gaps'][k['index']] == gap
        end
    end
  }
  items = File.exist?(File.join(jdir, 'items.json')) ? JSON.parse(File.read(File.join(jdir, 'items.json'))) : {}
  key = File.exist?(File.join(jdir, 'key.json')) ? JSON.parse(File.read(File.join(jdir, 'key.json'))) : {}
  answers = (1..3).map { |i| f = File.join(jdir, "run_#{i}", 'run.json'); File.exist?(f) ? JSON.parse(File.read(f))['answers'] : nil }.compact
  per = items.keys.sort.to_h do |id|
    votes = answers.map { |a| a[id] }
    yes = votes.count('yes')
    verdict = if answers.size < 2 then 'no_judgement'
              elsif yes * 2 > votes.size then 'yes'
              elsif yes * 2 == votes.size then 'undecided'
              else 'no'
              end
    [id, { 'votes' => votes, 'verdict' => verdict }.merge(key[id])]
  end
  tally = { 'valid_judge_runs' => answers.size, 'items' => per.size,
            'unanimous_items' => per.values.count { |r| r['votes'].uniq.size == 1 },
            'undecided_items' => per.values.count { |r| r['verdict'] == 'undecided' }, 'per_item' => per }
  conditions['judge_integrity'] = judge_integrity.values.all?
  registered = conditions.values.all?
end
if tally
  per = tally['per_item']
  result['variants'].each do |v, r|
    r['runs'].each do |run|
      next unless run['status'] == 'assessed'

      mine = per.values.select { |it| it['variant'] == v && it['seq'] == run['seq'] }
      run['judge_yes_gaps'] = mine.select { |it| it['verdict'] == 'yes' }.map { |it| it['index'] }
      run['judge_items'] = mine.size
      sec = run['captures'].map { |c| c['index'] }
      run['disagreements'] = ((run['judge_yes_gaps'] - sec) + (sec - run['judge_yes_gaps'])).sort
    end
    r['hits'] = r['runs'].count { |run| run['status'] == 'assessed' && !run['judge_yes_gaps'].to_a.empty? }
  end
end

x = result.dig('variants', 'V1b', 'hits')
y = result.dig('variants', 'V0', 'hits')
counted = counted_runs.size
all_assessed = result['variants'].values.all? { |r| r['counted'] == K && r['assessed'] == K }
judge_ok = tally && tally['valid_judge_runs'].to_i >= 2
result['x_over_k'] = x && "#{x}/#{K}"
result['y_over_k'] = y && "#{y}/#{K}"
result['secondary_x_over_k'] = "#{result.dig('variants', 'V1b', 'secondary_hits')}/#{K}"
result['secondary_y_over_k'] = "#{result.dig('variants', 'V0', 'secondary_hits')}/#{K}"
result['judge'] = tally&.slice('valid_judge_runs', 'items', 'unanimous_items', 'undecided_items')&.merge('integrity' => judge_integrity)
result['judge_yes_items'] = tally && tally['per_item'].select { |_, r| r['verdict'] == 'yes' }
                                          .map { |id, r| r.slice('variant', 'seq', 'index').merge('id' => id, 'votes' => r['votes']) }
# Registration is decided only once the judge has run (expected_r3.json registration).
conditions['judge_integrity'] = false unless conditions.key?('judge_integrity')
registered = conditions.values.all?
result['registration'] = conditions.merge('registered' => tally ? registered : (deadline_passed ? false : nil),
                                          'judge_deadline' => judge_deadline.utc.iso8601, 'anchors' => anchors.map { |a| a.slice('stage', 'label', 'block') })
result['integrity'] = {
  'frozen_files_changed' => changed,
  'freeze_amendments' => amendments,
  'launches_before_freeze' => before_freeze.map { |s| s.slice('seq', 'utc', 'label', 'input_sha256') },
  'unassigned_starts' => all_starts.select { |s| Time.parse(s['utc']) > frozen_at && !args_sha.value?(s['input_sha256']) }
                                   .map { |s| s.slice('seq', 'utc', 'label', 'kind', 'input_sha256').merge('known_as' => labelled[s['input_sha256']]) },
  'starts_outside_round3_log' => outside
}
result['wording'] = if counted < 2 * K then 'incomplete'
                    elsif tally.nil? then (deadline_passed ? 'not_registered: the judge was not run within 7 days of the freeze' : 'awaiting_judge')
                    elsif !judge_in_time then 'not_registered: the judge was not run within 7 days of the freeze'
                    elsif !registered then (judge_integrity && !judge_integrity['judge_completed'] ? 'not_registered: the judge did not complete' : 'not_registered')
                    elsif !judge_ok then 'no_judgement'
                    elsif !all_assessed then 'with_failures'
                    elsif x >= 2 && y.zero? then 'separates'
                    else 'does_not_separate'
                    end
puts JSON.pretty_generate(result)

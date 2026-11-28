# PUBLIC COPY. It differs from the script that produced the figures of Supplementary S3 in one thing:
# the four draw positions excluded under decision D-1 are read from survey_medrxiv_2025/d1_positions.json
# (a JSON array of four integers, kept on the author's machine and not published, because with the published
# seed a draw position names one paper) instead of being written in this file. The original's SHA-256 is kept
# by the author and not published, because it would let the four positions be found by trial.
#
# One-off counts behind v6 of the medRxiv 2025 stratum report (not yet in stats_medrxiv.rb).
# Supersedes log/agent_runs/run_20261105_093921_6d728c/oneoff/oneoff_counts_v5.rb and its supplement,
# whose outputs it reproduces, and adds section (4).
# Run from GenomicsChain_SkillSets/corpus/repro_survey_2026_07:  ruby oneoff_counts_medrxiv_v6.rb
# (1) refusal stop reasons and the harness's safety-classifier message per run log;
# (2) step verdicts against the plain axis rule; (2b) the NI/X split and subflags of steps whose every axis is >= 1;
# (3) main-run run logs split at the pause;
# (4) permission-classifier denials in counted reads: reason, call type, overlap with the not-assessable papers
#     and with the reads that lack the version-pinned full text.
require 'json'
require 'time'
M = 'survey_medrxiv_2025'
CLS = 'stopped by a safety classifier'
PERM = 'denied by the Claude Code auto mode classifier'

def scan(jl)
  refusals = 0; ts = []; cls = false; perm = false; write_cut = false; prev_write = false
  File.foreach(jl) do |line|
    e = JSON.parse(line) rescue next
    ts << e['timestamp'] if e['timestamp']
    if e['type'] == 'assistant'
      m = e['message'] || {}
      refusals += 1 if m['stop_reason'] == 'refusal'
      uses = (m['content'] || []).select { |c| c['type'] == 'tool_use' }
      prev_write = uses.any? { |c| c['name'] == 'Write' && c.dig('input', 'file_path').to_s.end_with?('__rater3.json') } || prev_write
    elsif e['type'] == 'user' && (c = e.dig('message', 'content')).is_a?(Array)
      c.each do |x|
        next unless x['type'] == 'tool_result'
        t = x['content'].to_s
        if t.include?(CLS)
          cls = true
          write_cut ||= prev_write
        end
        perm ||= t.include?(PERM)
        prev_write = false
      end
    end
  end
  { refusals: refusals, cls: cls, perm: perm, write_cut: write_cut, first: ts.min }
end

logs = Dir.glob(File.join(M, 'transcripts', '*', '*.meta.json')).sort.filter_map do |m|
  meta = JSON.parse(File.read(m)) rescue next
  desc = meta['description'].to_s
  jl = m.sub('.meta.json', '.jsonl')
  next unless File.exist?(jl)
  { run: desc.split.first, pos: desc[/pos-(\d+)/, 1]&.to_i }.merge(scan(jl))
end

q = JSON.parse(File.read(File.join(M, 'model_fallback_quarantine', 'README.json')))
fallback = (q['mx1']['fallback'] + q['mx1r']['fallback']).map { |x| x['position'] }
d1 = JSON.parse(File.read(File.join(M, 'd1_positions.json')))
excluded = fallback + d1
counted = (1..1022).reject { |p| excluded.include?(p) }.map do |p|
  logs.find { |r| r[:pos] == p && r[:run] == 'mx1r' } || logs.find { |r| r[:pos] == p && r[:run] == 'mx2' } ||
    logs.select { |r| r[:pos] == p && %w[mx0 mx1].include?(r[:run]) }.max_by { |r| r[:first].to_s }
end.compact

puts '(1) refusals and the safety-classifier message'
puts "  run logs: #{logs.size}; with a refusal: #{logs.count { |r| r[:refusals] > 0 }}; with the classifier message: #{logs.count { |r| r[:cls] }}; message without a refusal: #{logs.count { |r| r[:cls] && r[:refusals].zero? }}"
puts "  D-1 reads (#{d1.join(', ')}): " + logs.select { |r| d1.include?(r[:pos]) }.sort_by { |r| [r[:pos], r[:run]] }.map { |r| "#{r[:pos]}/#{r[:run]} refusals=#{r[:refusals]} report_write_cut_by_classifier=#{r[:write_cut]}" }.join('; ')
first_no_report = logs.select { |r| r[:run] == 'mx1' && r[:cls] && logs.any? { |x| x[:run] == 'mx1r' && x[:pos] == r[:pos] } }
puts "  main-run first reads with the classifier message at positions re-read: #{first_no_report.size} (report Write cut in #{first_no_report.count { |r| r[:write_cut] }})"
puts "  fallback reads with the classifier message: #{logs.count { |r| fallback.include?(r[:pos]) && r[:cls] && !(r[:run] == 'mx1' && logs.any? { |x| x[:run] == 'mx1r' && x[:pos] == r[:pos] }) }}"
puts "  counted reads: #{counted.size}; with a refusal: #{counted.select { |r| r[:refusals] > 0 }.map { |r| "#{r[:pos]}/#{r[:run]} (classifier message: #{r[:cls]})" }.join(', ')}; with the classifier message: #{counted.count { |r| r[:cls] }}"
puts "  reads with the permission-classifier denial: " + logs.select { |r| r[:perm] }.map { |r| "#{r[:pos]}/#{r[:run]} refusals=#{r[:refusals]}" }.join(', ')
puts "  counted reads with the permission-classifier denial: #{counted.count { |r| r[:perm] }} (" + counted.select { |r| r[:perm] }.map { |r| "#{r[:pos]}/#{r[:run]}" }.join(", ") + ")"

puts '(2) step verdicts against the plain axis rule'
def verdicts(files)
  t = Hash.new(0)
  files.each do |f|
    (JSON.parse(File.read(f))['steps'] || []).each do |s|
      next unless s['layer'] == 'C'
      a = (s['axes'] || {}).values.map(&:to_i)
      t[:steps] += 1
      t[:all_ge1_ri] += 1 if a.all? { |v| v >= 1 } && s['verdict'] == 'RI'
      t[:all_ge1_ni_x] += 1 if a.all? { |v| v >= 1 } && %w[NI X].include?(s['verdict'])
      t[:some0_ri] += 1 if a.any?(&:zero?) && %w[RI R].include?(s['verdict'])
    end
  end
  t
end
order = JSON.parse(File.read(File.join(M, 'medrxiv_order.json')))
order = order.values.find { |v| v.is_a?(Array) } if order.is_a?(Hash)
mfiles = (1..1022).reject { |p| excluded.include?(p) }.filter_map do |p|
  it = order[p - 1]; doi = it.is_a?(Hash) ? (it['doi'] || it['DOI']) : it
  Dir.glob(File.join(M, 'by_paper', doi.to_s.sub('/', '_'), '*rater3.json')).first
end
{ 'medRxiv 2025 (counted)' => mfiles,
  'bioRxiv Q4' => Dir.glob('survey_v1_1/rater3/by_paper/*/*__rater3.json') + Dir.glob('survey_v1_1/extension/by_paper/*/*__rater3.json'),
  'bioRxiv Q3' => Dir.glob('survey_q3_2025/by_paper/*/*__rater3.json') }.each do |k, fs|
  t = verdicts(fs)
  puts "  #{k}: reports #{fs.size}, steps #{t[:steps]}, every axis >=1 and RI #{t[:all_ge1_ri]}, every axis >=1 but NI/X #{t[:all_ge1_ni_x]}, an axis 0 but RI/R #{t[:some0_ri]}"
end

puts '(3) main-run run logs at the pause'
main = logs.select { |r| r[:run] == 'mx1' && r[:pos] && r[:pos] <= 1002 }.sort_by { |r| r[:first].to_s }
gap = main.each_cons(2).max_by { |a, b| Time.parse(b[:first]) - Time.parse(a[:first]) }
cut_at = Time.parse(gap[1][:first])
before, after = main.partition { |r| Time.parse(r[:first]) < cut_at }
twice = main.group_by { |r| r[:pos] }.select { |_, v| v.size > 1 }.keys
puts "  logs #{main.size}; before the pause #{before.size} (of which cut reads #{before.count { |r| twice.include?(r[:pos]) }}); after #{after.size} (re-reads of cut #{after.count { |r| twice.include?(r[:pos]) }}, new positions #{after.count { |r| !twice.include?(r[:pos]) }}); pause #{gap[0][:first]} -> #{gap[1][:first]}"

puts '(2b) steps with every axis >= 1 that carry NI or X: split and subflags'
{ 'medRxiv 2025 (counted)' => mfiles,
  'bioRxiv Q4' => Dir.glob('survey_v1_1/rater3/by_paper/*/*__rater3.json') + Dir.glob('survey_v1_1/extension/by_paper/*/*__rater3.json'),
  'bioRxiv Q3' => Dir.glob('survey_q3_2025/by_paper/*/*__rater3.json') }.each do |k, fs|
  split = Hash.new(0); flags = Hash.new(0); none = 0
  fs.each do |f|
    (JSON.parse(File.read(f))['steps'] || []).each do |s|
      next unless s['layer'] == 'C'
      next unless (s['axes'] || {}).values.map(&:to_i).all? { |v| v >= 1 } && %w[NI X].include?(s['verdict'])
      split[s['verdict']] += 1
      fl = Array(s['subflags'])
      none += 1 if (fl & %w[license-gated controlled-access needs-supplement]).empty?
      fl.each { |x| flags[x] += 1 }
    end
  end
  puts "  #{k}: NI #{split['NI']}, X #{split['X']}; subflags #{flags.sort_by { |_, v| -v }.map { |a, b| "#{a} #{b}" }.join(', ')}; with none of license-gated/controlled-access/needs-supplement #{none}"
end

puts '(4) permission-classifier denials in counted reads'
not_assessable = {}
fetched = {}
(1..1022).reject { |p| excluded.include?(p) }.each do |p|
  it = order[p - 1]; doi = it.is_a?(Hash) ? (it['doi'] || it['DOI']) : it
  f = Dir.glob(File.join(M, 'by_paper', doi.to_s.sub('/', '_'), '*rater3.json')).first
  not_assessable[p] = true if JSON.parse(File.read(f)).dig('assessable', 'is_assessable') == false
end
stats = JSON.parse(File.read(File.join(M, 'stats_medrxiv_2025.json')))
na_stats = stats.dig('stratum', 'not_assessable', 'positions')
missing = stats.dig('stratum', 'fetch', 'positions_without_pinned_jats_bytes')
puts "  not assessable (reports): #{not_assessable.size}; agrees with the stats output: #{not_assessable.keys.sort == na_stats.sort}; without the pinned full text: #{(na_stats & missing).size}, with it: #{(na_stats - missing).inspect}"
denied = []
counted.select { |r| r[:perm] }.each do |r|
  m = Dir.glob(File.join(M, 'transcripts', '*', '*.meta.json')).find do |x|
    d = (JSON.parse(File.read(x))['description'] rescue '').to_s
    d.split.first == r[:run] && d[/pos-(\d+)/, 1].to_i == r[:pos]
  end
  calls = {}; rows = []
  File.foreach(m.sub('.meta.json', '.jsonl')) do |line|
    e = JSON.parse(line) rescue next
    if e['type'] == 'assistant'
      (e.dig('message', 'content') || []).each { |c| calls[c['id']] = (c.dig('input', 'command') || '').to_s if c['type'] == 'tool_use' }
    elsif e['type'] == 'user' && (c = e.dig('message', 'content')).is_a?(Array)
      c.each do |x|
        t = x['content'].to_s
        next unless x['type'] == 'tool_result' && t.include?(PERM)
        cmd = calls[x['tool_use_id']].to_s
        rows << [t[/Reason: \[([^\]]+)\]/, 1] || '(none given)', cmd.match?(/curl\b.*(-A|UA=)\s*"?Mozilla|UA="Mozilla.*curl/m)]
      end
    end
  end
  denied << [r[:pos], r[:run], rows]
end
denied.each { |p, run, rows| puts "  #{p}/#{run} not_assessable=#{!!not_assessable[p]} " + rows.map { |rs, ua| "[#{rs}; browser-UA curl=#{ua}]" }.join(' ') }
all = denied.flat_map { |_, _, rows| rows }
puts "  counted reads with a denial: #{denied.size}; denials: #{all.size}; denials that are a browser-UA curl: #{all.count { |_, ua| ua }}"
na_d = denied.select { |p, _, _| not_assessable[p] }
puts "  of them not assessable: #{na_d.size} (#{na_d.map(&:first).join(', ')}); every denial there 'Bot Check Circumvention' or no reason: #{na_d.all? { |_, _, rows| rows.all? { |rs, _| ['Bot Check Circumvention', '(none given)'].include?(rs) } }}"
puts "  of those, without the pinned full text: #{na_d.count { |p, _, _| missing.include?(p) }} (#{na_d.map(&:first).select { |p| missing.include?(p) }.join(', ')}); with it: #{na_d.map(&:first).reject { |p| missing.include?(p) }.join(', ')}"
puts "  assessable reads with a denial and without the pinned full text: #{denied.map(&:first).reject { |p| not_assessable[p] }.select { |p| missing.include?(p) }.join(', ')}"

# PUBLIC COPY. It differs from the script that produced the figures of Supplementary S3 in one thing:
# the four draw positions excluded under decision D-1 are read from survey_medrxiv_2025/d1_positions.json
# (a JSON array of four integers, kept on the author's machine and not published, because with the published
# seed a draw position names one paper) instead of being written in this file. The original's SHA-256 is kept
# by the author and not published, because it would let the four positions be found by trial.
#
# Descriptive statistics over the rater-3 (claude-opus-5-5, xhigh) stage-1 reads of the medRxiv 2025 stratum
# (genetic and genomic medicine), per sampling pre-registration medRxiv 2025 v1.0 §6 and its Amendment 1.
#
# The stratum figures use the same definitions as stats_rater3.rb (its stratum() is reproduced below
# unchanged in substance), with the frame of 1,216 eligible works for the finite-population correction.
# The counted set is the first 1,000 valid positions in draw order (§4); a valid position is one whose
# report is in survey_medrxiv_2025/by_paper/ after the checks and quarantine moves. Every readiness figure is
# a stage-1 CEILING; R-star is unreachable at stage 1 by construction.
#
#   ruby stats_medrxiv.rb [OUT.json]      (default: survey_medrxiv_2025/stats_medrxiv_2025.json)
require 'json'
require 'digest'

ROOT = File.dirname(File.expand_path(__FILE__))
MX = File.join(ROOT, 'survey_medrxiv_2025')
TARGET = 1000
CLAIMS = %w[none floating exact_pins_partial release_snapshot env_lock_claimed container_digest_claimed]
POSITIVE = %w[env_lock_claimed container_digest_claimed release_snapshot]
AXES = %w[data code version params]
MODEL = 'claude-opus-5-5'

def wilson(k, n, z = 1.96)
  return [0.0, 0.0] if n <= 0
  p = k.to_f / n; d = 1 + z * z / n; c = p + z * z / (2 * n)
  h = z * Math.sqrt(p * (1 - p) / n + z * z / (4 * n * n))
  [[(c - h) / d, 0.0].max, [(c + h) / d, 1.0].min]
end

def median(a)
  return nil if a.empty?
  s = a.sort; s.size.odd? ? s[s.size / 2] : (s[s.size / 2 - 1] + s[s.size / 2]) / 2.0
end

# --- stratum(): as in stats_rater3.rb -----------------------------------------------------------------
def stratum(name, rs, frame:, excluded: 0, note: nil)
  n = rs.size
  fpc = frame ? (frame - n).to_f / (frame - 1) : 1.0
  n_eff = fpc <= 0 ? Float::INFINITY : n / fpc
  ci = lambda do |k|
    return nil unless frame && fpc.positive?
    lo, hi = wilson(k * n_eff / n, n_eff); [(lo * 100).round(1), (hi * 100).round(1)]
  end
  share = ->(k, d = n) { (100.0 * k / d).round(1) }
  cs = rs.flat_map { |r| (r['steps'] || []).select { |s| s['layer'] == 'C' } }
  ws = rs.flat_map { |r| (r['steps'] || []).reject { |s| s['layer'] == 'C' } }
  sizes = rs.map { |r| r.dig('counts', 'S').to_i }.sort
  bind = Hash.new(0.0)
  single = Hash.new(0)
  cs.each do |s|
    v = AXES.to_h { |k| [k, s.dig('axes', k).to_i] }; m = v.values.min
    t = v.select { |_, x| x == m }.keys; t.each { |k| bind[k] += 1.0 / t.size }
    single[t.size == 1 ? t.first : 'tie'] += 1
  end
  vd = cs.map { |s| s['verdict'] }.tally
  no_ri = rs.count { |r| r.dig('counts', 'n_RI').to_i.zero? }
  pos = rs.count { |r| POSITIVE.include?(r['capture_claim']) }
  tallyable = rs.select { |r| r['gaps'].is_a?(Array) }
  gaps = Hash.new(0)
  tallyable.each { |r| r['gaps'].map { |g| g['type'].to_s }.reject(&:empty?).uniq.each { |t| gaps[t] += 1 } }
  cov = rs.map { |r| s = r.dig('counts', 'S').to_i; w = r.dig('counts', 'W').to_i; (s + w).zero? ? nil : s.to_f / (s + w) }.compact.sort
  {
    'stratum' => name, 'n' => n, 'frame' => frame, 'excluded_reads' => excluded, 'note' => note,
    'fpc' => fpc.round(4), 'n_eff' => n_eff.finite? ? n_eff.round(1) : 'census',
    'assessable' => rs.count { |r| r.dig('assessable', 'is_assessable') },
    'capture_claim' => CLAIMS.to_h { |c| k = rs.count { |r| r['capture_claim'] == c }; [c, { 'k' => k, 'pct' => share.(k), 'ci95' => ci.(k) }] },
    'stage2_positive' => { 'k' => pos, 'pct' => share.(pos), 'ci95' => ci.(pos) },
    'paper_type' => rs.map { |r| r['paper_type'] }.tally,
    'computational_steps' => cs.size, 'wetlab_steps_listed' => ws.size,
    'wetlab_steps_counted' => rs.sum { |r| r.dig('counts', 'W').to_i },
    'S_median' => median(sizes), 'S_range' => sizes.minmax,
    'axis_scores_pct' => AXES.to_h { |ax| t = cs.map { |s| s.dig('axes', ax).to_i }.tally; [ax, { '0' => share.(t[0].to_i, cs.size), '1' => share.(t[1].to_i, cs.size), '2' => share.(t[2].to_i, cs.size), 'mean' => (cs.sum { |s| s.dig('axes', ax).to_i }.to_f / cs.size).round(2) }] },
    'binding_axis_pct' => AXES.to_h { |ax| [ax, (100.0 * bind[ax] / cs.size).round(1)] },
    'single_lowest_axis_pct' => (AXES + ['tie']).to_h { |ax| [ax, share.(single[ax], cs.size)] },
    'version_among_lowest_pct' => share.(cs.count { |s| v = AXES.to_h { |k| [k, s.dig('axes', k).to_i] }; v['version'] == v.values.min }, cs.size),
    'verdicts' => %w[R RI NI X].to_h { |v| [v, { 'k' => vd[v].to_i, 'pct' => share.(vd[v].to_i, cs.size) }] },
    'papers_no_step_at_RI' => { 'k' => no_ri, 'pct' => share.(no_ri), 'ci95' => ci.(no_ri) },
    'coverage_median_pct' => cov.empty? ? nil : (100 * cov[(cov.size - 1) / 2]).round(0),
    'papers_without_wetlab' => { 'k' => rs.count { |r| r.dig('counts', 'W').to_i.zero? }, 'pct' => share.(rs.count { |r| r.dig('counts', 'W').to_i.zero? }) },
    'papers_with_wetlab_counted_pct' => share.(rs.count { |r| r.dig('counts', 'W').to_i.positive? }),
    'gap_types' => { 'denominator' => tallyable.size, 'malformed' => n - tallyable.size,
                     'papers' => gaps.sort_by { |t, k| [-k, t.to_i] }.to_h { |t, k| [t, { 'k' => k, 'pct' => share.(k, tallyable.size) }] } },
  }
end

# --- the counted set ------------------------------------------------------------------------------------
order = JSON.parse(File.read(File.join(MX, 'medrxiv_order.json')))
by_idx = order.to_h { |x| [x['idx'], x] }
report_of = ->(sid) { Dir.glob(File.join(MX, 'by_paper', sid, "#{sid}__stage1__v0.2.5__rater3.json")).first }
valid_positions = order.map { |x| x['idx'] }.sort.select { |i| report_of.(by_idx[i]['safe_id']) }
counted_pos = valid_positions.first(TARGET)
surplus_pos = valid_positions.drop(TARGET)
abort "counted set has #{counted_pos.size}, not #{TARGET}" unless counted_pos.size == TARGET
last = counted_pos.last
rs = counted_pos.map { |i| JSON.parse(File.read(report_of.(by_idx[i]['safe_id']))) }

# exclusions among positions 1..last, from the quarantine and the decided D-1 positions
quar = JSON.parse(File.read(File.join(MX, 'model_fallback_quarantine', 'README.json')))
fallback = quar.values.flat_map { |v| v['fallback'] || [] }.map { |x| x['position'] }.sort
d1 = JSON.parse(File.read(File.join(MX, 'd1_positions.json')))
gap_positions = (1..last).to_a - counted_pos
unexplained = gap_positions - fallback - d1
abort "positions below #{last} neither counted nor excluded: #{unexplained.inspect}" unless unexplained.empty?

frame = JSON.parse(File.read(File.join(MX, 'frame_summary.json')))
eligible = frame['eligible'] || 1216
s = stratum('medrxiv_2025', rs, frame: eligible, excluded: gap_positions.size,
            note: "first #{TARGET} valid positions in draw order (1..#{last}); #{fallback.size} model fallbacks and #{d1.size} D-1 classifier stops excluded")

# --- per-paper readiness ceiling (the inference-inclusive upper bound, (n_R + n_RI) / S) ----------------
ceil = rs.map { |r| c = r['counts'] || {}; sz = c['S'].to_i; sz.zero? ? nil : (c['n_R'].to_i + c['n_RI'].to_i).to_f / sz }.compact
ri_agree = rs.count { |r| r.dig('counts', 'n_RI').to_i == (r['steps'] || []).count { |st| st['layer'] == 'C' && st['verdict'] == 'RI' } }
s2_flag_agree = rs.count { |r| r['stage2_candidate'] == POSITIVE.include?(r['capture_claim']) }
s['readiness_ceiling_per_paper'] = {
  'definition' => '(n_R + n_RI) / S per paper with S > 0, from the report counts; stage-1 ceiling, never a reproduction rate',
  'papers' => ceil.size, 'mean_pct' => (100 * ceil.sum / ceil.size).round(1), 'median_pct' => (100 * median(ceil)).round(1),
  'papers_at_100_pct' => ceil.count { |x| x >= 1.0 }, 'papers_at_0_pct' => ceil.count(&:zero?),
}
s['consistency'] = {
  'n_RI_count_equals_listed_RI_steps' => ri_agree,
  'stage2_candidate_flag_equals_claim_rule' => s2_flag_agree,
  'reports_with_S_zero' => rs.count { |r| r.dig('counts', 'S').to_i.zero? },
}

# --- fetch of the version-pinned full text and distinctness ---------------------------------------------
fetch = counted_pos.map do |i|
  sid = by_idx[i]['safe_id']
  m = JSON.parse(File.read(File.join(MX, 'by_paper', sid, 'fetch_manifest.json'))) rescue { 'sources' => [] }
  srcs = m['sources'] || []
  jats = srcs.select { |x| x['kind'].to_s == 'jats' && x['http_ok'] && x['sha256'].to_s =~ /\A\h{64}\z/ && x['url'].to_s == by_idx[i]['jatsxml'] }
  { 'pos' => i, 'pinned_jats_sha' => jats.first&.dig('sha256'), 'entries' => srcs.size, 'entries_without_sha' => srcs.count { |x| x['sha256'].to_s !~ /\A\h{64}\z/ } }
end
got = fetch.select { |f| f['pinned_jats_sha'] }
# outcome of the pinned-URL request where its bytes were not obtained, from the report's liveness entries
status_of = lambda do |i|
  r = rs[counted_pos.index(i)]; url = by_idx[i]['jatsxml'].to_s
  l = (r['liveness'] || []).find { |x| x['artifact'].to_s.include?(url) }
  st = l ? l['http_status'].to_s : ''
  st[/\A\s*(\d{3})/, 1] || (st =~ /no response|0 bytes|hung|timed? ?out/i ? 'no response' : (st.empty? ? 'not recorded' : 'other'))
end
missing = fetch.reject { |f| f['pinned_jats_sha'] }.map { |f| f['pos'] }
na_pos = counted_pos.reject { |i| rs[counted_pos.index(i)].dig('assessable', 'is_assessable') }
s['not_assessable'] = {
  'k' => na_pos.size, 'positions' => na_pos,
  'without_pinned_jats_bytes' => (na_pos & missing).size,
  'capture_claims' => na_pos.map { |i| rs[counted_pos.index(i)]['capture_claim'] }.tally,
  'S_zero' => na_pos.count { |i| rs[counted_pos.index(i)].dig('counts', 'S').to_i.zero? },
}
s['pinned_url_outcome_where_bytes_missing'] = missing.map { |i| status_of.(i) }.tally
s['pinned_url_dated_2025_12_27_among_missing'] = missing.count { |i| by_idx[i]['jatsxml'].to_s.include?('/early/2025/12/27/') }
s['pinned_url_dated_2025_12_27_in_counted_set'] = counted_pos.count { |i| by_idx[i]['jatsxml'].to_s.include?('/early/2025/12/27/') }
# sensitivity, not registered: the same paper-level shares over the assessable reads only (no interval)
ass = rs.select { |r| r.dig('assessable', 'is_assessable') }
s['sensitivity_assessable_only'] = {
  'note' => 'not part of the registered analysis (pre-registration §4 keeps not-assessable reads); shown so the effect of the fetch failures can be read; no interval',
  'n' => ass.size,
  'capture_claim_pct' => CLAIMS.to_h { |c| [c, (100.0 * ass.count { |r| r['capture_claim'] == c } / ass.size).round(1)] },
  'stage2_positive_pct' => (100.0 * ass.count { |r| POSITIVE.include?(r['capture_claim']) } / ass.size).round(1),
  'papers_no_step_at_RI_pct' => (100.0 * ass.count { |r| r.dig('counts', 'n_RI').to_i.zero? } / ass.size).round(1),
}
ids = rs.map { |r| r.dig('canonical_id', 'value') }
doi_list = ids.sort.join("\n") + "\n"
s['fetch'] = {
  'reads_with_pinned_jats_bytes' => got.size, 'distinct_pinned_jats_sha256' => got.map { |f| f['pinned_jats_sha'] }.uniq.size,
  'reads_without_pinned_jats_bytes' => TARGET - got.size,
  'positions_without_pinned_jats_bytes' => fetch.reject { |f| f['pinned_jats_sha'] }.map { |f| f['pos'] },
  'manifest_entries' => fetch.sum { |f| f['entries'] }, 'manifest_entries_without_sha256' => fetch.sum { |f| f['entries_without_sha'] },
  'reads_with_an_entry_without_sha256' => fetch.count { |f| f['entries_without_sha'].positive? },
}
s['distinctness'] = {
  'distinct_canonical_ids' => ids.uniq.size, 'distinct_titles' => counted_pos.map { |i| by_idx[i]['title'].to_s.downcase.strip }.uniq.size,
  'doi_list_sha256' => Digest::SHA256.hexdigest(doi_list),
  'doi_list_form' => 'canonical_id values of the counted set, sorted bytewise, one per line, trailing newline',
}
s['assessed_at'] = rs.map { |r| r['assessed_at'] }.tally

# --- exclusion bound (counting the excluded works as added to the works read) ----------------------------
ex = gap_positions.size
max_s = rs.map { |r| r.dig('counts', 'S').to_i }.max
steps = s['computational_steps']
s['exclusion_bound'] = {
  'excluded' => ex, 'read_positions' => last,
  'paper_share_points' => (100.0 * ex / (TARGET + ex)).round(1),
  'step_share_points_at_max_S' => (100.0 * ex * max_s / (steps + ex * max_s)).round(1), 'max_S' => max_s,
  'exclusion_rate_pct' => (100.0 * ex / last).round(1),
}

# --- runs: per-response models, refusals, launch messages, tokens, from the copied run logs --------------
runs = {}
Dir.glob(File.join(MX, 'transcripts', 'wf_*')).sort.each do |dir|
  models = Hash.new(0); launch = Hash.new(0); positions = Hash.new(0); toks = {}
  Dir.glob(File.join(dir, 'agent-*.jsonl')).sort.each do |f|
    meta = f.sub(/\.jsonl\z/, '.meta.json')
    pos = File.exist?(meta) ? JSON.parse(File.read(meta))['description'].to_s[/pos-(\d+)/, 1]&.to_i : nil
    positions[pos] += 1 if pos
    seen = {}; first_user = true; t = { 'processed' => 0, 'output' => 0 }
    File.foreach(f) do |line|
      m = JSON.parse(line) rescue next
      if m['type'] == 'user' && first_user
        c = m.dig('message', 'content'); txt = c.is_a?(String) ? c : Array(c).map { |x| x.is_a?(Hash) ? x['text'].to_s : '' }.join
        launch[txt[/request wins:\s*(.+)\z/m, 1].to_s.strip[0, 200]] += 1 if txt.include?('Workflow harness')
        first_user = false
      end
      next unless m['type'] == 'assistant'
      id = m.dig('message', 'id')
      next if id && seen[id]
      seen[id] = true if id
      models[m.dig('message', 'model')] += 1
      u = m.dig('message', 'usage') || {}
      t['processed'] += u['input_tokens'].to_i + u['cache_creation_input_tokens'].to_i + u['cache_read_input_tokens'].to_i
      t['output'] += u['output_tokens'].to_i
    end
    toks[f] = t.merge('pos' => pos, 'run' => File.basename(dir))
  end
  runs[File.basename(dir)] = { 'run_logs' => Dir.glob(File.join(dir, 'agent-*.jsonl')).size, 'positions' => positions.size,
                               'positions_with_two_logs' => positions.count { |_, k| k > 1 },
                               'model_responses' => models, 'launch_messages' => launch, '_tokens' => toks.values }
end
# the run whose read is counted at each position: mx2 for 1021-1022, mx1r for its 27 positions,
# the tail run for 1003-1020, mx0 for 1-2, mx1 otherwise (from the run labels in runs/)
mx1r_pos = JSON.parse(File.read(File.join(MX, 'runs', 'workflow_result_mx1r.json')))['summary'].map { |x| x['pos'] }
run_ids = { 'mx0' => 'wf_d406605a-4a2', 'mx1' => 'wf_819e736e-ad9', 'tail' => 'wf_64327892-1d3', 'mx1r' => 'wf_177bf7d1-51d', 'mx2' => 'wf_35995075-8f7' }
counted_run = counted_pos.to_h do |i|
  k = if i >= 1021 then 'mx2' elsif mx1r_pos.include?(i) then 'mx1r' elsif i >= 1003 then 'tail' elsif i <= 2 then 'mx0' else 'mx1' end
  [i, run_ids[k]]
end
counted_tokens = runs.values.flat_map { |r| r['_tokens'] }.select { |t| counted_run[t['pos']] == t['run'] }
abort "counted reads with #{counted_tokens.size} logs, not #{TARGET}" unless counted_tokens.size == TARGET
s['counted_reads_by_run'] = counted_run.values.tally
runs.each_value { |r| r.delete('_tokens') }
s['runs'] = runs
s['tokens_counted_reads'] = {
  'definition' => 'the run log of each counted read, summed over unique assistant messages: processed = input + cache creation + cache read; output = output tokens',
  'logs' => counted_tokens.size,
  'processed_median' => median(counted_tokens.map { |t| t['processed'] }), 'output_median' => median(counted_tokens.map { |t| t['output'] }),
  'processed_total' => counted_tokens.sum { |t| t['processed'] }, 'output_total' => counted_tokens.sum { |t| t['output'] },
}

# --- bioRxiv comparison not reported in v1.0: the same per-paper readiness ceiling over the v1.0 reports ---
bio = {
  'q4_frame' => Dir.glob(File.join(ROOT, 'survey_v1_1', '{rater3,extension}', 'by_paper', '*', '*__rater3.json')),
  'q3_sample' => Dir.glob(File.join(ROOT, 'survey_q3_2025', 'by_paper', '*', '*__rater3.json')),
}.to_h do |k, files|
  b = files.sort.map { |f| JSON.parse(File.read(f)) }
  c = b.map { |r| x = r['counts'] || {}; sz = x['S'].to_i; sz.zero? ? nil : (x['n_R'].to_i + x['n_RI'].to_i).to_f / sz }.compact
  [k, { 'n' => b.size, 'papers_with_steps' => c.size, 'mean_pct' => (100 * c.sum / c.size).round(1), 'median_pct' => (100 * median(c)).round(1) }]
end
s['biorxiv_readiness_ceiling_per_paper'] = bio

out = {
  'generated_by' => 'stats_medrxiv.rb', 'script_sha256' => Digest::SHA256.file(__FILE__).hexdigest,
  'reader' => "#{MODEL}, effort xhigh, rubric v0.2.5, stage 1",
  'counted_positions' => { 'first' => counted_pos.first, 'last' => last, 'n' => counted_pos.size, 'surplus' => surplus_pos },
  'excluded_positions' => { 'model_fallback' => fallback, 'classifier_stop_D1' => d1 },
  'stratum' => s,
}
path = ARGV[0] || File.join(MX, 'stats_medrxiv_2025.json')
File.write(path, JSON.pretty_generate(out) + "\n")
puts "n=#{s['n']} frame=#{eligible} fpc=#{s['fpc']} n_eff=#{s['n_eff']} last=#{last} surplus=#{surplus_pos.inspect} excluded=#{ex}"
puts "claims " + s['capture_claim'].map { |c, v| "#{c}=#{v['k']}(#{v['pct']}% #{v['ci95'].inspect})" }.join(' ')
puts "stage2 #{s['stage2_positive'].inspect} types #{s['paper_type'].inspect} assessable #{s['assessable']}"
puts "steps C=#{steps} W listed=#{s['wetlab_steps_listed']} counted=#{s['wetlab_steps_counted']} median S=#{s['S_median']} range=#{s['S_range'].inspect}"
puts "axes #{s['axis_scores_pct'].inspect}"
puts "binding #{s['binding_axis_pct'].inspect} single #{s['single_lowest_axis_pct'].inspect} version-among-lowest #{s['version_among_lowest_pct']}"
puts "verdicts #{s['verdicts'].inspect}"
puts "no RI #{s['papers_no_step_at_RI'].inspect} coverage median #{s['coverage_median_pct']} W0 #{s['papers_without_wetlab'].inspect} W>0 #{s['papers_with_wetlab_counted_pct']}%"
puts "ceiling #{s['readiness_ceiling_per_paper'].inspect}"
puts "consistency #{s['consistency'].inspect}"
puts "fetch #{s['fetch'].reject { |k, _| k == 'positions_without_pinned_jats_bytes' }.inspect} missing at #{s['fetch']['positions_without_pinned_jats_bytes'].inspect}"
puts "distinct #{s['distinctness'].inspect}"
puts "assessed_at #{s['assessed_at'].inspect}"
puts "exclusion bound #{s['exclusion_bound'].inspect}"
puts "gaps " + s['gap_types']['papers'].map { |t, v| "#{t}:#{v['k']}(#{v['pct']}%)" }.join(' ') + " malformed=#{s['gap_types']['malformed']}"
runs.each { |k, r| puts "run #{k}: logs=#{r['run_logs']} positions=#{r['positions']} two-logs=#{r['positions_with_two_logs']} models=#{r['model_responses'].inspect} launch=#{r['launch_messages'].inspect}" }
puts "tokens #{s['tokens_counted_reads'].reject { |k, _| k == 'definition' }.inspect} by run #{s['counted_reads_by_run'].inspect}"
puts "not assessable #{s['not_assessable'].inspect}"
puts "pinned outcome where missing #{s['pinned_url_outcome_where_bytes_missing'].inspect}; 2025/12/27 among missing #{s['pinned_url_dated_2025_12_27_among_missing']} of counted #{s['pinned_url_dated_2025_12_27_in_counted_set']}"
puts "sensitivity #{s['sensitivity_assessable_only'].reject { |k, _| k == 'note' }.inspect}"
puts "written #{path}"

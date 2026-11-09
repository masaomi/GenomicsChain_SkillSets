#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 blinded judge (selfapp/round3/expected_r3.json judge). The counted
# measure: every gap of the counted, assessed runs is shown, with nothing that
# says which variant or run it came from, to a model of another family (Codex
# gpt-6-astra) with the frozen question in selfapp/round3/judge_prompt.md.
# Three judge runs, each in its own order; majority per gap.
#
#   ruby scripts/selfapp/r3_judge.rb --build      # count.json -> judge/items.json + judge/key.json
#   ruby scripts/selfapp/r3_judge.rb --run-all    # the three judge runs, back to back, once ever
#   ruby scripts/selfapp/r3_judge.rb --tally      # judge/tally.json (r3_count.rb recomputes it anyway)
#   ruby scripts/selfapp/r3_judge.rb --validate OUTDIR   # before the freeze: the judge on
#                                                        # selfapp/round3/judge_validation_set.json (not a count)
#
# expected_r3.json judge.integrity: every build and every attempt appends a line to
# log/selfapp/r3/judge/judge_log.jsonl before it starts and after it ends; --run-all
# refuses if that log already holds a run-all line, so a judge run is never drawn
# again; answers are written to disk and never printed.
#
# The judge runs as in the preprint §8.7 reading (scripts/tier1_reader_study/study.rb):
# a fresh CODEX_HOME holding only a link to the sign-in, an empty working
# directory, the user's config and rules ignored, read-only sandbox, web search
# and the shell, apps, plugins, skills and other tools disabled. Every attempt is
# written to disk; an answer that used any tool, or does not map every id to
# yes/no, is invalid.

require 'digest'
require 'fileutils'
require 'json'
require 'open3'
require 'time'
require 'timeout'
require 'tmpdir'
require_relative 'r3_anchor'

abort 'run from the repository root' unless File.directory?('.git')
ROOT = 'log/selfapp/r3'
JDIR = File.join(ROOT, 'judge')
PROMPT = 'selfapp/round3/judge_prompt.md'
EXPECTED = JSON.parse(File.read('selfapp/round3/expected_r3.json'))
J = EXPECTED.fetch('judge')
DISABLED = J.fetch('codex_disabled_features')

def item_line(id, gap)
  "#{id}: #{JSON.generate(gap)}"
end

def ordered_ids(ids, seed)
  ids.sort.shuffle(random: Random.new(seed))
end

# judge.order: seed_i = first 16 hex digits of sha256("<freeze_record sha256>:<i>").
def seed_for(i, base)
  Digest::SHA256.hexdigest("#{base}:#{i}")[0, 16].to_i(16)
end

def codex_argv(dir)
  ['codex', 'exec', '--sandbox', 'read-only', '--ignore-user-config', '--ignore-rules', '--ephemeral',
   '--skip-git-repo-check', '-C', dir, '-m', J.fetch('model'), '-c', "model_reasoning_effort=#{J.fetch('effort')}",
   '-c', 'web_search=disabled', *DISABLED.flat_map { |f| ['--disable', f] }, '--json', '-']
end

def parse_codex(stdout)
  events = stdout.each_line.filter_map { |l| JSON.parse(l) rescue nil }
  items = events.select { |e| e['type'] == 'item.completed' }.map { |e| e['item'] }
  messages = items.select { |i| i['type'] == 'agent_message' }
  tools = items.reject { |i| %w[agent_message reasoning].include?(i['type']) }
  done = events.reverse.find { |e| e['type'] == 'turn.completed' }
  { 'text' => messages.last&.dig('text'), 'tool_calls' => tools, 'usage' => done&.dig('usage'),
    'completed' => !done.nil?, 'errors' => events.select { |e| %w[error turn.failed].include?(e['type']) } }
end

# Returns [answers or nil, reason].
def validate_answer(text, ids)
  return [nil, 'no answer text'] if text.nil?

  json = text[/\{.*\}/m]
  return [nil, 'no JSON object'] unless json

  ans = JSON.parse(json)
  return [nil, 'not an object'] unless ans.is_a?(Hash)
  return [nil, "ids differ: missing #{(ids - ans.keys).first(5)}, extra #{(ans.keys - ids).first(5)}"] unless ans.keys.sort == ids.sort

  bad = ans.reject { |_, v| %w[yes no].include?(v.to_s.strip.downcase) }
  return [nil, "values not yes/no: #{bad.keys.first(5)}"] unless bad.empty?

  [ans.transform_values { |v| v.to_s.strip.downcase }, 'ok']
rescue JSON::ParserError => e
  [nil, "JSON parse error: #{e.message[0, 100]}"]
end

# expected_r3.json judge.integrity: during --run-all nothing an answer could be read
# from reaches disk until all three runs have ended.
DEFERRED = []
$defer = false
def emit(path, content)
  if $defer
    DEFERRED << [path, content]
  else
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
  end
end

def flush_deferred
  DEFERRED.each { |path, content| FileUtils.mkdir_p(File.dirname(path)); File.write(path, content) }
  DEFERRED.clear
end

def one_attempt(prompt, ids, out)
  emit(File.join(out, 'prompt.txt'), prompt)
  home = Dir.mktmpdir('r3_judge_home_')
  work = Dir.mktmpdir('r3_judge_work_')
  # Removed on every exit from this attempt (expected_r3.json judge.integrity), also on an exception.
  at_exit_cleanup = -> { [home, work].each { |d| FileUtils.remove_entry(d) if File.exist?(d) } }
  begin
  File.symlink(File.expand_path('~/.codex/auth.json'), File.join(home, 'auth.json'))
  argv = codex_argv(work)
  meta = { 'started_at' => Time.now.utc.iso8601(3), 'argv' => argv, 'codex_home' => home, 'workdir' => work,
           'prompt_sha256' => Digest::SHA256.hexdigest(prompt) }
  meta['codex_cli'] = Open3.capture2e('codex', '--version').first.lines.first.to_s.strip
  stdout = +''
  stderr = +''
  status = nil
  Open3.popen3({ 'CODEX_HOME' => home }, *argv) do |i, o, e, w|
    out_t = Thread.new { stdout << o.read.to_s }
    err_t = Thread.new { stderr << e.read.to_s }
    i.write(prompt)
    i.close
    unless w.join(J.fetch('timeout_seconds'))
      meta['timeout'] = true
      Process.kill('KILL', w.pid) rescue nil
    end
    status = w.value
    out_t.join(5)
    err_t.join(5)
  end
  emit(File.join(out, 'stdout.jsonl'), stdout)
  emit(File.join(out, 'stderr.txt'), stderr)
  parsed = parse_codex(stdout)
  answers, reason = validate_answer(parsed['text'], ids)
  reason = "used #{parsed['tool_calls'].size} tool call(s)" if answers && !parsed['tool_calls'].empty?
  reason = 'CLI did not complete (exit status or turn.completed)' if answers && !(status&.success? && parsed['completed'])
  answers = nil unless parsed['tool_calls'].empty? && status&.success? && parsed['completed']
  workdir_files = Dir.children(work)
  # Nothing the CLI may have kept (sessions, logs) outlives the attempt.
  home_files = Dir.glob(File.join(home, '**', '*'), File::FNM_DOTMATCH).reject { |f| File.basename(f).match?(/\A\.\.?\z/) }
                  .map { |f| f.delete_prefix("#{home}/") }.sort
  FileUtils.remove_entry(home)
  FileUtils.remove_entry(work)
  meta['codex_home_files_removed'] = home_files
  meta.merge!('finished_at' => Time.now.utc.iso8601(3), 'exit' => status&.exitstatus, 'completed' => parsed['completed'],
              'tool_calls' => parsed['tool_calls'], 'usage' => parsed['usage'], 'errors' => parsed['errors'],
              'workdir_files_after' => workdir_files, 'valid' => !answers.nil?, 'reason' => reason)
  emit(File.join(out, 'meta.json'), "#{JSON.pretty_generate(meta)}\n")
  emit(File.join(out, 'answers.json'), "#{JSON.pretty_generate(answers)}\n") if answers
  [answers, meta]
  ensure
    at_exit_cleanup.call
  end
end

JLOG = File.join(JDIR, 'judge_log.jsonl')

def jlog(h)
  FileUtils.mkdir_p(JDIR)
  File.open(JLOG, 'a') { |f| f.flock(File::LOCK_EX); f.puts(JSON.generate(h.merge('utc' => Time.now.utc.iso8601(3)))) }
end

def judge_run(items, order, out_root, attempts, log_to = nil)
  prompt = File.read(PROMPT) + order.map { |id| item_line(id, items.fetch(id)) }.join("\n") + "\n"
  log = []
  attempts.times do |a|
    dir = File.join(out_root, "attempt_#{a + 1}")
    log_to&.call('event' => 'attempt_start', 'dir' => dir, 'prompt_sha256' => Digest::SHA256.hexdigest(prompt))
    answers, meta = one_attempt(prompt, items.keys, dir)
    log_to&.call('event' => 'attempt_end', 'dir' => dir, 'valid' => meta['valid'], 'reason' => meta['reason'],
                 'codex_cli' => meta['codex_cli'], 'argv_sans_dir' => meta['argv'].map { |a| a == meta['workdir'] ? '<DIR>' : a },
                 'answers_sha256' => answers && Digest::SHA256.hexdigest(JSON.generate(answers.sort.to_h)))
    log << meta.slice('started_at', 'valid', 'reason', 'exit', 'completed', 'codex_cli')
    return [answers, log] if answers
  end
  [nil, log]
end

mode = ARGV.shift
case mode
when '--build'
  count = JSON.parse(File.read(File.join(ROOT, 'count.json')))
  FileUtils.mkdir_p(JDIR)
  abort "#{JDIR}/items.json exists" if File.exist?(File.join(JDIR, 'items.json'))
  abort "#{JLOG} exists" if File.exist?(JLOG)
  rows = count['variants'].flat_map do |v, r|
    r['runs'].select { |run| run['status'] == 'assessed' }.flat_map do |run|
      text = File.read(File.join(run.fetch('out'), 'result.txt'))
      report = JSON.parse(JSON.parse(text).fetch('report_json'))
      Array(report['gaps']).each_with_index.map { |g, i| { 'variant' => v, 'seq' => run['seq'], 'index' => i, 'gap' => g } }
    end
  end
  # Ids carry no information: assigned in an order fixed by the gap contents' hashes.
  rows.sort_by! { |r| Digest::SHA256.hexdigest("#{JSON.generate(r['gap'])}:#{r['seq']}:#{r['index']}") }
  width = rows.size.to_s.size
  rows.each_with_index { |r, i| r['id'] = format("G%0#{[width, 2].max}d", i + 1) }
  File.write(File.join(JDIR, 'items.json'), "#{JSON.pretty_generate(rows.to_h { |r| [r['id'], r['gap']] })}\n")
  File.write(File.join(JDIR, 'key.json'), "#{JSON.pretty_generate(rows.to_h { |r| [r['id'], r.slice('variant', 'seq', 'index')] })}\n")
  jlog('event' => 'build', 'items' => rows.size, 'items_sha256' => Digest::SHA256.file(File.join(JDIR, 'items.json')).hexdigest,
       'key_sha256' => Digest::SHA256.file(File.join(JDIR, 'key.json')).hexdigest,
       'count_json_sha256' => Digest::SHA256.file(File.join(ROOT, 'count.json')).hexdigest)
  puts "#{rows.size} items"
when '--run-all'
  items_path = File.join(JDIR, 'items.json')
  freeze = JSON.parse(File.read(File.join(ROOT, 'freeze_record.json')))
  lines = File.exist?(JLOG) ? File.readlines(JLOG).map { |l| JSON.parse(l) } : []
  build = lines.find { |l| l['event'] == 'build' } or abort 'no build line in the judge log'
  abort 'the judge has already been run (judge_log.jsonl holds a run_all line); it is never drawn again' if lines.any? { |l| l['event'] == 'run_all_start' }
  abort 'the ledger already holds a round-3 judge anchor; the judge is never drawn again' if R3Anchor.all.any? { |a| a['stage'] == 'judge' }
  abort 'items.json differs from the build line' unless Digest::SHA256.file(items_path).hexdigest == build['items_sha256']
  # The same check r3_launch.rb makes, except the llm_client config (restored after the launches).
  changed = freeze['files'].select { |f, sha| !f.end_with?('llm_client.yml.r3') && !(File.file?(f) && Digest::SHA256.file(f).hexdigest == sha) }.keys
  abort "frozen files differ from the freeze: #{changed.first(5)}" unless changed.empty?
  codex_now = Open3.capture2e('codex', '--version').first.lines.first.to_s.strip
  abort "Codex CLI #{codex_now} differs from the freeze (#{freeze['codex_cli']}); restore it and run again" unless codex_now == freeze['codex_cli']
  # Preflight: the same CLI and flags on a question that carries no item, so an expired sign-in or an
  # outage stops the judge before its only execution starts. Not an answer to any item.
  pre, pre_meta = one_attempt("Reply with the single word OK.\n", [], File.join(JDIR, 'preflight'))
  pre_ok = pre_meta['exit'] == 0 && pre_meta['completed'] && pre_meta['tool_calls'].empty?
  jlog('event' => 'preflight', 'ok' => pre_ok, 'codex_cli' => pre_meta['codex_cli'])
  abort 'preflight failed (see judge/preflight/); the judge did not start and may be started again' unless pre_ok
  items = JSON.parse(File.read(items_path))
  base = Digest::SHA256.file(File.join(ROOT, 'freeze_record.json')).hexdigest
  me = Digest::SHA256.file(__FILE__).hexdigest
  anchor = R3Anchor.record({ 'stage' => 'judge', 'items_sha256' => build['items_sha256'], 'key_sha256' => build['key_sha256'],
                             'r3_judge_sha256' => me, 'freeze_record_sha256' => base })
  jlog('event' => 'run_all_start', 'freeze_record_sha256' => base, 'items_sha256' => build['items_sha256'],
       'r3_judge_sha256' => me, 'anchor_block' => anchor['block'])
  $defer = true
  held_ends = []
  results = (1..3).map do |i|
    out = File.join(JDIR, "run_#{i}")
    order = ordered_ids(items.keys, seed_for(i, base))
    jlog('event' => 'run_start', 'run' => i, 'order_sha256' => Digest::SHA256.hexdigest(order.join(',')))
    # During the runs only start lines reach the log; attempt_end lines (validity, answer hashes) wait.
    answers, log = judge_run(items, order, out, J.fetch('attempts_per_run'),
                             ->(h) { h['event'] == 'attempt_end' ? held_ends << h.merge('run' => i) : jlog(h.merge('run' => i)) })
    emit(File.join(out, 'run.json'), "#{JSON.pretty_generate('run' => i, 'order' => order, 'attempts' => log, 'answers' => answers)}\n")
    [i, out, answers, log]
  end
  flush_deferred
  $defer = false
  held_ends.each { |h| jlog(h) }
  run_shas = results.map do |i, out, answers, log|
    sha = Digest::SHA256.file(File.join(out, 'run.json')).hexdigest
    jlog('event' => 'run_end', 'run' => i, 'valid' => !answers.nil?, 'attempts' => log.size, 'run_json_sha256' => sha)
    sha
  end
  closing = R3Anchor.record({ 'stage' => 'judge_end', 'run_json_sha256' => run_shas, 'items_sha256' => build['items_sha256'] })
  jlog('event' => 'run_all_end', 'closing_anchor_block' => closing['block'])
  results.each { |i, _, answers, log| puts "judge run #{i}: #{answers ? 'valid' : 'no valid answer'} after #{log.size} attempt(s)" }
when '--tally'
  items = JSON.parse(File.read(File.join(JDIR, 'items.json')))
  key = JSON.parse(File.read(File.join(JDIR, 'key.json')))
  runs = (1..3).map { |i| p = File.join(JDIR, "run_#{i}", 'run.json'); File.exist?(p) ? JSON.parse(File.read(p))['answers'] : nil }
  valid = runs.compact
  per = items.keys.sort.to_h do |id|
    votes = valid.map { |a| a[id] }
    yes = votes.count('yes')
    verdict = if valid.size < 2 then 'no_judgement'
              elsif yes * 2 > votes.size then 'yes'
              elsif yes * 2 == votes.size then 'undecided'
              else 'no'
              end
    [id, { 'votes' => votes, 'verdict' => verdict }.merge(key[id])]
  end
  by_run = per.values.group_by { |r| [r['variant'], r['seq']] }
  variants = %w[V0 V1b].to_h do |v|
    seqs = by_run.keys.select { |vv, _| vv == v }.map(&:last).sort
    hits = seqs.count { |s| by_run[[v, s]].any? { |r| r['verdict'] == 'yes' } }
    [v, { 'runs_with_items' => seqs, 'hits' => hits }]
  end
  unanimous = per.values.count { |r| r['votes'].uniq.size == 1 }
  tally = { 'valid_judge_runs' => valid.size, 'items' => per.size, 'unanimous_items' => unanimous,
            'undecided_items' => per.values.count { |r| r['verdict'] == 'undecided' },
            'variants' => variants, 'yes_items' => per.select { |_, r| r['verdict'] == 'yes' }.keys, 'per_item' => per }
  File.write(File.join(JDIR, 'tally.json'), "#{JSON.pretty_generate(tally)}\n")
  puts JSON.generate(tally.slice('valid_judge_runs', 'items', 'unanimous_items', 'undecided_items', 'variants'))
when '--validate'
  out = ARGV.shift or abort 'give OUTDIR'
  abort "#{out} exists" if File.exist?(out)
  set = JSON.parse(File.read('selfapp/round3/judge_validation_set.json'))['items']
  rows = set.sort_by { |s| Digest::SHA256.hexdigest("#{JSON.generate(s['gap'])}:#{s['source']}") }
  items = rows.each_with_index.to_h { |s, i| [format('G%03d', i + 1), s['gap']] }
  expect = rows.each_with_index.to_h { |s, i| [format('G%03d', i + 1), s.slice('expected', 'source')] }
  FileUtils.mkdir_p(out)
  File.write(File.join(out, 'items.json'), "#{JSON.pretty_generate(items)}\n")
  answers, log = judge_run(items, items.keys.sort.shuffle(random: Random.new(20261104)), out, 1)
  cmp = expect.to_h { |id, e| [id, e.merge('answer' => answers&.dig(id))] }
  wrong = cmp.select { |_, e| %w[yes no].include?(e['expected']) && e['answer'] && e['answer'] != e['expected'] }
  group = lambda do |id, e|
    if e['expected'] == 'yes' then 'must_yes'
    elsif e['expected'] == 'ambiguous' then 'ambiguous'
    elsif !JSON.generate(items[id]).match?(/synthref|reference|transcriptome|tx2gene/i) then 'must_no_not_about_reference'
    else 'must_no_about_reference'
    end
  end
  by_group = cmp.group_by { |id, e| group.(id, e) }.transform_values { |ps| ps.group_by { |_, e| e['answer'] }.transform_values(&:size) }
  summary = { 'note' => 'validation before the freeze; not a count', 'set' => 'selfapp/round3/judge_validation_set.json',
              'items' => items.size, 'valid' => !answers.nil?, 'attempts' => log, 'by_group' => by_group, 'wrong' => wrong }
  File.write(File.join(out, 'validation.json'), "#{JSON.pretty_generate(summary.merge('per_item' => cmp))}\n")
  puts JSON.generate(summary.slice('items', 'valid', 'by_group')), "wrong: #{wrong.size}"
  wrong.each { |id, e| puts "  #{id} expected #{e['expected']} got #{e['answer']} (#{e['source']}): #{JSON.generate(items[id])[0, 220]}" }
else
  abort 'give --build, --run-all, --tally or --validate OUTDIR'
end

# frozen_string_literal: true

# Extension E-2 copy of ../run_read.rb. It differs only in these points:
#   - requires ext2.rb; the one document is P11 (P, V0 and V1 are not read here);
#   - writes under ReaderStudyExt2::OUT;
#   - takes the expected prompt hash from this extension's manifest, and refuses BEFORE
#     creating anything when that manifest is missing, names no prompt hash for P11, or when
#     the prompt rebuilt from the frozen copy differs from it (../run_read.rb creates the read
#     directory first, skips the check when the manifest names no hash, and records a
#     mismatch as a `failed` read that can never be re-run);
#   - the record names the extension.
# Otherwise identical: the prompt is also recomputed inside the call and not sent on mismatch;
# retries, outcomes and records as registered. --pilot reads only the registered fictional
# note (never P11) and, as in ../run_read.rb and E-1, needs no manifest.
#
#   ruby scripts/tier1_reader_study/ext_v1_1_text_20261121/run_read_ext2.rb P11 <config-id> <rep 1..3>
#   ruby scripts/tier1_reader_study/ext_v1_1_text_20261121/run_read_ext2.rb --pilot <config-id>
#
# Refuses to overwrite an existing read. The start is logged before the call
# and the end after it, so a read that dies midway still leaves a trace.

require_relative 'ext2'

S = ReaderStudy
X = ReaderStudyExt2
pilot = ARGV.delete('--pilot')
if pilot
  doc = 'PILOT'
  cfg = S.config(ARGV[0] || abort('usage: --pilot <config-id>'))
  rep = 0
  dir = File.join(X::OUT, 'pilot', cfg[:id], S.now.tr(':', ''))
  expected_prompt_sha = nil
else
  doc, cfg_id, rep_s = ARGV
  abort "usage: run_read_ext2.rb #{X::DOC} <config-id> <rep>" unless doc == X::DOC && rep_s
  cfg = S.config(cfg_id)
  rep = Integer(rep_s)
  abort 'rep must be 1..3' unless (1..3).cover?(rep)
  expected_prompt_sha = X.expected_prompt_sha
  X.prompt_check!(expected_prompt_sha)
  dir = X.read_dir(cfg[:id], rep)
  abort "#{dir}/record.json exists; a read is never re-run" if File.exist?(File.join(dir, 'record.json'))
end
FileUtils.mkdir_p(dir)

log_path = File.join(X::OUT, pilot ? 'pilot_runs.jsonl' : 'runs.jsonl')
log = ->(h) { File.open(log_path, 'a') { |f| f.puts(JSON.generate(h)) } }
key = { 'doc' => doc, 'config' => cfg[:id], 'rep' => rep }
log.call(key.merge('event' => 'start', 'at' => S.now))

BACKOFF = [60, 300].freeze
attempts = []
prompt_sha = nil

llm = lambda do |payload|
  prompt = S.flatten(payload)
  prompt_sha = S.sha(prompt)
  if expected_prompt_sha && prompt_sha != expected_prompt_sha
    raise "prompt #{prompt_sha} differs from the frozen #{expected_prompt_sha}; not sent"
  end

  parsed = nil
  (BACKOFF.size + 1).times do |i|
    started = S.now
    cli = S.run_cli(cfg, prompt)
    File.binwrite(File.join(dir, "attempt#{i + 1}.stdout"), cli[:stdout])
    File.binwrite(File.join(dir, "attempt#{i + 1}.stderr"), cli[:stderr])
    parsed = S.parse(cfg, cli[:stdout])
    failed = S.transport_failure?(cli, parsed)
    attempts << { 'attempt' => i + 1, 'started_at' => started, 'finished_at' => S.now,
                  'argv' => cli[:argv], 'env' => cli[:env], 'exit' => cli[:exit], 'seconds' => cli[:seconds],
                  'timed_out' => cli[:timed_out], 'stdout_sha256' => S.sha(cli[:stdout]),
                  'stdout_bytes' => cli[:stdout].bytesize, 'stderr_tail' => cli[:stderr].to_s[-600..] || cli[:stderr],
                  'transport_failure' => failed,
                  'cli_report' => parsed.reject { |k, _| k == :text }.transform_keys(&:to_s) }
    break unless failed
    sleep BACKOFF[i] if BACKOFF[i]
  end

  if parsed[:text].to_s.strip.empty?
    { 'status' => 'error', 'error' => "no answer after #{attempts.size} attempt(s)" }
  else
    File.binwrite(File.join(dir, 'answer.txt'), parsed[:text])
    { 'status' => 'ok', 'response' => { 'content' => parsed[:text] }, 'provider' => "#{cfg[:family]}-cli",
      'model' => Array(parsed[:model_returned]).first || cfg[:model] }
  end
end

outcome = nil
error = nil
result = nil
begin
  result = S::A::Assessor.new(llm: llm).run(S.assess_args(doc))
  File.write(File.join(dir, 'report.json'), result['report_json'])
  outcome = 'assessed'
rescue StandardError => e
  error = { 'class' => e.class.name, 'message' => e.message.to_s[0, 2000] }
  outcome = attempts.empty? || attempts.last['transport_failure'] ? 'failed' : 'invalid'
end

record = key.merge(
  'study' => S::STUDY_ID, 'extension' => X::EXT_ID, 'pilot' => !pilot.nil?,
  'configuration' => cfg.transform_keys(&:to_s),
  'prompt_sha256' => prompt_sha, 'prompt_sha256_expected' => expected_prompt_sha,
  'outcome' => outcome, 'error' => error, 'attempts' => attempts,
  'report_sha256' => result && S.sha(result['report_json']),
  'counts' => result&.dig('derived', 'counts'), 'guards' => result&.dig('guards'),
  'recorded_at' => S.now
)
File.write(File.join(dir, 'record.json'), JSON.pretty_generate(record) + "\n")
log.call(key.merge('event' => 'end', 'at' => S.now, 'outcome' => outcome,
                   'counts' => record['counts'], 'attempts' => attempts.size))
puts "#{doc} #{cfg[:id]} rep#{rep}: #{outcome} #{record['counts']&.slice('S', 'n_RI', 'n_NI', 'n_X')} #{error&.dig('message')}"

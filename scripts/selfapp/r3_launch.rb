#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 launch (selfapp/round3/expected_r3.json run_inputs.launcher, k.route,
# model_rule.precheck, registration). The only route by which gc_tier1_assess
# runs on V0 or V1b after the freeze.
#
#   ruby scripts/selfapp/r3_launch.rb --precheck        # llm_call precheck (never counted)
#   ruby scripts/selfapp/r3_launch.rb --dry V0|V1b      # dry run (never counted)
#   ruby scripts/selfapp/r3_launch.rb V0|V1b            # a live, countable run
#
# Before and after every launch it checks that every frozen file still has its
# frozen sha256, that the instance llm_client.yml equals the frozen
# log/selfapp/r3/llm_client.yml.r3, and that the kairos-chain, Claude Code and
# Codex CLI versions equal those in the freeze record. It stops before a launch
# if any check fails, and a live launch also needs a passing precheck in the
# round-3 log. It runs scripts/selfapp/s4c_launch.rb unchanged with the round-3
# --log and --out-root, records both checks in log/selfapp/r3/launch_checks.jsonl,
# and exits non-zero when the check after the launch fails.

require 'digest'
require 'json'
require 'open3'
require 'time'
require_relative 'r3_anchor'

abort 'run from the repository root' unless File.directory?('.git')
ROOT = 'log/selfapp/r3'
LOG = File.join(ROOT, 'launches.jsonl')
CHECKS = File.join(ROOT, 'launch_checks.jsonl')
CONFIG = '.kairos/skillsets/llm_client/config/llm_client.yml'

mode = :live
mode = :dry if ARGV.delete('--dry')
mode = :precheck if ARGV.delete('--precheck')
variant = ARGV.shift
abort 'give V0 or V1b' if mode != :precheck && !%w[V0 V1b].include?(variant)

freeze = JSON.parse(File.read(File.join(ROOT, 'freeze_record.json')))
frozen_at = Time.parse(freeze.fetch('frozen_at'))
config_sha = freeze.fetch('files').fetch(File.join(ROOT, 'llm_client.yml.r3'))
model = JSON.parse(File.read('selfapp/round3/expected_r3.json')).dig('run_inputs', 'llm', 'model')

def version_of(*cmd)
  out, = Open3.capture2e(*cmd)
  out.lines.first.to_s.strip
rescue StandardError => e
  "error: #{e.class}"
end

check = lambda do
  changed = freeze['files'].reject { |f, sha| File.file?(f) && Digest::SHA256.file(f).hexdigest == sha }.keys
  cfg = File.file?(CONFIG) ? Digest::SHA256.file(CONFIG).hexdigest : nil
  versions = { 'kairos_chain' => version_of('kairos-chain', '--version'), 'claude_cli' => version_of('claude', '--version'),
               'codex_cli' => version_of('codex', '--version') }
  { 'frozen_files_changed' => changed, 'config_sha256' => cfg, 'config_ok' => cfg == config_sha,
    'versions' => versions, 'versions_ok' => versions.all? { |k, v| v == freeze[k] } }
end
clean = ->(c) { c['frozen_files_changed'].empty? && c['config_ok'] && c['versions_ok'] }
log_lines = -> { File.exist?(LOG) ? File.readlines(LOG).map { |l| JSON.parse(l) } : [] }

# model_rule.precheck: a passing precheck after frozen_at must exist before any live launch.
precheck_passed = lambda do
  log_lines.call.select { |l| l['event'] == 'start' && l['kind'] == 'llm_call' && Time.parse(l['utc']) > frozen_at }.any? do |l|
    path = File.join(l['out'], 'result.txt')
    next false unless File.exist?(path)

    r = (JSON.parse(File.read(path)) rescue {})
    r.dig('response', 'model_observed') == model
  end
end

args = case mode
       when :live then File.join(ROOT, 'args', "t1_#{variant}.json")
       when :dry then File.join(ROOT, 'args', "t1_#{variant}_dry.json")
       else File.join(ROOT, 'args', 'llm_precheck.json')
       end
tool = mode == :precheck ? 'llm_call' : 'gc_tier1_assess'
args_sha = Digest::SHA256.file(args).hexdigest
prior = log_lines.call.count { |l| l['event'] == 'start' && l['input_sha256'] == args_sha }
label = case mode
        when :live then "r3_#{variant}_#{prior + 1}"
        when :dry then "r3_#{variant}_dry_#{prior + 1}"
        else "r3_llm_precheck_#{prior + 1}"
        end

before = check.call
record = { 'utc' => Time.now.utc.iso8601(3), 'label' => label, 'mode' => mode.to_s, 'args' => args, 'args_sha256' => args_sha,
           'before' => before }
refusal = if !clean.(before) then "checks before launch failed: #{JSON.generate(before)}"
          elsif mode == :live && !precheck_passed.call then "no passing precheck (model_observed #{model}) in #{LOG} after frozen_at"
          end
if refusal
  File.open(CHECKS, 'a') { |f| f.puts(JSON.generate(record.merge('launched' => false, 'refusal' => refusal))) }
  abort "not launched: #{refusal}"
end

# expected_r3.json anchors: every live launch is announced in the ledger before it starts.
if mode == :live
  anchor = R3Anchor.record({ 'stage' => 'launch', 'label' => label, 'input_sha256' => args_sha,
                             'freeze_record_sha256' => Digest::SHA256.file(File.join(ROOT, 'freeze_record.json')).hexdigest,
                             'r3_launch_sha256' => Digest::SHA256.file(__FILE__).hexdigest,
                             's4c_launch_sha256' => Digest::SHA256.file('scripts/selfapp/s4c_launch.rb').hexdigest })
  record['anchor_block'] = anchor['block']
end
# expected_r3.json registration.cli_versions: no self-update of the Claude Code CLI during the round.
ok = system({ 'DISABLE_AUTOUPDATER' => '1' }, 'ruby', 'scripts/selfapp/s4c_launch.rb', '--tool', tool, '--args', args, '--label', label,
            '--out-root', File.join(ROOT, 'launches'), '--log', LOG)
after = check.call
File.open(CHECKS, 'a') { |f| f.puts(JSON.generate(record.merge('launched' => true, 'launcher_exit_ok' => ok, 'after' => after))) }
# expected_r3.json anchors.launch_end: the report's hash goes to the ledger before anything reads it.
if mode == :live
  lines = log_lines.call
  start = lines.reverse.find { |l| l['event'] == 'start' && l['label'] == label }
  fin = start && lines.reverse.find { |l| l['event'] == 'end' && l['seq'] == start['seq'] }
  R3Anchor.record({ 'stage' => 'launch_end', 'label' => label, 'seq' => start&.dig('seq'),
                    'status' => fin&.dig('status'), 'result_sha256' => fin&.dig('result_sha256') })
end
if mode == :precheck
  passed = precheck_passed.call
  puts(passed ? "precheck passed: model_observed #{model}" : "precheck FAILED: model_observed is not #{model}; no live launch will start")
  exit(passed && clean.(after) ? 0 : 1)
end
unless clean.(after)
  warn "check after launch failed (the round will not be registered): #{JSON.generate(after)}"
  exit 1
end
exit(ok ? 0 : 1)

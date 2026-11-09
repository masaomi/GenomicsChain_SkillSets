#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 freeze (selfapp/round3/expected_r3.json freeze). Written once: refuses
# when log/selfapp/r3/freeze_record.json exists (freeze.final).
#
#   ruby scripts/selfapp/r3_freeze.rb
#
# Checks that r3_make.rb reproduces every built file byte for byte, re-runs the
# rule self-test and the calibration on the 108 earlier reports into files, then
# records frozen_at (UTC) and the sha256 of every frozen file.

require 'digest'
require 'json'
require 'open3'
require 'time'
require_relative 'r3_anchor'

abort 'run from the repository root' unless File.directory?('.git')
ROOT = 'log/selfapp/r3'
RECORD = File.join(ROOT, 'freeze_record.json')
abort "#{RECORD} exists: the first freeze is final (expected_r3.json freeze.final)" if File.exist?(RECORD)
abort 'the ledger already holds a round-3 anchor: the first freeze is final' unless R3Anchor.all.empty?
%w[launches.jsonl launches launch_checks.jsonl judge].each do |r|
  abort "#{ROOT}/#{r} exists: a round-3 run record exists before this freeze" if File.exist?(File.join(ROOT, r))
end

def run!(*cmd)
  out, status = Open3.capture2e(*cmd)
  abort "#{cmd.join(' ')} failed:\n#{out}" unless status.success?
  out
end

run!('ruby', 'scripts/selfapp/r3_make.rb', '--check-only')
selftest = run!('ruby', 'scripts/selfapp/r3_count.rb', '--selftest')
File.write(File.join(ROOT, 'freeze_selftest.txt'), selftest)

reports = Dir.glob('log/selfapp/s4c/launches/0{15,16,17,18,19,20}_*/result.txt').sort +
          Dir.glob('log/tier1_reader_study_20261018/reads/{V0,V1}/*/rep*/report.json').sort
abort "expected 108 earlier reports, found #{reports.size}" unless reports.size == 108
calibration = run!('ruby', 'scripts/selfapp/r3_count.rb', '--calibrate', *reports)
File.write(File.join(ROOT, 'freeze_calibration.json'), calibration)
cal = JSON.parse(calibration)

frozen = %w[
  selfapp/round3/design_r3.md selfapp/round3/expected_r3.json selfapp/round3/variant_v1b.json
  selfapp/round3/rule_examples.json selfapp/round3/judge_prompt.md selfapp/round3/judge_validation_set.json
  selfapp/round3/V1b/synthetic_manuscript.md
  scripts/selfapp/r3_make.rb scripts/selfapp/r3_count.rb scripts/selfapp/r3_judge.rb scripts/selfapp/r3_launch.rb
  scripts/selfapp/r3_anchor.rb
  scripts/selfapp/r3_freeze.rb scripts/selfapp/s4c_launch.rb
] + %w[t1_V0.json t1_V1b.json t1_V0_dry.json t1_V1b_dry.json llm_precheck.json].map { |f| File.join(ROOT, 'args', f) } +
         %w[args_manifest.json llm_client.yml.r3 freeze_selftest.txt freeze_calibration.json judge_validation/validation.json judge_validation_v2/validation.json judge_validation_v3/validation.json judge_validation_v4/validation.json].map { |f| File.join(ROOT, f) } +
         Dir.glob('.kairos/skillsets/genomicschain_tier1/**/*').select { |f| File.file?(f) }.sort +
         Dir.glob('.kairos/skillsets/llm_client/**/*').select { |f| File.file?(f) && !f.match?(%r{/llm_client/(config|test)/}) }.sort
missing = frozen.reject { |f| File.file?(f) }
abort "missing frozen files: #{missing.join(', ')}" unless missing.empty?

# Read exactly as r3_launch.rb reads them (first line, stripped), so the two compare equal.
first_line = ->(*cmd) { Open3.capture2e(*cmd).first.lines.first.to_s.strip }
record = {
  'round' => 3,
  'frozen_at' => Time.now.utc.iso8601(3),
  'written_by' => 'scripts/selfapp/r3_freeze.rb',
  'git_head' => run!('git', 'rev-parse', 'HEAD').strip,
  'kairos_chain' => first_line.('kairos-chain', '--version'),
  'claude_cli' => first_line.('claude', '--version'),
  'codex_cli' => first_line.('codex', '--version'),
  'instance_llm_client_yml_sha256' => Digest::SHA256.file('.kairos/skillsets/llm_client/config/llm_client.yml').hexdigest,
  'selftest' => selftest.strip,
  'calibration' => { 'files' => cal['files'], 'gaps' => cal['gaps'], 'files_with_capture' => cal['files_with_capture'] },
  'files' => frozen.to_h { |f| [f, Digest::SHA256.file(f).hexdigest] }
}
# The anchor is written before the record, so a failed anchor leaves nothing and the freeze can be retried.
bytes = "#{JSON.pretty_generate(record)}\n"
anchor = R3Anchor.record({ 'stage' => 'freeze', 'frozen_at' => record['frozen_at'],
                           'freeze_record_sha256' => Digest::SHA256.hexdigest(bytes) })
File.write(RECORD, bytes)
puts "ledger anchor: block #{anchor['block']}"
puts "frozen_at #{record['frozen_at']}: #{record['files'].size} files; #{record['selftest']}; " \
     "calibration #{cal['files_with_capture']}/#{cal['files']} files with a capture"
puts "freeze_record sha256 #{Digest::SHA256.file(RECORD).hexdigest}"

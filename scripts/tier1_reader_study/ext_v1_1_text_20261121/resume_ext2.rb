# frozen_string_literal: true

# Extension E-2, deviation D-1 (EXTENSION_E2.md §8, 2026-11-25). Not one of the five registered
# scripts and changes none of them.
#
# A read whose every attempt was refused by its provider at the account level -- a usage limit or
# a workspace without credits, before any model read the prompt -- is treated as not sent. This
# script moves such a read's directory (never deletes it) to reads_refused_quota/, logs the move in
# refused_quota.jsonl, and runs the registered plan in its registered order, one read at a time,
# through the registered run_read_ext2.rb. It stops right after the first new read refused this
# way, moving it too, so a limit that comes back mid-run costs one refused read, not the rest.
#
#   ruby scripts/tier1_reader_study/ext_v1_1_text_20261121/resume_ext2.rb --dry-run        # list only
#   ruby scripts/tier1_reader_study/ext_v1_1_text_20261121/resume_ext2.rb --move-refused   # move only
#   ruby scripts/tier1_reader_study/ext_v1_1_text_20261121/resume_ext2.rb                  # move, then run
#
# Deviation D-2 (§8, 2026-11-25) adds --except: set-ups whose id starts with one of the given
# prefixes are skipped in this run (left for a later run); the others keep the registered order.
#   ruby scripts/tier1_reader_study/ext_v1_1_text_20261121/resume_ext2.rb --except fable51,fable52
require_relative 'ext2'

S = ReaderStudy
X = ReaderStudyExt2
EXCEPT = (i = ARGV.index('--except')) ? ARGV.fetch(i + 1).split(',') : []
REFUSED_DIR = File.join(X::OUT, 'reads_refused_quota')
REFUSED_LOG = File.join(X::OUT, 'refused_quota.jsonl')
# What the three CLIs printed on 2026-11-25 when the account refused the call.
SIGNATURE = /usage_limit_reached|hit your \S+ limit|out of credits/i

# The answer is "refused" only when the read failed and EVERY attempt's stdout carries a refusal
# signature and reports no model output.
def refused_cause(dir)
  rec = JSON.parse(File.read(File.join(dir, 'record.json')))
  return nil unless rec['outcome'] == 'failed'

  causes = rec['attempts'].map do |a|
    out = File.read(File.join(dir, "attempt#{a['attempt']}.stdout"))
    usage = a.dig('cli_report', 'usage') || {}
    produced = usage.values_at('output_tokens', 'outputTokens').compact.sum
    return nil if produced.positive? || out !~ SIGNATURE

    out[SIGNATURE]
  end
  causes.uniq.join('; ')
end

def move_refused!
  moved = []
  X.plan.each do |r|
    dir = X.read_dir(r[:config], r[:rep])
    next unless File.exist?(File.join(dir, 'record.json'))

    cause = refused_cause(dir)
    next unless cause

    rec_sha = S.sha(File.read(File.join(dir, 'record.json')))
    dest = File.join(REFUSED_DIR, r[:config], "rep#{r[:rep]}", S.now.tr(':', ''))
    FileUtils.mkdir_p(File.dirname(dest))
    FileUtils.mv(dir, dest)
    entry = { 'config' => r[:config], 'rep' => r[:rep], 'cause' => cause, 'record_sha256' => rec_sha,
              'moved_to' => dest.delete_prefix("#{S::ROOT}/"), 'moved_at' => S.now }
    File.open(REFUSED_LOG, 'a') { |f| f.puts(JSON.generate(entry)) }
    moved << entry
  end
  moved.each { |e| puts "moved refused read #{e['config']} rep#{e['rep']} (#{e['cause']})" }
  moved
end

if ARGV.include?("--dry-run")
  X.plan.each do |r|
    dir = X.read_dir(r[:config], r[:rep])
    next unless File.exist?(File.join(dir, "record.json"))

    cause = refused_cause(dir)
    puts "would move #{r[:config]} rep#{r[:rep]} (#{cause})" if cause
  end
  exit
end
move_refused!
exit if ARGV.include?('--move-refused')

X.prompt_check!(X.expected_prompt_sha) # refuses before the freeze or on a changed prompt
runner = File.join(__dir__, 'run_read_ext2.rb')
X.plan.each do |r|
  dir = X.read_dir(r[:config], r[:rep])
  next if File.exist?(File.join(dir, 'record.json'))
  next if EXCEPT.any? { |p| r[:config].start_with?(p) }

  ok = system('ruby', runner, r[:doc], r[:config], r[:rep].to_s)
  warn "read #{r.inspect} exited #{$?.exitstatus}" unless ok
  next unless File.exist?(File.join(dir, 'record.json')) && refused_cause(dir)

  move_refused!
  puts "stopped: #{r[:config]} rep#{r[:rep]} was refused by its provider; resume after the limit resets"
  exit 3
end
puts 'plan done'

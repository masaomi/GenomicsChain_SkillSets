# frozen_string_literal: true

# Extension E-2: the 63 reads (21 set-ups x P11 x 3 repetitions) in one stream, one read at a
# time: repetition, then set-up in the order the registered study lists its 17 followed by
# E-1's four. Each read is its own process (run_read_ext2.rb); recorded reads are skipped, so
# an interrupted run resumes without re-running anything. Refuses to start before the freeze,
# or when the prompt rebuilt from the frozen copy differs from the manifest's.
#
#   ruby scripts/tier1_reader_study/ext_v1_1_text_20261121/run_plan_ext2.rb [--list]
require_relative 'ext2'

S = ReaderStudy
X = ReaderStudyExt2
PLAN = X.plan

if ARGV.include?('--list')
  PLAN.each_with_index { |r, i| puts "#{i + 1}\t#{r[:doc]}\t#{r[:config]}\t#{r[:rep]}" }
  puts "total #{PLAN.size}"
  exit
end

X.prompt_check!(X.expected_prompt_sha) # refuses before the freeze or on a changed prompt
runner = File.join(__dir__, 'run_read_ext2.rb')
PLAN.each do |r|
  next if File.exist?(File.join(X.read_dir(r[:config], r[:rep]), 'record.json'))

  ok = system('ruby', runner, r[:doc], r[:config], r[:rep].to_s)
  warn "read #{r.inspect} exited #{$?.exitstatus}" unless ok
end
puts 'plan done'

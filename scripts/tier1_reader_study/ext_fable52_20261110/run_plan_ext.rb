# frozen_string_literal: true

# Extension E-1: the 36 added reads (claude-fable-5-2 x 4 efforts x P, V0, V1 x 3 repetitions)
# in one stream, in the registered order: repetition, then document (P, V0, V1), then effort
# (low, medium, high, xhigh). Each read is its own process; recorded reads are skipped.
#
#   ruby scripts/tier1_reader_study/ext_fable52_20261110/run_plan_ext.rb [--list]
require_relative 'ext'

S = ReaderStudy
PLAN = (1..3).flat_map do |rep|
  S::DOC_ORDER.flat_map { |doc| ReaderStudyExt::CONFIGS.map { |c| { doc: doc, config: c[:id], rep: rep } } }
end

if ARGV.include?('--list')
  PLAN.each_with_index { |r, i| puts "#{i + 1}\t#{r[:doc]}\t#{r[:config]}\t#{r[:rep]}" }
  puts "total #{PLAN.size}"
  exit
end

runner = File.join(__dir__, 'run_read_ext.rb')
PLAN.each do |r|
  dir = File.join(ReaderStudyExt::OUT, 'reads', r[:doc], r[:config], "rep#{r[:rep]}")
  next if File.exist?(File.join(dir, 'record.json'))
  ok = system('ruby', runner, r[:doc], r[:config], r[:rep].to_s)
  warn "read #{r.inspect} exited #{$?.exitstatus}" unless ok
end
puts 'plan done'

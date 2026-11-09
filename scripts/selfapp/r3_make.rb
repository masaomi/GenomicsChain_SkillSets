#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 of the self-check (selfapp/round3/design_r3.md): build the V1b
# manuscript from V0 by the edits in selfapp/round3/variant_v1b.json, check
# that no release residue is left, and write the gc_tier1_assess arguments for
# V0 and V1b in the same form round 1 used (scripts/selfapp/s4c_args.rb).
#
#   ruby scripts/selfapp/r3_make.rb [--out log/selfapp/r3] [--check-only]
#
# Writes selfapp/round3/V1b/synthetic_manuscript.md and <out>/args/t1_{V0,V1b}.json
# plus <out>/args_manifest.json. An existing output file is only accepted when
# its bytes equal what would be written; otherwise the script stops, so a
# frozen file is never silently replaced.

require 'digest'
require 'fileutils'
require 'json'
require 'optparse'

opts = { out: 'log/selfapp/r3', check_only: false, replace: false }
OptionParser.new do |o|
  o.on('--out DIR') { |v| opts[:out] = v }
  o.on('--check-only') { opts[:check_only] = true }
  # Drafting only: replace differing outputs while the round is not frozen.
  o.on('--replace-unfrozen') { opts[:replace] = true }
end.parse!
abort 'run from the repository root' unless File.directory?('.git')
abort '--replace-unfrozen refused: freeze_record.json exists' if opts[:replace] && File.exist?(File.join(opts[:out], 'freeze_record.json'))

SPEC = JSON.parse(File.read('selfapp/round3/variant_v1b.json'))
EXPECTED = JSON.parse(File.read('selfapp/round3/expected_r3.json'))
V1B_PATH = 'selfapp/round3/V1b/synthetic_manuscript.md'

base_path = SPEC.dig('base', 'path')
base = File.binread(base_path).force_encoding('UTF-8')
abort "#{base_path} is not valid UTF-8" unless base.valid_encoding?
base_sha = Digest::SHA256.hexdigest(base)
abort "V0 manuscript sha256 #{base_sha} != #{SPEC.dig('base', 'sha256')}" unless base_sha == SPEC.dig('base', 'sha256')

text = base.dup
SPEC['edits'].each do |e|
  n = text.scan(e['before']).size
  abort "edit #{e['before'].inspect}: #{n} occurrences, expected #{e['occurrences']}" unless n == e['occurrences']
  text = text.gsub(e['before'], e['after'])
end

# Whole document, not line by line, so a match spanning a line break is caught too.
residue = SPEC.dig('residue_check', 'patterns').flat_map do |pat|
  re = Regexp.new(pat, Regexp::IGNORECASE)
  text.to_enum(:scan, re).map do
    m = Regexp.last_match
    "#{pat} @line #{text[0...m.begin(0)].count("\n") + 1}: #{m[0].inspect}"
  end
end
abort "release residue in V1b:\n#{residue.join("\n")}" unless residue.empty?

# Every changed line, for the record: V0 and V1b must differ only where an edit applied.
changed = base.lines.zip(text.lines).each_with_index.reject { |(a, b), _| a == b }
                                                       .map { |(a, b), i| { 'line' => i + 1, 'v0' => a.chomp, 'v1b' => b.chomp } }
abort 'line count changed' unless base.lines.size == text.lines.size

files = {}
write = lambda do |path, bytes|
  if File.exist?(path)
    unless File.binread(path) == bytes.b
      abort "#{path} exists with different bytes; not replacing" unless opts[:replace] && !opts[:check_only]

      File.binwrite(path, bytes)
    end
  elsif !opts[:check_only]
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, bytes)
  end
  files[path] = Digest::SHA256.hexdigest(bytes)
end

write.call(V1B_PATH, text)

run = EXPECTED.fetch('run_inputs')
{ 'V0' => base, 'V1b' => text }.each do |v, content|
  args = {
    'canonical_id' => { 'kind' => 'text_sha256', 'value' => Digest::SHA256.hexdigest(content) },
    'sources' => [{ 'kind' => 'paper_text', 'ref' => 'synthetic_manuscript.md', 'content' => content }],
    'funnel_stage' => run.fetch('funnel_stage'),
    'assessor_id' => run.fetch('assessor_id'),
    'operator_id' => run.fetch('operator_id'),
    'assessed_at' => run.fetch('assessed_at'),
    'llm' => run.fetch('llm'),
    'record_llm_exchange' => true
  }
  write.call(File.join(opts[:out], 'args', "t1_#{v}.json"), "#{JSON.pretty_generate(args)}\n")
  # Dry runs check the tool's gates without an LLM call (assessor.rb dry_run); their
  # bytes differ from the live args, so they can never be counted (expected_r3.json k).
  write.call(File.join(opts[:out], 'args', "t1_#{v}_dry.json"), "#{JSON.pretty_generate(args.merge('dry_run' => true))}\n")
end

# expected_r3.json model_rule.precheck: the same call round 1 made (log/selfapp/s4c/launches/003_llm_precheck).
precheck = { 'messages' => [{ 'role' => 'user', 'content' => 'Reply with the single word OK.' }],
             'model' => run.dig('llm', 'model'), 'provider_override' => run.dig('llm', 'provider') }
write.call(File.join(opts[:out], 'args', 'llm_precheck.json'), "#{JSON.pretty_generate(precheck)}\n")

manifest = {
  'written_by' => 'scripts/selfapp/r3_make.rb',
  'script_sha256' => Digest::SHA256.file(__FILE__).hexdigest,
  'variant_spec_sha256' => Digest::SHA256.file('selfapp/round3/variant_v1b.json').hexdigest,
  'expected_sha256' => Digest::SHA256.file('selfapp/round3/expected_r3.json').hexdigest,
  'v0_manuscript_sha256' => base_sha,
  'v1b_manuscript_sha256' => Digest::SHA256.hexdigest(text),
  'changed_lines' => changed,
  'files' => files
}
write.call(File.join(opts[:out], 'args_manifest.json'), "#{JSON.pretty_generate(manifest)}\n")

puts "V1b: #{changed.size} lines changed, residue 0; v1b sha256 #{manifest['v1b_manuscript_sha256']}"
puts(opts[:check_only] ? 'check only: nothing written' : "wrote #{files.size} files")

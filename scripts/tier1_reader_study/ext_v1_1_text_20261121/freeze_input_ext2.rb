# frozen_string_literal: true

# Extension E-2: freeze P11 once, before registration. Copies the transformed text of version
# 1.1 of the paper (preprint.md only, no supplements) into this extension's inputs/, builds the
# prompt it will be sent as (read back from the frozen copy by the registered
# ReaderStudy.prompt_for), and writes manifest.json naming every hash the reads depend on.
# Refuses when a frozen input or a manifest already exists -- a second freeze would be a
# different extension. The manifest is written last, so its presence means the freeze finished.
#
# Adapted from ../freeze_inputs.rb: one document instead of four, this extension's own
# directory, the code list extended by E-1's ext.rb and this extension's scripts, and three
# added records: the registered prompts recomputed with today's code, the code files whose
# hash differs from the registered manifest, and the package and gem versions loaded.
#
#   ruby scripts/tier1_reader_study/ext_v1_1_text_20261121/freeze_input_ext2.rb

require_relative 'ext2'

S = ReaderStudy
X = ReaderStudyExt2
[X.manifest_path, X.input_path, X.prompt_path].each do |p|
  next unless File.exist?(p)

  abort "#{p} exists; the input is already frozen and nothing is overwritten " \
        '(if no manifest exists, nothing was registered: remove inputs/ by hand to retry)'
end
src = File.join(S::ROOT, X::DOCUMENT[:source])
abort "missing source #{src}" unless File.exist?(src)
registered = S.manifest

def file_sha(rel) = Digest::SHA256.file(File.join(S::ROOT, rel)).hexdigest

def capture(*cmd)
  out, = Open3.capture2e(*cmd)
  out.strip.lines.first.to_s.strip
rescue StandardError => e
  "unavailable: #{e.class}"
end

def json_version(rel) = JSON.parse(File.read(File.join(S::ROOT, rel)))['version']

def gem_version(name) = Gem::Specification.find_all_by_name(name).map(&:version).max&.to_s

FileUtils.mkdir_p(X::INPUTS)
raw = File.binread(src)
text = S.transform(raw, X::DOCUMENT[:transform])
File.binwrite(X.input_path, text)
prompt = S.prompt_for(X::DOC)
File.binwrite(X.prompt_path, prompt)
documents = {
  X::DOC => {
    'source' => X::DOCUMENT[:source], 'source_sha256' => S.sha(raw), 'source_bytes' => raw.bytesize,
    'transform' => X::DOCUMENT[:transform], 'content_sha256' => S.sha(text), 'content_bytes' => text.bytesize,
    'ref' => X::DOCUMENT[:ref], 'source_declares_sha256' => X::DOCUMENT[:declare_sha256],
    'supplements_supplied' => false, 'placeholders' => text.scan(/@@[A-Z0-9_]+@@/).tally,
    'prompt_sha256' => S.sha(prompt), 'prompt_bytes' => prompt.bytesize
  }
}

# The prompt-building path, tested on the registered documents with today's code.
recomputed = registered['documents'].keys.to_h do |doc|
  expected = registered.dig('documents', doc, 'prompt_sha256')
  now = S.sha(S.prompt_for(doc))
  [doc, { 'registered' => expected, 'now' => now, 'same' => now == expected }]
end

ext_dir = __dir__.delete_prefix("#{S::ROOT}/")
code_files = registered['code_sha256'].keys + ['scripts/tier1_reader_study/ext_fable52_20261110/ext.rb'] +
             %w[ext2.rb freeze_input_ext2.rb run_read_ext2.rb run_plan_ext2.rb analyze_ext2.rb].map { |f| "#{ext_dir}/#{f}" }
code = code_files.to_h { |f| [f, file_sha(f)] }
differs = registered['code_sha256'].reject { |f, h| code[f] == h }
                                   .to_h { |f, h| [f, { 'registered' => h, 'now' => code[f] }] }

manifest = {
  'study' => S::STUDY_ID,
  'extension' => X::EXT_ID,
  'frozen_at' => S.now,
  'git_head' => capture('git', '-C', S::ROOT, 'rev-parse', 'HEAD'),
  'registered_manifest_sha256' => S.sha(File.read(S.manifest_path)),
  'documents' => documents,
  'configurations' => S.configs.map { |c| c.transform_keys(&:to_s) },
  'plan' => { 'reads' => X.plan.size, 'order' => 'one stream: repetition, then set-up in configurations order' },
  'code_sha256' => code,
  'code_differs_from_registered' => differs,
  'registered_prompts_recomputed' => recomputed,
  'loaded' => {
    'genomicschain_tier1' => json_version('genomicschain_tier1/skillset.json'),
    'llm_client' => json_version('.kairos/skillsets/llm_client/skillset.json'),
    'kairos-chain' => KairosMcp::VERSION,
    'json_schemer' => gem_version('json_schemer'), 'json-schema' => gem_version('json-schema')
  },
  'cli_versions' => {
    'claude' => capture('claude', '--version'),
    'codex' => capture('codex', '--version'),
    'cursor-agent' => capture('cursor-agent', '--version'),
    'ruby' => RUBY_DESCRIPTION
  },
  'rubric_hash' => S::A::PreCommit.rubric_hash
}
File.write(X.manifest_path, JSON.pretty_generate(manifest) + "\n")
d = documents[X::DOC]
puts "#{X::DOC}: source #{d['source_sha256'][0, 12]} (#{d['source_bytes']} B)  content #{d['content_sha256'][0, 12]} " \
     "(#{d['content_bytes']} B)  prompt #{d['prompt_sha256'][0, 12]} (#{d['prompt_bytes']} B)"
recomputed.each { |doc, r| puts "registered #{doc} prompt recomputed: #{r['same'] ? 'same' : "DIFFERENT (#{r['now'][0, 12]})"}" }
differs.each_key { |f| puts "code differs from the registered manifest: #{f}" }
puts "manifest #{S.sha(File.read(X.manifest_path))}"

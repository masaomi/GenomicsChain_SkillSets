# frozen_string_literal: true

# Extension E-2 (drafted 2026-11-21; registered only once the text is near-final) of the
# Tier-1 reader study: the 21 reader set-ups of the registered study (../PREREGISTRATION.md,
# ledger block #72) and of extension E-1 (../ext_fable52_20261110/EXTENSION_E1.md) each read
# ONE new document, P11 -- the text of version 1.1 of the paper after the registered `strip`
# transform, supplied without supplements -- three times. 63 reads.
#
# Nothing of the registered study or of E-1 is changed. This file loads both unchanged (E-1's
# ext.rb appends its four set-ups to ReaderStudy.configs), then adds what the registered
# harness cannot take without an edit: its DOCUMENTS hash is frozen and its `content` reads
# only the registered inputs/. So P11 is served by two dispatching overrides of
# ReaderStudy.content and ReaderStudy.assess_args; every other document goes to the registered
# methods untouched. Output, inputs and manifest live in this extension's own directory.
require_relative '../ext_fable52_20261110/ext'

module ReaderStudyExt2
  EXT_ID = 'tier1_reader_study_ext_v1_1_text'
  OUT = File.join(ReaderStudy::ROOT, 'log', EXT_ID)
  INPUTS = File.join(OUT, 'inputs')
  DOC = 'P11'
  # Same shape as the registered P: `strip`, ref preprint.md, sha256 declared in the source
  # block. preprint.md alone; the supplements are separate files and are not supplied.
  DOCUMENT = { source: 'docs/zenodo/genomicschain_tiers_preprint_v1.1/preprint.md', transform: 'strip',
               ref: 'preprint.md', declare_sha256: true }.freeze

  def self.input_path = File.join(INPUTS, "#{DOC}.txt")
  def self.prompt_path = File.join(INPUTS, "prompt_#{DOC}.txt")
  def self.manifest_path = File.join(OUT, 'manifest.json')
  def self.read_dir(config_id, rep) = File.join(OUT, 'reads', DOC, config_id, "rep#{rep}")

  # No read of P11 before the freeze: everything that sends goes through here first.
  def self.manifest
    abort "missing #{manifest_path} (run freeze_input_ext2.rb); no read of #{DOC} before the freeze" unless File.exist?(manifest_path)
    JSON.parse(File.read(manifest_path))
  end

  def self.expected_prompt_sha
    sha = manifest.dig('documents', DOC, 'prompt_sha256')
    abort "#{manifest_path} names no prompt_sha256 for #{DOC}; not sent" if sha.to_s.empty?
    sha
  end

  # Checked before anything is created: a prompt that would differ from the frozen one (the
  # frozen copy or the code changed after the freeze) is refused without a record, so such a
  # change cannot use up reads. ../run_read.rb would record each as `failed`, never to re-run.
  def self.prompt_check!(expected)
    now = ReaderStudy.sha(ReaderStudy.prompt_for(DOC))
    abort "prompt #{now} differs from the frozen #{expected}; not sent, nothing recorded" unless now == expected
  end

  # Reads only the frozen copy, never the live source file.
  def self.content
    abort "missing frozen input #{input_path} (run freeze_input_ext2.rb)" unless File.exist?(input_path)
    File.binread(input_path).force_encoding('UTF-8')
  end

  # ReaderStudy.assess_args with DOCUMENTS.fetch(doc) replaced by DOCUMENT. Every other value,
  # assessed_at and assessor_id included, is the registered one (pre-commit only; not in the prompt).
  def self.assess_args
    text = content
    sha = ReaderStudy.sha(text)
    source = { 'kind' => 'paper_text', 'ref' => DOCUMENT[:ref], 'content' => text }
    source['sha256'] = sha if DOCUMENT[:declare_sha256]
    {
      'canonical_id' => { 'value' => sha, 'kind' => 'text_sha256' },
      'sources' => [source],
      'funnel_stage' => 'stage1-prose-only',
      'assessor_id' => 'tier1_reader_study/0.1',
      'operator_id' => 'masaomi (author self-application)',
      'assessed_at' => '2026-10-18'
    }
  end

  # One stream: repetition, then set-up in the order the registered study lists its 17,
  # followed by E-1's four.
  def self.plan
    (1..3).flat_map { |rep| ReaderStudy.configs.map { |c| { doc: DOC, config: c[:id], rep: rep } } }
  end
end

module ReaderStudy
  class << self
    alias_method :registered_content, :content
    alias_method :registered_assess_args, :assess_args
    def content(doc) = doc == ReaderStudyExt2::DOC ? ReaderStudyExt2.content : registered_content(doc)
    def assess_args(doc) = doc == ReaderStudyExt2::DOC ? ReaderStudyExt2.assess_args : registered_assess_args(doc)
  end
end

# frozen_string_literal: true

# Extension E-1 (2026-11-10) of the Tier-1 reader study: four added reader set-ups,
# claude-fable-5-2 at low / medium / high / xhigh, on the same frozen inputs and the same
# harness as the study registered on 2026-10-18 (../PREREGISTRATION.md, ledger block #72).
# Nothing of the registered study is changed: this file only appends the four configurations
# to ReaderStudy.configs and names a separate output directory, so the registered reads,
# manifest and analysis stay byte-identical.
require_relative '../study'

module ReaderStudyExt
  EXT_ID = 'tier1_reader_study_ext_fable52_20261110'
  OUT = File.join(ReaderStudy::ROOT, 'log', EXT_ID)
  CONFIGS = ReaderStudy::EFFORTS.map do |e|
    { id: "fable52-#{e}", family: 'claude', stream: 'fable52', model: 'claude-fable-5-2', effort: e }
  end.freeze
end

module ReaderStudy
  class << self
    alias_method :registered_configs, :configs
    def configs = registered_configs + ReaderStudyExt::CONFIGS
  end
end

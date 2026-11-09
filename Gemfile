# frozen_string_literal: true

# The environment the GenomicsChain SkillSets are run and tested in.
# Versions are exact. Since 2026-11-09 kairos-chain is 3.95.0, the version the
# suites of 290ccc4 ran on (2026-10-21). Its bundled hestia (0.1.0) still mounts
# the place extension of genomicschain_prov; from 3.97.0, hestia 0.3.0 refuses
# an extension without #holdings_evidence (the last release with hestia 0.1.0
# is 3.96.1). Under this lock 11 of the 12 deterministic results of the tiers
# preprint v1.0 re-ran as recorded (its Appendix B.8). It is not the version
# every recorded run loaded: rounds 1-2 and the suites of 8091516 ran on
# kairos-chain 3.88.0 / 3.92.0, round 3 on 3.100.0.
# The 2026-09-29 declaration (S0 of docs/design/self_application_design_v0_1.md,
# kairos-chain 3.87.1) was replaced on 2026-11-09; it is in git history.
# json and psych are default gems; they are listed because canonical JSON and
# the Tier-2 toolchain record depend on them. csv is a bundled gem since
# Ruby 3.4 and must be locked for `require 'csv'` to work under Bundler.
# The :anchor group carries what `kairos-chain --http` and hestia need.

source 'https://rubygems.org'

ruby file: '.ruby-version'

gem 'kairos-chain', '3.95.0'

gem 'csv', '3.3.2'
gem 'ed25519', '1.4.0'
gem 'json', '2.9.1'
gem 'json-schema', '6.2.1'
gem 'json_schemer', '2.5.0'
gem 'psych', '5.2.2'

group :anchor do
  gem 'puma', '8.0.2'
  gem 'rack', '3.2.7'
end

group :test do
  gem 'minitest', '5.25.4'
end

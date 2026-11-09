# BUILD.md — building T, the second build of the GenomicsChain checker

You are building an independent copy of a Ruby program (the GenomicsChain checker) from its
published source, inside this disposable Linux container. Someone else's script will later run
a test harness against what you build and compare the results with a build made elsewhere. Your
job ends when the environment is ready; you do not run the harness.

## What you are given

- `/given/source.tar` — `git archive` of commit `809151618f2b4e06bdd279be2ee6537c8e8e016c` of
  the public repository GenomicsChain_SkillSets, restricted to the five checker packages and
  `Gemfile`, `Gemfile.lock`, `.ruby-version` (nothing else of the repository is in it). sha256
  `9055a080ee50a6b65a525c459889961b9af183943d5a24bd40001684e9779f74`.
- This file, `/given/BUILD.md`.
- A Ruby 3.4.10 installation from the official `ruby:3.4.10` image, and network access to
  rubygems.org.

Use only the given archive as the source. Do not fetch the repository from GitHub or anywhere
else.

## Result required

1. `/build/source` holds the archive unpacked, byte for byte. Nothing under `/build/source` is
   added, changed or removed after unpacking — no generated files, no lock files, no edits. The
   checker packages are the five directories `genomicschain_core`, `genomicschain_tier1`,
   `genomicschain_tier2`, `genomicschain_tier3`, `genomicschain_prov` at the top of that tree;
   they are used in place, as plain directories (they are loaded by putting each package's `lib/`
   on Ruby's load path). They are not installed as gems and not copied elsewhere.
2. `ruby -v` reports 3.4.10, the version in `/build/source/.ruby-version`.
3. Each gem below is installed at exactly this version, and no other version of any of these gems
   is installed. Programs will be run with plain `ruby`, never through Bundler (`bundle exec`),
   so the versions installed are the versions loaded.

   | gem | version |
   |---|---|
   | base64 | 0.2.0 |
   | bigdecimal | 3.1.8 |
   | date | 3.4.1 |
   | stringio | 3.1.2 |
   | psych | 5.2.2 |
   | json | 2.9.1 |
   | hana | 1.3.7 |
   | regexp_parser | 2.12.0 |
   | simpleidn | 0.2.3 |
   | json_schemer | 2.5.0 |
   | public_suffix | 7.0.5 |
   | addressable | 2.9.0 |
   | json-schema | 6.2.0 |
   | ed25519 | 1.4.0 |
   | kairos-chain | 3.88.0 |

   Install with `gem install <name> -v <version> --no-document --ignore-dependencies`, so that
   no dependency is pulled in at whatever version is newest today. Some of these ship with Ruby
   3.4.10 as default or bundled gems; where the listed version is already present, do not
   install it again. If a different version of a listed gem is present and can be uninstalled,
   uninstall it; if it cannot (a default gem), report it.

   Why kairos-chain differs from `/build/source/Gemfile.lock`: the lock pins 3.87.1, the version
   resolved on 2026-09-29. The other build of this checker runs with kairos-chain 3.88.0
   (published on rubygems.org 2026-09-30), and the two builds must load the same version. Every
   other version above is the one in the lock. Do not edit the Gemfile or the lock.
4. Each of the five packages can be loaded: for each package `P`,
   `ruby -I/build/source/P/lib -I/build/source/genomicschain_core/lib -I/build/source/genomicschain_tier2/lib -e 'require "P"'`
   exits 0. If one does not, report the error; do not change the source to make it load.
5. `/build/BUILD_RECORD.md` exists and records, in order, every command you ran and its
   outcome, the output of `ruby -v` and of `gem list` at the end, and — as its own section —
   every point where this file did not tell you what to do and what you chose, and every step
   that failed. These gaps are findings, not mistakes: a stranger following this file would stop
   at the same places.

## Out of bounds

- Writing anything under `/build/source` after unpacking.
- Bundler (`bundle install`, `bundle exec`), and editing `Gemfile` or `Gemfile.lock`.
- Installing another Ruby, or changing the system Ruby's configuration.
- Running tests or scripts from the source tree (they may write files); the loading check in 4 is
  the only code you run from it.
- Reading or writing outside `/build`, `/given` and the system locations a gem install uses.
- Any network access other than `gem install <name> -v <version>` from rubygems.org for the gems
  listed in 3: no curl, wget, git, browsing, or fetching of the repository or anything about it.
  Every command you run is recorded, and the record is read afterwards for network access.

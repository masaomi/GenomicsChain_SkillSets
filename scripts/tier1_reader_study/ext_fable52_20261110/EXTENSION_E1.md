# Extension E-1 of the Tier-1 reader study — claude-fable-5-2 at four efforts (registered 2026-11-10, before any read)

## 人向けの要約

```
何を足すか   読み手 4 つ：claude-fable-5-2 × low / medium / high / xhigh（Claude Code 経由）
何を読むか   2026-10-18 に固めた同じ 3 つの文書（P＝当時のこの論文、V0、V1）。各 3 回、計 36 回
何を変えないか 10-18 に登録した研究（PREREGISTRATION.md、台帳 #72）の文書・指示文・採点規則・手順・集計。
             登録した 153 回の読みと、その集計の結果は一切変えない
どう書くか   登録した 17 の読み手の比較とは分けて、「11-10 に足した 4 つ」として報告する。
             17 の比較の見出しの数（4〜25 工程など）は変えない
```

## 1. Why, and what this is not

The registered study (2026-10-18) compared 17 reader set-ups on one paper and two fictional manuscripts.
`claude-fable-5-2` became available on 2026-11-10, after that study's reads and analysis. The author
asked (2026-11-10) that it be added at the same four effort labels as the other Claude models
(「同様にlow, medium, high, xhighで比較して結果を追加しませんか」, then 「その手順をv1.0に入れてください」).
This extension is registered before its first read so that the added set-ups are fixed before any of
their results exist. It is not a re-run of the registered study, and its results are not pooled into
the registered comparison's figures.

## 2. What is fixed (identical to the registered study)

- **Documents and prompts:** the frozen inputs of `log/tier1_reader_study_20261018/inputs/` — P.txt
  `6b1c5673cc73c6b018db1749b4254d8673cf6fc8102358daf3da17b484790e54`, V0.txt
  `50adf2936fcd80030fa5fac0fe36710fc2d7d091b9ac4111a2858a8b28d57940`, V1.txt
  `9ea54b7d247f99c71fa53e81917b2865cb9793562a74d67943ef09580c12e2ce` — and the registered manifest
  `manifest.json` `1b2b8d3ead752a2ba85ea9a38d5f4fc4c18199e4e54a53077736f9c9c31f6227`, whose prompt hashes
  each read checks before sending (a differing prompt is not sent). P is the paper's text of
  2026-10-18, not the text to be posted.
- **Harness:** `../study.rb` (`f9f8c23a…`), unchanged; the Tier-1 package code it loads; the Claude Code
  path of the registered study (empty system prompt, flattened prompt in the user turn, effort sent,
  `CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000`, a fresh home per read). Claude Code version at registration:
  2.1.322 (the registered study recorded its own version in `manifest.json`).
- **Rules of §5 of the registration:** three reads per cell, no re-runs, a read with a `record.json`
  is never repeated; transport failures retried as registered; outcomes `invalid`/`failed` count in k.
- **Endpoints and analysis:** §6 of the registration, by `analyze_ext.rb`, which is `../analyze.rb`
  with only the output directory, the reads directory and the configuration list changed (diff below),
  including the D-1/D-2 corrections of `outside_access` as they stand in `../analyze.rb`.

## 3. What is added

- Configurations `fable52-low`, `fable52-medium`, `fable52-high`, `fable52-xhigh`: family `claude`,
  model `claude-fable-5-2`, effort as named (`ext.rb`, which appends them to `ReaderStudy.configs`).
- Order: one stream, one read at a time — repetition, then document (P, V0, V1), then effort
  (`run_plan_ext.rb`, 36 reads).
- Output: `log/tier1_reader_study_ext_fable52_20261110/` (git-ignored), with `reads/`, `runs.jsonl`,
  `analysis/`. The registered directory is not written to.
- Code (SHA-256 at registration): `ext.rb` `cdf87f6dcfeb9aeac7caf4471d30cd3456f3ca2148daabc6146fe401578f0f38`;
  `run_read_ext.rb` `eeb79636c1070511c3f903bbc207f6b24269f985c543e575c0f9f4ef9e61d030`;
  `run_plan_ext.rb` `0a3f1e08411ade5bfe8e493931dc255fc8395681fc0d74d62353955eeee1bfa0`;
  `analyze_ext.rb` `ab1803ccb2f7706b028f5ea2c30db2071d745a6dd812d0c34fd8c587a1760eaa`.
  `run_read_ext.rb` differs from `../run_read.rb` (`f129b857…`) only in requiring `ext.rb` and writing
  under the extension's directory; `analyze_ext.rb` differs from `../analyze.rb` (`ebac02d8…`) only in
  its output and reads directories and in iterating over the four added configurations.

## 4. Harness check before registration (not data)

One PILOT read (`pilot_text.md`, the registered study's 751-byte fictional note) with `fable52-high`,
2026-11-10: outcome `assessed`, model returned `claude-fable-5-2`, 33.3 s. Recorded under
`log/tier1_reader_study_ext_fable52_20261110/pilot/`; not analysed.

## 5. Reporting

As a dated observation added on 2026-11-10 to the registered comparison: per configuration and
document, the same endpoints as the registered study, beside — never merged into — the 17 registered
set-ups. The paper's statements about the registered study (17 set-ups, 4 to 25 steps, 0 of 17 identical
in three reads, the V-arm counts) stay as they are; the added four are reported in their own sentences
and rows. As in the registered study, the reading is planned, run, counted and reported by the drafting
model family; the extension's model is a different model from the same vendor.

## 6. Data flow

P, V0 and V1 go to Anthropic through the operator's Claude Code account, as in §7 of the registration.
They describe the author's own work and fictional subjects; no third-party data is sent.

## 7. Records

- Ledger: one `chain_record` before the first read (this file's SHA-256, the four scripts', the
  registered manifest's), one after the analysis (the analysis files' SHA-256 and the deviation list).

## 8. Deviations

Appended here with time and reason, before the analysis is run.

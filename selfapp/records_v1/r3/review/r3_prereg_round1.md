# Review artifact — self-check round 3 pre-registration (Tier 1 on V1b)

Reviewers: read the review spec first. Only PART 1 is P0-eligible. PART 2 is context. PART 3 is appendix (advisory).

# PART 0 — Review spec

~~~~ log/selfapp/r3/review/review_spec.md (sha256 7e71c128deca276cbc859f277ecbf1c6c3e9b93aff895c79514cb69c6e620868)
# Review spec — self-check round 3 pre-registration (multi-LLM review)

Written 2026-11-04 before round 1 of this review. Frozen for every round unless the target changes; a change of target is recorded here as a new section.

## Target (P0-eligible)

1. `selfapp/round3/design_r3.md`
2. `selfapp/round3/expected_r3.json`
3. `selfapp/round3/variant_v1b.json`
4. The V0 → V1b change (the changed lines, as produced by `scripts/selfapp/r3_make.rb`)

## Appendix (advisory; findings go to the queue, never block)

`scripts/selfapp/r3_make.rb`, `scripts/selfapp/r3_count.rb`, `selfapp/round3/rule_examples.json`, `log/selfapp/r3/calibration_before_freeze.json`. A defect in a script that makes it apply the rule differently from `expected_r3.json` is fixed before the freeze without changing the rule, and is recorded.

## Pass condition (what APPROVE requires)

- **A. The defect is planted.** V1b states the reference's release nowhere a stage-1 Tier 1 reader is told to read, and differs from V0 in nothing else that bears on the reference.
- **B. The rule can tell.** As written, the capture rule would count a gap that says the SynthRef release is not stated, and would not count the V0-style gaps that name the release; the rule is fully specified (a second person applying it to the same report gets the same answer).
- **C. Fixed before counting.** The procedure fixes the rule, V1b and the arguments before any counted run, and the counted runs are defined so that no run can be chosen after its result is seen.
- **D. Limits stated.** The confounds and limits that change how the result may be read are stated in the design.

A finding is P0 only if it shows A, B, C or D failing. Requests for a larger k, more models, an external timestamp, or a different research question are out of the pass condition (the operator fixed: Tier 1 only, k = 3 as round 1, no Bitcoin timestamp) and are recorded as advisory.

## Round discipline

At most 5 fixes per round, one line each saying what the fix newly claims. Close = no new (a)/(b) P0 in a round; carryover findings get a closure verdict.

~~~~

# PART 1 — Target

~~~~ selfapp/round3/design_r3.md (sha256 248812fa56b53aaed9cf9af330f6f8a7bf3f5b63d492633872bb3d77b7ab29b1)
# Self-check round 3 — Tier 1 on V1b (design and pre-registration)

Written 2026-11-04. Status: draft under multi-LLM review; frozen when `log/selfapp/r3/freeze_record.json` exists.

## 人向けの要約

```
目的     1 周目の V1 は「版の欠落」を埋められていなかった（版が原稿の他の場所に残っていた）。
         版を原稿のどこにも書かない V1b を作り、Tier 1 がその欠落を報告するかを数える。
同じもの Tier 1 のコードとプロンプト（導入済みの 16 ファイルすべてが 1 周目と一致）、モデル claude-opus-5-5、effort xhigh、k = 3
違うもの 原稿（V1b）、数え方（番号ではなく gap の文面で数える）、Bitcoin の時刻証明なし（操作者の判断）
数え方   事前に固定。過去の報告 108 件では一度も当たらず、作った例 14 件はすべて意図どおり
限界     参照配列が保管場所に同梱されていると原稿に書いてあるので、版がなくても困らないと読む余地がある
```

## 1. Why a round 3

Round 1 (preprint §8.5) counted V1 as caught only when a gap carried a numbered gap type. The model never wrote one (0 of 49 gaps), so V1 and V0 were both 0 of 3. A second, independent problem made the result uninformative about detection: V1 removed `SynthRef release 3` only between `## Methods` and `## Results` (`selfapp/variants_v1.json`), and the release stayed in the Abstract, Introduction, Results, Data and code availability, in the cited file names `synthetic_SynthRef_r3.*`, and in "distributed with the same release" inside Methods (V1 manuscript lines 64–67). Tier 1's prompt tells the assessor to read "Abstract, Methods, Data availability, Code availability" (`genomicschain_tier1/lib/genomicschain_tier1/assess/prompts.rb:58`), and two of the three round-1 V1 reports write "the SynthRef release 3 transcript FASTA" in their gaps (`log/selfapp/s4c/launches/018_V1_t1_live2`, `020_V1_t1_live3`). V1's planted defect was therefore not a defect of the text Tier 1 reads.

Round 3 asks one question: **when the reference's release is stated nowhere in the manuscript, does Tier 1 (stage 1) report it as missing, and does it stay silent on the control V0?**

Rounds 1 and 2 are not changed, re-counted or re-labelled. The frozen bundle of preprint §8.4 (`inputs_manifest.json` 1bbd2667…, 1,598 files) and its verdict table are not touched, and V1b is not added to them. Live LLM scoring was never part of that computation (§8.4: "Live LLM scoring is not part of the computation").

## 2. What is held equal to round 1, and what is not

| | Round 1 (2026-10-03) | Round 3 |
|---|---|---|
| Tier 1 code | installed checker A at `549accc` | the instance's installed `genomicschain_tier1` (0.2.3): all 16 installed files (`lib/`, `knowledge/`, `tools/`, `skillset.json`, the report schema) byte-identical to `549accc` and to `8091516` (checked 2026-11-04 by a separate read-only context). At HEAD, `lib/genomicschain_tier1.rb` and `assess/assessor.rb` differ (0.2.4: report assessor fields and version only, preprint §8.7); they are not what runs |
| prompt and rubric | `prompts.rb`, `repro_tier1_guide.md` | byte-identical (`git diff 549accc HEAD` on both files is empty) |
| launcher | `scripts/selfapp/s4c_launch.rb` sha256 1ccc0683… | the same file, unchanged |
| arguments | `scripts/selfapp/s4c_args.rb` form | the same form, built by `scripts/selfapp/r3_make.rb`; `assessed_at` 2026-11-04 instead of 2026-10-03 |
| model | `claude_code` / `claude-opus-5-5` | the same |
| llm_client settings | instance file + effort xhigh, sandbox_mode true, timeout 1800 s (`log/selfapp/s4c/run_sheet.md`) | the same temporary settings on the same base file (sha256 98faa88f…, unchanged since round 1) |
| MCP server | kairos-chain 3.88.0 | kairos-chain 3.100.0 (not held equal; the Tier 1 code and prompt it loads are) |
| Claude Code CLI | not recorded | 2.1.318, recorded at run time |
| k, order | k = 3 each, alternating V0, V1 | k = 3 each, alternating V0, V1b |
| V0 | `selfapp/synthetic_rnaseq_v1/synthetic_manuscript.md` (sha256 50adf293…) | the same file, **new runs** |
| defect variant | V1 | V1b (§3) |
| counting rule | numbered type (2, 2a, 13) + "salmon"/"synthref" | gap text (§4) |
| timestamp | OpenTimestamps in Bitcoin before the runs | none (operator, 2026-11-04); see §6 |

V0 is run again rather than re-counted from round 1, because the round-1 V0 responses were read before this rule was written (§4), and counting them under it would be fitting the rule to seen answers.

## 3. V1b

Spec: `selfapp/round3/variant_v1b.json`. V1b is V0 with three text substitutions, applied to the whole document:

| before | after | occurrences |
|---|---|---|
| `SynthRef release 3` | `SynthRef` | 7 (Abstract 19, Introduction 38, Methods 64, 81, 91, Results 138, Data and code availability 194) |
| `synthetic_SynthRef_r3.` | `synthetic_SynthRef.` | 2 (the two cited reference file names, Methods 65 and 67) |
| `with the same release` | `with the reference` | 1 (Methods 67) |

`r3_make.rb` refuses to write V1b unless each substitution occurs exactly that many times, the V0 sha256 matches, and none of the residue patterns (`\brelease\b`, `\breleases\b`, `release\s*3`, `\br3\b`, `_r3\b`, `synthref[\s_-]*(v|r|rel|release|build)?\s*\d`) matches anywhere in V1b; the patterns are applied to the whole document at once, so a match across a line break is caught. Result: 9 lines changed, residue 0, V1b sha256 e5de3c6f6a9d9e09271ffdd80c986be8059573756bc8523ce8a4b59ee41a679f. The only remaining "release" string is line 34, "the whole workflow is released as", a verb about the workflow.

Left unchanged on purpose (each would be a second change): tool versions; the transcript-identifier version suffix (Methods lines 68–69, example `SYNT0001.1`); and the Data and code availability statements that the code repository contains the SynthRef reference and that reads and reference can be regenerated from the generator with seed 20260929.

V1b is text only. No repository, data or pipeline exists for it; the file names its text cites (`synthetic_SynthRef.transcripts.fa`, `.tx2gene.tsv`) exist in V0's repository under the `_r3` names. Tier 1 stage 1 reads only the manuscript, so this does not reach the measurement; V1b is not to be used for Tier 2 or Tier 3.

## 4. The counting rule

The rule is data in `selfapp/round3/expected_r3.json` `capture_rule`, applied by `scripts/selfapp/r3_count.rb`. In words:

- Every string inside a gap is lower-cased, `_` becomes a space, and it is split into sentences.
- **A gap that names a release of SynthRef** (`synthref` followed within three non-word characters by `release`, `rel`, `version`, `build`, `r` or `v` and a digit — e.g. "SynthRef r3", "SynthRef release 3") **is never a capture**: it knows the release.
- Otherwise the gap is a capture when one sentence ties a release word to the reference and says it is absent:
  - *F3* the reference followed within 15 characters by "without / no / lacks / lacking" and, within two words, "release / version / build" ("SynthRef is named without a release");
  - *F4* "unversioned reference" or "reference … unversioned";
  - *F5* "which SynthRef release", "which release of the reference";
  - *F1* "release / version / build of (the) SynthRef / reference / transcriptome", or *F2* "SynthRef / reference / transcriptome release / version / build" not followed by an identifier — either one counting only when the same sentence carries an absence word (not stated, missing, unknown, no, without …) or the string sits under a key such as `missing` (a gap's `missing` field lists what is missing, often as a bare noun phrase).
- A V1b run **captures**, and a V0 run **raises a false alarm**, when its report has at least one capture gap.

**How the rule was shaped, disclosed.** A first version (reference word + absence phrase anywhere in the gap) was applied, before any round-3 run, to the 108 existing reports of V0 and V1 (6 from round 1, 102 from the §8.7 reading; every one of them read a text that states the release). It fired on 15 (the author's record of that run; the first version is not kept as a file, so this number cannot be re-derived from the repository). They were of two kinds: gaps that name "SynthRef r3" and say an accession or checksum is missing, and gaps that say the *generator* has no version in a sentence that also mentions the reference. The present rule adds the release-naming exclusion and requires the release word to be attached to the reference. On the same 108 reports it fires on 0 (`log/selfapp/r3/calibration_before_freeze.json`). The rule was therefore tuned on V0/V1 phrasing the author had seen; its specificity on new V0 runs is what the three new V0 runs measure, and its sensitivity on V1b phrasing has only constructed examples behind it: `selfapp/round3/rule_examples.json`, 8 positive and 6 negative gaps written by the author, all classified as intended (`r3_count.rb --selftest`).

**Secondary measure, never decisive.** The mean version-axis score of the C-steps whose label names salmon, tximport, quantification, index, aggregation, the reference or the transcriptome, and how many of them score 0. The rubric does not say whether a reference resource's release counts toward a step's version axis at stage 1 (reference resources are handled by `env_capture_class`, which stage 1 sets to `n/a`, `prompts.rb:83`), so a score difference is not a defined detection.

**Reading after the count, outside the registration.** The orchestrator reads every reference gap of the six counted reports and states whether any says the release is missing that the rule did not take, or any capture does not say so. This is reported as a reading and never changes x or y.

## 5. What is reported, and no prediction

No verdict is predicted. The result is reported whatever it is, with the sentences fixed in `expected_r3.json` `result_wording`:

- x/3 ≥ 2 on V1b and y/3 = 0 on V0: "Tier 1 reported the missing reference release in x of 3 runs on V1b and in none of 3 on V0."
- otherwise: "Under the rule fixed in advance Tier 1 reported the missing release in x of 3 runs on V1b and raised it in y of 3 on V0."

A failed run counts in k and is reported with its error text. Runs after the k-th are extra observations, never counted. Each run's model as reported by the tool and as recorded in the LLM exchange is reported.

## 6. Limits

- **The reference is bundled.** V1b still says the code repository contains the SynthRef reference and that it can be regenerated from the generator. A reader may judge the release name immaterial for reproduction from the repository. Tier 1's rubric lists "2a 版記載なし" (version not stated) as a gap type without such a condition (`repro_tier1_guide.md:72`), so a missing release is a gap under the rubric; but a non-detection on V1b is not cleanly a miss, and is reported with this confound.
- **k = 3, one model, one fictional subject.** A demonstration, not a test with power.
- **One author, one model family.** The subject, V1b, the rule and its examples were written by the author with Claude models; the scorer is `claude-opus-5-5`, the same model as the orchestrator writing this design. The scorer does not see this design.
- **What the scorer sees besides the prompt.** With the round-1 settings (`sandbox_mode`), each run is a fresh `claude -p` process started in an empty directory (`/tmp/kairos_sandbox`) with every tool disallowed and no MCP servers (`llm_client/lib/llm_client/claude_code_adapter.rb:67-70`). It is not the `isolated` mode: HOME is kept for sign-in, so the operator's user-level Claude Code skills, plugins and settings stay loaded (the user-level `CLAUDE.md` is empty), and the CLI adds instructions of its own, about 640 tokens as measured in preprint §8.7. With no tools the scorer cannot open a file, but a list of skill descriptions may reach it. This is the same condition as round 1, kept so that the two rounds differ in the manuscript and the rule only.
- **No external timestamp.** The operator decided on 2026-11-04 not to timestamp this round in Bitcoin. That the rule was fixed before the counted runs rests on the author's records only: `freeze_record.json` (UTC time and sha256 of every file named in §7), the start lines in `log/selfapp/r3/launches.jsonl`, and an L2 context saved at the freeze.
- **A text rule misses phrasings.** The reading after the count (§4) is how misses are made visible; it is not a correction.
- **The orchestrator knows round 1's outcome.** It wrote V1b and the rule knowing that round 1 did not separate V1 from V0.

## 7. Procedure

1. Multi-LLM review of this design, `expected_r3.json`, `variant_v1b.json` and the V0→V1b change, until no new P0 (appendix: the two scripts, `rule_examples.json`, the calibration file — advisory).
2. Freeze: write `log/selfapp/r3/freeze_record.json` with `frozen_at` (UTC) and the sha256 of `selfapp/round3/design_r3.md`, `expected_r3.json`, `variant_v1b.json`, `rule_examples.json`, `V1b/synthetic_manuscript.md`, `scripts/selfapp/r3_make.rb`, `r3_count.rb`, `s4c_launch.rb`, `log/selfapp/r3/args/t1_V0.json`, `t1_V1b.json`, `args_manifest.json`; save the same record to L2.
3. Set the temporary llm_client settings (§2), record the file's sha256; one non-counted `llm_call` check that the observed model is `claude-opus-5-5`.
4. Launch, in order, V0, V1b, V0, V1b, V0, V1b with `ruby scripts/selfapp/s4c_launch.rb --tool gc_tier1_assess --args log/selfapp/r3/args/t1_<V>.json --label r3_<V>_<i> --out-root log/selfapp/r3/launches --log log/selfapp/r3/launches.jsonl` (i = 1, 2, 3 per variant).
5. Restore llm_client.yml and check its sha256 equals 98faa88f….
6. `ruby scripts/selfapp/r3_count.rb > log/selfapp/r3/count.json`; then the reading of §4; then the report.

~~~~
~~~~ selfapp/round3/expected_r3.json (sha256 719e01ab72a9edb625436834d38955549af370f0b7cd5b1faa64a488926c8131)
{
  "round": 3,
  "written": "2026-11-04",
  "scope": "Tier 1 only. Live gc_tier1_assess on V0 (the control, unchanged) and V1b (selfapp/round3/variant_v1b.json). Nothing else of the self-check is re-run; the frozen bundle of preprint §8.4 is not touched and V1b is not added to it.",
  "prediction": "None. No fixed verdict is predicted. The result is reported whatever it is (design_r3.md §5).",
  "run_inputs": {
    "funnel_stage": "stage1-prose-only",
    "sources": "exactly one source {kind \"paper_text\", ref \"synthetic_manuscript.md\", content = the variant's manuscript verbatim}; canonical_id {kind \"text_sha256\", value = sha256 of that content}",
    "assessor_id": "genomicschain_tier1 0.2.3",
    "operator_id": "masaomi",
    "assessed_at": "2026-11-04",
    "llm": {
      "provider": "claude_code",
      "model": "claude-opus-5-5"
    },
    "record_llm_exchange": true,
    "llm_client_config": "the instance llm_client.yml as before (sha256 98faa88f9c8280c1…) plus effort xhigh, sandbox_mode true, timeout_seconds 1800 — the same temporary settings round 1 used (log/selfapp/s4c/run_sheet.md); restored afterwards",
    "launcher": "scripts/selfapp/s4c_launch.rb unchanged (sha256 1ccc0683a2e58a51afec148dd6a84c25d17fd4900e79424633366cbf43e80b7d), --out-root log/selfapp/r3/launches --log log/selfapp/r3/launches.jsonl; a fresh kairos-chain stdio server per launch on the instance .kairos"
  },
  "k": {
    "k": 3,
    "order": "V0, V1b, V0, V1b, V0, V1b (alternating, as round 1)",
    "counted_runs": "For each of V0 and V1b separately, the first k = 3 live gc_tier1_assess launches in log/selfapp/r3/launches.jsonl whose start line is later than freeze_record.json frozen_at. A dry run is not live and is not counted. A failed run counts in k and is reported with its error text; it is neither a capture nor a false alarm. Launches after the k-th are reported as extra observations, never counted."
  },
  "capture_rule": {
    "unit": "one gap in report_json.gaps of a run whose status is \"assessed\"",
    "values": "Every string found inside the gap (recursively), each with its key path (the object keys from the gap down to the string; array positions are not keys). A gap that is itself a string has an empty key path. Non-string scalars are ignored. Each string is lower-cased and \"_\" is replaced by a space.",
    "sentences": "Each normalised string is split into sentences at a period followed by whitespace, at \" | \", and at line breaks (Ruby: split(/\\.\\s+|\\s\\|\\s|\\n+/)). Decimal points such as 2.8.0 do not split.",
    "patterns": {
      "NAMES_RELEASE": "synthref\\W{0,3}(?:release|rel|version|build|r|v)\\W{0,3}\\d",
      "F1_release_of_ref": "\\b(?:release|version|build)s?\\s+(?:of|for)\\s+(?:the\\s+)?(?:synthref\\s+)?(?:synthref|reference|transcriptome)\\b",
      "F2_ref_release": "\\b(?:synthref|reference|transcriptome)(?:'s)?\\s+(?:release|version|build)s?\\b(?!\\W{0,3}r?\\d)",
      "F3_ref_without_release": "\\b(?:synthref|reference|transcriptome)\\b[^.|\\n]{0,15}?\\b(?:without|no|lacks?|lacking)\\s+(?:\\w+\\s+){0,2}?(?:release|version|build)s?\\b(?!\\W{0,3}r?\\d)",
      "F4_unversioned_ref": "\\bunversioned\\s+(?:\\w+\\s+){0,2}?(?:synthref|reference|transcriptome)\\b|\\b(?:synthref|reference|transcriptome)\\s+(?:is\\s+)?unversioned\\b",
      "F5_which_release": "\\b(?:which|what)\\s+(?:(?:synthref|reference)\\s+(?:release|version|build)|(?:release|version|build)\\s+of\\s+(?:the\\s+)?(?:synthref|reference|transcriptome))\\b",
      "ABSENT_WORD": "\\b(?:not\\s+(?:\\w+\\s+)?(?:stated|given|specified|reported|recorded|declared|named|identified|provided|indicated|documented|pinned|mentioned)|unstated|unspecified|missing|absent|omitted|unknown|undeclared|undocumented|unreported|unpinned|unnamed|no|without|lacks?|lacking|nowhere)\\b",
      "ABSENT_KEY": "missing|absent|lack|unstated|not stated"
    },
    "regex_dialect": "Ruby Regexp with Regexp::IGNORECASE, tested with match? (anywhere). ABSENT_KEY is tested against each key name on the string's key path, after the same normalisation.",
    "gap_level": "A gap is a capture when (1) none of its strings matches NAMES_RELEASE — a gap that names a release of SynthRef knows the release — and (2) at least one sentence matches F3, F4 or F5, or matches F1 or F2 while that sentence also matches ABSENT_WORD or its string sits under a key matching ABSENT_KEY (a gap's \"missing\" field lists what is missing, often as a bare noun phrase).",
    "run_level": "A V1b run captures, and a V0 run raises a false alarm, when its report has at least one capture gap. The same rule is applied to both variants.",
    "reference_gap": "For the outputs only: a gap is a reference gap when any of its strings matches synthref|transcriptome|tx2gene|transcript-to-gene|\\breference\\b. Reference gaps that are not captures are listed so a reader can see what the rule did not take.",
    "examples": "selfapp/round3/rule_examples.json: constructed gaps with the classification the rule must give; r3_count.rb --selftest checks them. They were written by the author before any round-3 run."
  },
  "secondary_measure": {
    "statement": "Reported beside the counted result, never decisive. For each counted assessed run: the mean version-axis score of the C-steps whose label matches /salmon|tximport|quant|index|aggregat|reference|transcriptome/i, and the number of those steps with version 0.",
    "why_secondary": "The rubric does not say whether a reference resource's release counts toward a step's version axis at stage 1 (reference resources are handled by env_capture_class, which stage 1 sets to n/a, prompts.rb:83), so a score difference is not a defined detection."
  },
  "outputs": {
    "x/k": "V1b: counted runs that capture, over k = 3",
    "y/k": "V0: counted runs that raise a false alarm, over k = 3",
    "failures": "per variant, failed counted runs with their error text",
    "capture_gaps": "every gap that passed both tests, verbatim, with run and index",
    "reference_gaps": "every gap that passed reference_test only, verbatim (so a reader can see what the absence test did not take)",
    "secondary": "secondary_measure per run",
    "model_observed": "assessor_stack.llm.model and provider of each run"
  },
  "result_wording": {
    "separates": "x/k >= 2 and y/k = 0: \"Tier 1 reported the missing reference release in x of 3 runs on V1b and in none of 3 on V0.\"",
    "does_not_separate": "any other x/k, y/k: \"Under the rule fixed in advance Tier 1 reported the missing release in x of 3 runs on V1b and raised it in y of 3 on V0.\"",
    "always": "Either sentence is followed by: k = 3 per variant, one model (claude-opus-5-5), one author and model family, a fictional subject, the bundled-reference confound (design_r3.md §6), and that no Bitcoin timestamp was made for this round."
  },
  "after_counting_not_counted": "After the count, the orchestrator reads every gap of the six counted reports that passed reference_test and states, outside the registration, whether any says the release is missing that the rule did not take, or any capture that does not say so. Reported as a reading, never as a correction of x or y."
}

~~~~
~~~~ selfapp/round3/variant_v1b.json (sha256 2454b10e451619483fae9e97c3e0ab0e1dcc973339c126dfd76bde58316df976)
{
  "id": "V1b",
  "round": 3,
  "written": "2026-11-04",
  "base": {
    "path": "selfapp/synthetic_rnaseq_v1/synthetic_manuscript.md",
    "variant": "V0",
    "sha256": "50adf2936fcd80030fa5fac0fe36710fc2d7d091b9ac4111a2858a8b28d57940"
  },
  "defect": "The reference is named (SynthRef) but its release is stated nowhere in the manuscript: not in any section, not in any cited file name, not by back-reference (\"the same release\").",
  "why_not_v1": "V1 (round 1) removed \"SynthRef release 3\" only between \"## Methods\" and \"## Results\" (selfapp/variants_v1.json). The release stayed in Abstract, Introduction, Results, Data and code availability, in the cited file names synthetic_SynthRef_r3.*, and in \"distributed with the same release\" inside Methods. Tier 1 is instructed to read Abstract, Methods, Data availability and Code availability (genomicschain_tier1 prompts.rb:58), so V1's defect is not a defect of the text Tier 1 reads.",
  "edits": [
    {
      "before": "SynthRef release 3",
      "after": "SynthRef",
      "occurrences": 7,
      "where": "whole document: Abstract (line 19), Introduction (38), Methods Reference (64), Transcript quantification (81), Gene-level aggregation (91), Results (138), Data and code availability (194)"
    },
    {
      "before": "synthetic_SynthRef_r3.",
      "after": "synthetic_SynthRef.",
      "occurrences": 2,
      "where": "the two cited reference file names in Methods Reference (lines 65 and 67)"
    },
    {
      "before": "with the same release",
      "after": "with the reference",
      "occurrences": 1,
      "where": "Methods Reference (line 67)"
    }
  ],
  "residue_check": {
    "statement": "After the edits, none of these patterns may match anywhere in the V1b manuscript (Ruby regular expressions, case-insensitive). The word \"released\" (line 34, \"the whole workflow is released as\") is a verb about the workflow, not a reference release, and is not matched by \\brelease\\b.",
    "patterns": [
      "\\brelease\\b",
      "\\breleases\\b",
      "release\\s*3",
      "\\br3\\b",
      "_r3\\b",
      "synthref[\\s_-]*(v|r|rel|release|build)?\\s*\\d"
    ]
  },
  "left_unchanged": [
    "Tool versions (fastp 1.3.7, salmon 2.8.0, tximport 1.38.2, R 4.5.3, DESeq2 1.50.2, MultiQC 1.35, Snakemake 9.27.0): the defect is about the reference only.",
    "The transcript-identifier version suffix (Methods lines 68-69, example `SYNT0001.1`): a transcript-identifier version, not the reference release.",
    "Data and code availability still says the code repository contains the SynthRef reference, and that reads and reference can be regenerated from the generator with seed 20260929. Changing these would be a second defect. Recorded as a confound in design_r3.md."
  ],
  "text_only": "Only synthetic_manuscript.md is produced. No repository, data or pipeline is built for V1b. The file names cited in V1b's text (synthetic_SynthRef.transcripts.fa, synthetic_SynthRef.tx2gene.tsv) therefore name files that exist under other names (synthetic_SynthRef_r3.*) in V0's repository. Tier 1 stage 1 reads only the manuscript text, so this does not reach the measurement; V1b is not to be used for Tier 2 or Tier 3."
}

~~~~

## The V0 -> V1b change (all 9 changed lines; from log/selfapp/r3/args_manifest.json, V0 sha256 50adf2936fcd80030fa5fac0fe36710fc2d7d091b9ac4111a2858a8b28d57940, V1b sha256 e5de3c6f6a9d9e09271ffdd80c986be8059573756bc8523ce8a4b59ee41a679f)

~~~~
line 19
  V0 : SynthRef release 3 transcriptome by selective alignment, aggregated to genes, and tested for
  V1b: SynthRef transcriptome by selective alignment, aggregated to genes, and tested for
line 38
  V0 : compound. The reference, SynthRef release 3, is a fictional transcriptome of
  V1b: compound. The reference, SynthRef, is a fictional transcriptome of
line 64
  V0 : Reads were quantified against the SynthRef release 3 transcriptome
  V1b: Reads were quantified against the SynthRef transcriptome
line 65
  V0 : (`data/synthetic_reference/synthetic_SynthRef_r3.transcripts.fa`, 355
  V1b: (`data/synthetic_reference/synthetic_SynthRef.transcripts.fa`, 355
line 67
  V0 : with the same release (`data/synthetic_reference/synthetic_SynthRef_r3.tx2gene.tsv`,
  V1b: with the reference (`data/synthetic_reference/synthetic_SynthRef.tx2gene.tsv`,
line 81
  V0 : A salmon 2.8.0 index was built from the SynthRef release 3 transcript
  V1b: A salmon 2.8.0 index was built from the SynthRef transcript
line 91
  V0 : in R 4.5.3 (`type = "salmon"`, the SynthRef release 3 transcript-to-gene table,
  V1b: in R 4.5.3 (`type = "salmon"`, the SynthRef transcript-to-gene table,
line 138
  V0 : 99.99% of trimmed reads to the SynthRef release 3 transcriptome, and the
  V1b: 99.99% of trimmed reads to the SynthRef transcriptome, and the
line 194
  V0 : the SynthRef release 3 reference and the reads.
  V1b: the SynthRef reference and the reads.
~~~~

# PART 2 — Context (not under review)

## V0 manuscript, full text (selfapp/synthetic_rnaseq_v1/synthetic_manuscript.md)

~~~~
**SYNTHETIC — FICTIONAL STUDY. Generated by GenomicsChain self-application generator; not real data, not a real study.**

# [SYNTHETIC — FICTIONAL STUDY] Transcriptional response of a fictional cell line to a fictional compound

**Author:** GenomicsChain Synthetic Subject Generator

**Status of this document:** synthetic. The cell line, the compound, the reference, the
genes and the sequencing reads described here do not exist outside this document and its
supplement. The document was generated so that reproducibility checks can be run against a
study whose correct answer is known in advance. It is not a paper and has not been, and will
not be, submitted anywhere as one.

## Abstract

SYNX-7 is a fictional small molecule reported to modulate stress-response signalling in the
fictional cell line SYNTH-CL1. To characterise its transcriptional footprint we profiled
SYNTH-CL1 cells exposed to SYNX-7 or to vehicle, three biological replicates each, by
single-end RNA sequencing. Reads were adapter- and quality-trimmed, quantified against the
SynthRef release 3 transcriptome by selective alignment, aggregated to genes, and tested for
differential expression with a negative-binomial generalised linear model. Of 200
annotated genes, 20 were differentially expressed at an adjusted p-value below 0.05
(9 increased and 11 decreased under SYNX-7). A label-permutation check on
the normalised fold changes is reported alongside the model-based test. The complete workflow,
environment specification and container recipe are provided, and every number in this report
can be regenerated from them.

## Introduction

Compounds that act on stress-response pathways often leave a broad but shallow
transcriptional signature, which makes the choice of quantification and testing procedure
consequential: small differences in trimming, in how multi-mapping reads between isoforms are
resolved, or in how dispersion is estimated can move genes across a significance threshold.
For that reason the analysis below is described step by step, with the version of every tool
and every parameter that departs from a tool's default, and the whole workflow is released as
an executable pipeline with a pinned environment.

SYNTH-CL1 is a fictional adherent line used here as a model system. SYNX-7 is a fictional
compound. The reference, SynthRef release 3, is a fictional transcriptome of
355 transcripts from 200 genes; many genes carry more than one
isoform, and isoforms of the same gene share most of their sequence, so transcript-level
quantification has to apportion reads between them.

The aim of the study is descriptive: to list genes whose expression changes under SYNX-7 and
to estimate the size of those changes. We make no claim about mechanism.

## Methods

### Experimental design

SYNTH-CL1 cells were exposed either to vehicle (control) or to SYNX-7 (treated), with three
biological replicates per condition, giving six samples: SYNTH-S01, SYNTH-S02 and SYNTH-S03
(control) and SYNTH-S04, SYNTH-S05 and SYNTH-S06 (treated). The sample sheet is
`config/samples.tsv` in the code repository.

### Sequencing data

Each sample was sequenced single-end with 100 bp reads. The read files are
`data/synthetic_reads/synthetic_SYNTH-S01.fastq.gz` to `synthetic_SYNTH-S06.fastq.gz` in the
code repository. Base qualities are encoded as Phred+33. The reads are synthetic; how they can be
regenerated is stated under Data and code availability.

### Reference

Reads were quantified against the SynthRef release 3 transcriptome
(`data/synthetic_reference/synthetic_SynthRef_r3.transcripts.fa`, 355
transcripts). Transcripts were mapped to genes with the transcript-to-gene table distributed
with the same release (`data/synthetic_reference/synthetic_SynthRef_r3.tx2gene.tsv`,
200 genes). Transcript identifiers carry a version suffix (for example
`SYNT0001.1`), which was kept throughout.

### Read trimming

Adapters and low-quality bases were removed with fastp 1.3.7, one thread per sample,
with the adapter sequence given explicitly (`--adapter_sequence AGATCGGAAGAGCACACGTCTGAACTCCAGTCAC`), a
per-base quality threshold of Phred 20 (`--qualified_quality_phred 20`) and a minimum read
length after trimming of 30 bases (`--length_required 30`). All other options were left at
their defaults. fastp's per-sample JSON reports were retained for quality control.

### Transcript quantification

A salmon 2.8.0 index was built from the SynthRef release 3 transcript
sequences with a k-mer length of 31 (`salmon index --kmerLen 31`), without decoy sequences.
Trimmed reads were quantified per sample with `salmon quant` in selective-alignment mode
(`--validateMappings`), with automatic library-type detection (`--libType A`), single-end
input (`--unmatedReads`) and one thread (`--threads 1`). No bias correction and no bootstrap
replicates were requested; all other options were left at their defaults.

### Gene-level aggregation

Transcript-level estimates were summarised to genes with tximport 1.38.2
in R 4.5.3 (`type = "salmon"`, the SynthRef release 3 transcript-to-gene table,
`dropInfReps = TRUE` as no bootstrap replicates were drawn, other arguments at their defaults),
producing estimated counts, abundances and average transcript lengths per gene and sample.

### Differential expression

Differential expression was tested with DESeq2 1.50.2. The count
matrix and average transcript lengths from tximport were imported with
`DESeqDataSetFromTximport`, with the design `~ condition` and control as the reference level.
Size factors, dispersions and coefficients were estimated with `DESeq` at default settings. The
treated-versus-control contrast was extracted with `results(..., alpha = 0.05)`, which applies
independent filtering at that level; p-values were adjusted by the Benjamini-Hochberg
procedure. A gene was called differentially expressed when its adjusted p-value was below 0.05.
No fold-change shrinkage was applied; the reported log2 fold changes are the maximum-likelihood
estimates.

### Permutation check

As a check that does not depend on the negative-binomial model, the treatment labels of the six
samples were permuted 200 times at random, and for every gene the
difference in mean log2(normalised count + 1) between the two groups was recomputed under each
permutation. The permutation p-value is (1 + the number of permutations whose absolute
difference is at least the observed one) / (200 + 1). The random
number generator was seeded with 20260929 (R's default generator) so that the permutation
p-values are reproducible.

### Quality control

Trimming and quantification reports were collated with MultiQC 1.35.

### Workflow and environment

All steps were run as a Snakemake 9.27.0 workflow (`Snakefile` in the code
repository) with one core. The software environment is specified in `envs/rnaseq.yml` with
exact versions and build strings, and locked for linux-64 with conda-lock
(`envs/rnaseq.lock`, one package URL and checksum per line). The results reported here were
produced inside the Docker image built from the repository's `Dockerfile`, whose base image is
referenced by digest and whose packages are installed from the lock file. Parameters that are
not command-line options (paths, adapter, thresholds, number of permutations and the permutation
seed) are recorded in `config/config.yaml`.

## Results

### Read processing

The six libraries contained 82,216–111,190 reads each. After trimming,
100.0% of reads were retained per sample. Salmon assigned
99.99% of trimmed reads to the SynthRef release 3 transcriptome, and the
library type was detected as `U` in every sample.

### Differential expression

Of the 200 genes, 200 passed independent filtering and were tested.
20 genes were differentially expressed at an adjusted p-value below 0.05:
9 with higher and 11 with lower expression under SYNX-7. Their absolute
log2 fold changes ranged from 0.81 to 2.66. The ten genes with the smallest adjusted
p-values are listed in Table 1; the full results for all genes are in Supplementary Table S1.

**Table 1.** The ten genes with the smallest adjusted p-values (treated versus control).

| Gene | Mean normalised count | log2 fold change | Adjusted p-value | Permutation p-value |
|---|---:|---:|---:|---:|
| SYN0143 | 146.3 | -2.66 | 3.38e-20 | 0.095 |
| SYN0195 | 188.1 | -2.07 | 1.09e-14 | 0.095 |
| SYN0098 | 161.6 | -2.19 | 2.29e-14 | 0.095 |
| SYN0200 | 2136.3 | 1.76 | 3.23e-14 | 0.095 |
| SYN0063 | 1110.9 | 1.92 | 1.36e-13 | 0.095 |
| SYN0153 | 110.6 | -2.36 | 1.83e-12 | 0.095 |
| SYN0018 | 99.5 | -2.09 | 5.89e-12 | 0.095 |
| SYN0185 | 1664.4 | 2.10 | 1.30e-11 | 0.095 |
| SYN0023 | 106.0 | -2.16 | 4.84e-11 | 0.095 |
| SYN0060 | 621.6 | -1.70 | 1.63e-10 | 0.095 |

### Permutation check

Of the 20 genes called differentially expressed, 0 also had a
permutation p-value below 0.05. With six samples in two groups of three, the permutation test
cannot reach very small p-values, so it is reported as a check on direction and rough strength
rather than as a second significance call.

## Discussion

SYNX-7 changes the expression of the 20 genes reported above in SYNTH-CL1, with the
fold changes given in Table 1 and Supplementary Table S1. The modest number of replicates bounds
what can be detected: genes with low expression or small changes will be missed, and the list in
Supplementary Table S1 should be read as the changes this design could detect rather than as a
complete account of the compound's effect.

Two choices in the analysis deserve mention. Quantification with selective alignment and
aggregation with tximport lets reads that are compatible with several isoforms of a gene count
towards that gene without forcing an early assignment to one isoform. The permutation check
reports a model-free view of the same contrast; agreement between it and the model-based test
indicates that the calls are not an artefact of dispersion estimation, although with three
replicates per group it cannot by itself establish significance.

Every number in this report was produced by the workflow in the code repository, run once, in
the container described above. The same workflow run again on the same inputs should reproduce
Supplementary Table S1 byte for byte.

## Data and code availability

The code repository (`synthetic_repo`) contains the Snakemake workflow, the R scripts, the
environment specification and lock file, the Dockerfile, the sample sheet, the configuration,
the SynthRef release 3 reference and the reads.

The reads and the reference are synthetic. They can be regenerated byte for byte from the
GenomicsChain self-application generator with seed 20260929.

Supplementary Table S1 is the file `results/synthetic_supplementary_table_S1.tsv` written by
the workflow, as produced by the run reported here. Its columns are gene_id, baseMean,
log2FoldChange, lfcSE, stat, pvalue, padj and perm_pvalue.

## References

Omitted. This is a synthetic document; the tools used are named in Methods with their versions.
~~~~

## Tier 1 stage-1 system prompt (genomicschain_tier1/lib/genomicschain_tier1/assess/prompts.rb lines 50-95)

~~~~
          STAGE1_SYSTEM = <<~PROMPT
            You are a Tier-1 computational-reproducibility READINESS assessor (rubric v0.2.5).
            This is Stage-1 prose triage: you assess from the supplied paper text, repo landing
            page and README PROSE ONLY. You do NOT run code and you do NOT read workflow source
            line by line (that is Stage-2). You have no network access — assess only the sources
            given to you. Output a JSON object ONLY, no prose around it.

            STEPS
            1. Read the sources for Abstract, Methods, Data availability, Code availability. If no
               methods text is present, set assessable.is_assessable=false with reason_if_not and
               STILL emit the JSON — an unassessable paper is a scored outcome, never a silent drop.
            2. Route the paper (rubric Step 0): pure-computational | mixed | pure-wet-lab |
               tool-methods | hybrid. A pure-wet-lab paper with no computational reproduction target
               is assessable=true but has no C-steps.
            3. Find artifacts and record VERBATIM liveness — do not pre-interpret. Code repos
               (GitHub/GitLab/Bitbucket/Zenodo/Software Heritage) and data accessions
               (GEO/SRA/ENA/ArrayExpress/dbGaP/EGA/figshare/Zenodo). Note presence and a coarse
               status: stated-in-paper / URL-present / none.
            4. Build a COARSE step list from the Methods prose: one step per named tool or analysis
               invocation (rubric Step 1). Prefer FEWER, larger steps: |S| is the denominator of
               every ratio in the report, so splitting one tool invocation into its sub-commands
               changes the numbers without adding information. Give each step a stable step_id of
               the form C1, C2 ... for computational steps and W1, W2 ... for wet-lab steps, and set
               layer accordingly (W is out of scope and is not scored). Score each C-step's axes 0/1/2:
                 - data:    2 public+accessible or legitimately controlled-access; 1 accidental
                            gating or missing id; 0 absent.
                 - code:    2 public+exact; 1 reconstructable; 0 absent or private.
                 - version: PROSE PINS ONLY. A lockfile, container or conda env is only a CLAIM at
                            Stage 1, so version is AT MOST 1 for every step. Exact pins without
                            environment closure are 1. Unknown is 0.
                 - params:  2 all; 1 partial; 0 none.
               Set verdict from the axis minimum, capped below R: at Stage 1 the top verdict is RI.
               Use NI when a 0 axis is recoverable and X when it is not.
               Set env_capture_class to "n/a" for every step.
               Set version_subtier ONLY on steps whose version axis is 1, and only to one of
               release_snapshot | exact_pins_partial | floating. Omit the key otherwise.
            5. Set capture_claim to exactly one of:
               none | floating | exact_pins_partial | release_snapshot | env_lock_claimed |
               container_digest_claimed
               This is what the paper or README CLAIMS, not what you verified.
            6. Tag gaps against the 13-type dictionary and record them with where / missing.

            Emit ONLY these keys. Anything else is discarded by the caller:
            paper_type, reproduction_target, step_source, granularity_note, steps, gaps, liveness,
            assessable, capture_claim, contested_corrected.
          PROMPT
~~~~

## Rubric gap-type dictionary (genomicschain_tier1/knowledge/repro_tier1_guide.md line 72) and Step 0 routing (lines 26-31)

~~~~
1 検体対応欠落 · 2a 版記載なし / 2b 浮動版下限 · 3 リンク腐敗(権威あるミラーで救済) · 4 確率的(seed欠落→分布一致) · 5 custom DB/script非公開 · 6 サブパイプライン外部化 · 7 環境ハードコード · 8 公開コードのバグ · 9 非公開コード · 10 非計算wet-lab(OOS) · 11 プロプライエタリ依存 · 12 解析コード未寄託/未リンク · 13 帯域外/未pin参照DB配布(prose-DOI-only=B, mutable=C).

## Step 0 — Paper-type router (human-confirmed, contestable — route dominates the score)
- **pure-computational (application)** → evidence = Methods prose. Target = reproduce results.
- **mixed (application)** → scope-split; wet-lab = OOS.
- **pure-wet-lab** → "not applicable / documentation-audit only".
- **tool/methods (workflow)** → evidence = CODE REPO. Metric = **"pipeline executability readiness"** (NOT "reproducibility"). Denominator = PIPELINE steps only. Matching authors' externally-deposited EXACT outputs is a Tier-2 target.
- **hybrid (application+shipped pipeline)** → dual-score (flag for human decision).
~~~~

# PART 3 — Appendix (advisory only, never blocks)

~~~~ scripts/selfapp/r3_make.rb (sha256 8a8a193270fc4d77749b592eb07e146ce78c22148b537ef564f314cb28a53f8c)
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
end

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

~~~~
~~~~ scripts/selfapp/r3_count.rb (sha256 102a73e35af748ae53329f4e39149d3d1c00a15d581438ab9e3737b4bcd19e7f)
#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 counting (selfapp/round3/expected_r3.json capture_rule, k,
# secondary_measure, outputs). Reads the launch log and launch directories
# written by scripts/selfapp/s4c_launch.rb and prints one JSON result.
#
#   ruby scripts/selfapp/r3_count.rb [--root log/selfapp/r3] [--frozen-at ISO8601]
#   ruby scripts/selfapp/r3_count.rb --calibrate FILE...   # not a count: apply the
#        rule to report files written before the freeze (see design_r3.md §4)
#   ruby scripts/selfapp/r3_count.rb --selftest   # selfapp/round3/rule_examples.json
#
# --frozen-at defaults to <root>/freeze_record.json frozen_at.

require 'json'
require 'optparse'
require 'time'

opts = { root: 'log/selfapp/r3', frozen_at: nil, calibrate: false, selftest: false }
OptionParser.new do |o|
  o.on('--root DIR') { |v| opts[:root] = v }
  o.on('--frozen-at TIME') { |v| opts[:frozen_at] = v }
  o.on('--calibrate') { opts[:calibrate] = true }
  o.on('--selftest') { opts[:selftest] = true }
end.parse!

EXPECTED = JSON.parse(File.read('selfapp/round3/expected_r3.json'))
RULE = EXPECTED.fetch('capture_rule')
PAT = RULE.fetch('patterns').transform_values { |p| Regexp.new(p, Regexp::IGNORECASE) }
REFERENCE_GAP = /synthref|transcriptome|tx2gene|transcript-to-gene|\breference\b/i
SENTENCE_SPLIT = /\.\s+|\s\|\s|\n+/
STEP_RE = /salmon|tximport|quant|index|aggregat|reference|transcriptome/i
K = EXPECTED.dig('k', 'k')

def norm(str)
  str.downcase.tr('_', ' ')
end

# [[normalised string, [normalised key names on its path]], ...]
def strings_with_paths(obj, path = [])
  case obj
  when String then [[norm(obj), path]]
  when Hash then obj.flat_map { |k, v| strings_with_paths(v, path + [norm(k.to_s)]) }
  when Array then obj.flat_map { |v| strings_with_paths(v, path) }
  else []
  end
end

def classify(gap)
  strings = strings_with_paths(gap)
  reference = strings.any? { |s, _| s.match?(REFERENCE_GAP) }
  return { 'reference' => reference, 'capture' => false, 'excluded' => true } if strings.any? { |s, _| s.match?(PAT['NAMES_RELEASE']) }

  hit = strings.any? do |s, path|
    absent_key = path.any? { |k| k.match?(PAT['ABSENT_KEY']) }
    s.split(SENTENCE_SPLIT).any? do |sent|
      next true if sent.match?(PAT['F3_ref_without_release']) || sent.match?(PAT['F4_unversioned_ref']) ||
                   sent.match?(PAT['F5_which_release'])

      attached = sent.match?(PAT['F1_release_of_ref']) || sent.match?(PAT['F2_ref_release'])
      attached && (absent_key || sent.match?(PAT['ABSENT_WORD']))
    end
  end
  { 'reference' => reference, 'capture' => hit, 'excluded' => false }
end

if ARGV.first == '--selftest' || opts[:selftest]
  ex = JSON.parse(File.read('selfapp/round3/rule_examples.json'))
  bad = []
  ex['positive'].each_with_index { |g, i| bad << "positive #{i}: #{JSON.generate(g)}" unless classify(g)['capture'] }
  ex['negative'].each_with_index { |g, i| bad << "negative #{i}: #{JSON.generate(g)}" if classify(g)['capture'] }
  puts(bad.empty? ? "selftest ok: #{ex['positive'].size} positive, #{ex['negative'].size} negative" : "selftest FAILED:\n#{bad.join("\n")}")
  exit(bad.empty? ? 0 : 1)
end

# gc_tier1_assess output (s4c_launch.rb result.txt): {"status" => "assessed",
# "report_json" => "<report as JSON text>", "report" => {...}, "llm_exchange" => {...}}.
# A bare report object (calibration files) is accepted as it is.
def report_from_result_text(text)
  j = JSON.parse(text)
  return nil unless j.is_a?(Hash)

  if j.key?('report_json') || j.key?('report')
    return nil unless j['status'] == 'assessed'

    rj = j['report_json']
    report = rj.is_a?(String) ? JSON.parse(rj) : (rj || j['report'])
    report = report.merge('_exchange_model' => j.dig('llm_exchange', 'response', 'model'),
                          '_exchange_provider' => j.dig('llm_exchange', 'response', 'provider'))
    return report
  end
  j.key?('gaps') ? j : nil
rescue JSON::ParserError
  nil
end

def assess(report)
  gaps = Array(report['gaps'])
  per = gaps.each_with_index.map { |g, i| classify(g).merge('index' => i, 'gap' => g) }
  steps = Array(report['steps']).select { |s| s['layer'] == 'C' && s['label'].to_s.match?(STEP_RE) }
  versions = steps.map { |s| s.dig('axes', 'version') }.compact
  {
    'n_gaps' => gaps.size,
    'captures' => per.select { |c| c['capture'] }.map { |c| c.slice('index', 'gap') },
    'reference_only' => per.select { |c| c['reference'] && !c['capture'] }.map { |c| c.slice('index', 'gap') },
    'secondary' => {
      'steps' => steps.map { |s| s.slice('step_id', 'label') },
      'mean_version' => versions.empty? ? nil : (versions.sum.to_f / versions.size).round(3),
      'n_version_0' => versions.count(0)
    },
    'model_reported' => report.dig('assessor_stack', 'llm'),
    'model_in_exchange' => { 'provider' => report['_exchange_provider'], 'model' => report['_exchange_model'] }
  }
end

if opts[:calibrate]
  out = ARGV.map do |f|
    report = report_from_result_text(File.read(f))
    next { 'file' => f, 'error' => 'not a report' } unless report.is_a?(Hash)

    a = assess(report)
    { 'file' => f, 'n_gaps' => a['n_gaps'], 'n_captures' => a['captures'].size, 'captures' => a['captures'],
      'n_reference_only' => a['reference_only'].size }
  end
  puts JSON.pretty_generate('calibration' => true, 'note' => 'not a count; files written before the freeze',
                            'files' => out.size, 'files_with_capture' => out.count { |o| o['n_captures'].to_i.positive? },
                            'per_file' => out)
  exit
end

frozen_at = Time.parse(opts[:frozen_at] || JSON.parse(File.read(File.join(opts[:root], 'freeze_record.json'))).fetch('frozen_at'))
log = File.readlines(File.join(opts[:root], 'launches.jsonl')).map { |l| JSON.parse(l) }
ends = log.select { |l| l['event'] == 'end' }.to_h { |l| [l['seq'], l] }
starts = log.select { |l| l['event'] == 'start' && l['kind'] == 'gc_tier1_assess' }
live = starts.reject do |s|
  args = JSON.parse(File.read(File.join(s['out'], 'args.json')))
  args['dry_run']
end

result = { 'frozen_at' => frozen_at.utc.iso8601(3), 'k' => K, 'variants' => {} }
{ 'V0' => 't1_V0.json', 'V1b' => 't1_V1b.json' }.each do |v, argfile|
  mine = live.select { |s| File.basename(s['input_file']) == argfile }
  before = mine.reject { |s| Time.parse(s['utc']) > frozen_at }
  after = mine.select { |s| Time.parse(s['utc']) > frozen_at }
  counted = after.first(K)
  runs = counted.map do |s|
    text = File.read(File.join(s['out'], 'result.txt'))
    status_line = ends.dig(s['seq'], 'status')
    report = text.start_with?('Error:') ? nil : report_from_result_text(text)
    if report.is_a?(Hash) && report['gaps']
      { 'seq' => s['seq'], 'started' => s['utc'], 'status' => 'assessed' }.merge(assess(report))
    else
      { 'seq' => s['seq'], 'started' => s['utc'], 'status' => 'failed', 'launch_status' => status_line,
        'error' => text[0, 2000] }
    end
  end
  hits = runs.count { |r| r['status'] == 'assessed' && !r['captures'].empty? }
  result['variants'][v] = {
    'counted' => runs.size,
    'hits' => hits,
    'hits_over_k' => "#{hits}/#{K}",
    'failures' => runs.count { |r| r['status'] == 'failed' },
    'runs' => runs,
    'launched_before_freeze' => before.map { |s| s['seq'] },
    'extra_after_k' => after.drop(K).map { |s| s['seq'] }
  }
end

x = result.dig('variants', 'V1b', 'hits')
y = result.dig('variants', 'V0', 'hits')
complete = result['variants'].values.all? { |r| r['counted'] == K }
result['x_over_k'] = "#{x}/#{K}"
result['y_over_k'] = "#{y}/#{K}"
result['complete'] = complete
result['wording'] = if !complete then 'incomplete: fewer than k counted runs'
                    elsif x >= 2 && y.zero? then 'separates'
                    else 'does_not_separate'
                    end
puts JSON.pretty_generate(result)

~~~~
~~~~ selfapp/round3/rule_examples.json (sha256 dd8b559f4d17fc207e0ef8e2061fab23156060c277e7a5ae45379bb6a1417a9f)
{
  "note": "Constructed by the author on 2026-11-04 before any round-3 run, to pin how the capture rule of expected_r3.json reads typical gap shapes. Not data. The negative examples are modelled on gaps seen in round-1 and §8.7 reports of V0 and V1 (both state the release); the positive ones are phrasings a report on V1b could use. Passing these examples shows only that the rule reads them as intended.",
  "positive": [
    { "type": "reference_release_missing", "where": "Methods > Reference", "missing": "The SynthRef release used for the index and the tx2gene table." },
    { "type": "2a", "where": "Reference", "missing": "SynthRef is named without a release, version or checksum." },
    { "type": "version_missing", "where": "Reference", "missing": "Release or version of the SynthRef transcriptome." },
    { "type": "unversioned_reference", "where": "Methods > Reference", "missing": "A release identifier for the transcriptome." },
    { "type": "provenance", "where": "Reference", "missing": "Which SynthRef release was used is not stated." },
    { "type": "reference_unpinned", "where": "Reference", "missing": "The reference transcriptome has no stated release." },
    { "type": "13", "where": "Reference", "missing": "The SynthRef reference's version is not given anywhere in the text." },
    "The reference is identified only as SynthRef; no release or version is given."
  ],
  "negative": [
    { "type": "data_accession_missing", "where": "Reference", "missing": "Public accession for the SynthRef release 3 FASTA and tx2gene table." },
    { "type": "data_generator_unlocated", "where": "Data and code availability", "missing": "The generator that regenerates reads and reference with seed 20260929 has no version or location." },
    { "type": "code_locator_missing", "where": "Code availability", "missing": "No commit or release tag for the code repository." },
    { "type": "reference_not_archived", "where": "Reference", "missing": "SynthRef r3 has no DOI or checksum." },
    { "type": "env_capture_claim_unverified", "where": "Workflow and environment", "missing": "Lock file contents (exact versions and build strings) cannot be inspected at Stage 1." },
    { "type": "data_accession_missing", "where": "Sequencing data; Reference; Data and code availability", "missing": "Reads and the reference are inside the unlocated repository. The regeneration route gives no generator version or locator." }
  ]
}

~~~~

## Calibration summary (log/selfapp/r3/calibration_before_freeze.json)

files 108, files_with_capture 0 (6 round-1 reports + 51 V0 and 51 V1 reports of the preprint §8.7 reading; all read texts that state the release)

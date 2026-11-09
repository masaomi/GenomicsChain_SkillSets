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

At most 5 fixes per round, one line each saying what the fix newly claims. Close = no new P0 under A–D in a round; carryover findings get a closure verdict.

## Round 2 (2026-11-04)

Target unchanged (the same four items, revised). The pass condition is unchanged. New in the appendix: `scripts/selfapp/r3_launch.rb`, `scripts/selfapp/r3_freeze.rb`.

## Round 3 (2026-11-04) — target changed

After round 2 the operator decided that the counted measure is a blinded judge of another model family (Codex gpt-6-astra, three runs, majority) and that the text rule becomes a secondary measure. The target therefore changes: it adds `selfapp/round3/judge_prompt.md` and the `judge` and `registration` sections of `expected_r3.json`. Criterion B is restated for the new measure; A, C and D are unchanged.

- **B (restated). The count can tell.** The judge question and procedure would answer "yes" for a gap that says the SynthRef release is not stated and "no" for V0-style gaps that name the release or speak of another object's version; the judge cannot learn which variant a gap came from; the procedure is fully specified, and the recorded answers let a second person recount x and y. That the judge is a language model whose re-runs may differ is a stated limit (D), not a B failure.

Findings against the text rule (`capture_rule`) are now findings against a secondary measure: advisory unless they show that the secondary measure is misreported.

New in the appendix: `scripts/selfapp/r3_judge.rb`, `log/selfapp/r3/judge_validation/validation.json`.

## Round 4 (2026-11-04)

Target unchanged from round 3 (revised). The judge question was revised and re-validated before this round (validation v2, v3). New in the appendix: the judge log and `--run-all`; `selfapp/round3/judge_validation_set.json`.

## Round 5 (2026-11-04)

Target unchanged from round 3. New: ledger anchors (`scripts/selfapp/r3_anchor.rb`), blind writing and preflight in `--run-all`, validation v4.

## Round 6 (2026-11-04)

Target unchanged from round 3. New: attempt_end lines held back until all runs end, temporary Codex homes removed, closing anchors (launch_end, judge_end), ledger verification at count time, exact item-to-gap mapping.

## Round 7 (2026-11-05)

Target unchanged from round 3. Round 6 had one new P0 (C: no commitment to run the judge), so round 6 did not close; round 7 reviews the post-round-6 text (fixes_round6.md). New: the commitment to run the judge in the same sitting and the "judge was not run" sentence with its 2026-11-11 date, the judge anchor's key_sha256 check, cleanup in ensure, the precise ledger limit, two reads excluded by commitment, expected_r3.json authoritative over the design. Close is unchanged: no new P0 under A–D in this round.

## Round 8 (2026-11-05)

Target unchanged from round 3. Round 7 had one new P0 (C: the judge deadline was not a registration condition), so round 7 did not close; the operator chose to make the deadline a registration condition and to run round 8 on the result (fixes_round7.md). New: registration.judge_deadline_days and its condition, result_wording.order, the corrected ledger limit, the non-result commitment in §6, one rule for changes after the freeze. Close is unchanged: no new P0 under A–D in this round.

## Close (2026-11-05)

Round 8 closed the review: no new P0 under A–D in any seat (3/4 APPROVE: Codex, Cursor, persona team; Sonnet REVISE with "P0 はありません"). Reviewed target: r3_prereg_round8.md, sha256 a605b1a5bb027295c076f86e5c4133bc211116a0e0b8984a025b2b708898ea79. Round-8 findings (P1–P3) are advisory and recorded in r8_collect.json; the target is frozen as reviewed, without further edits.

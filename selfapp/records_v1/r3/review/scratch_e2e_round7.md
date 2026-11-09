# Scratch end-to-end test of the post-round-6 scripts (2026-11-05, round-7 session)

Scripts under test (sha256 prefix): r3_judge.rb c434fbcfe24d, r3_count.rb 9917ac6f4a9d, r3_anchor.rb ecac3851edd8.
Scratch copies in /tmp/r3s7: r3_anchor.rb with every '.kairos' default replaced by /tmp/r3_kc_s7 (a fresh `kairos-chain init`), r3_judge.rb with ROOT=/tmp/r3jt7, r3_count.rb unchanged (require_relative loads the scratch anchor). grep found no code line referring to .kairos in the copies.
Scratch root /tmp/r3jt7: round-1 launches.jsonl and args (V1 args as t1_V1b.json), a mock freeze record (frozen_at 2026-10-03T05:00Z, codex-cli 0.166.0, args + judge_prompt.md hashes).

Results
- count -> awaiting_judge; --build -> 49 items.
- --run-all on real Codex: preflight ok; judge anchor block 11; runs 1-3 each valid after 1 attempt; every attempt_end/run_end line at 08:35:17.245 UTC, after run 3 started (08:35:01); judge_end anchor block 12; run_all_end. Answers 49 no in each run, identical across runs.
- Second --run-all refused ("the judge has already been run"), exit 1.
- Every attempt's codex_home and workdir no longer exist after the run.
- Scratch ledger: R3Anchor.verify -> {"ok"=>true, "text"=>"Blockchain Integrity Verified: OK (Length: 13)"}.
- Real ledger .kairos/storage/blockchain.json: 0 selfapp_r3_anchor blocks before and after.
- Counter, key check (copies with the scratch judge's sha256 added to the freeze record): unmodified -> one_judge_anchor_matching_build true; two key.json entries swapped -> false; swapped and the build line's key_sha256 rewritten to match (round-6 r6-3) -> false. On a copy whose freeze record names its own root: judge_integrity all true; registration false only where the scratch has no launches (launch checks, launch anchors, report hashes) and rule_files_unchanged (the scratch judge copy differs from the real file).
- Counter with freeze_record.json absent -> {"wording":"not_registered","reason":"freeze_record.json is missing","anchors":[judge 11, judge_end 12]}.

Not tested
- Cleanup on an exception inside one_attempt: the interrupt test (a stalling stand-in codex on PATH, then SIGINT) was denied by the session's permission layer; checked by reading the code only (begin/ensure at r3_judge.rb:116-161).
- The 2026-11-11 branch of r3_count.rb (depends on the clock).

## Second part: the counter after the round-7 fixes (r3_count.rb with the 7-day judge deadline)

- (a) judge in time: frozen_at 2026-11-04T09:00Z, judge anchor 2026-11-05T08:34Z -> judge_anchor_within_deadline true, judge_deadline 2026-11-11T09:00:00Z (wording "incomplete" here only because the round-1 launches precede the shifted frozen_at).
- (b) judge started late: frozen_at 2026-10-03T05:00Z -> within_deadline false, registered false, wording "not_registered: the judge was not run within 7 days of the freeze".
- (c) no judge (fresh scratch ledger /tmp/r3_kc_s7b, no judge/ directory), deadline passed -> the same as (b).
- (d) no judge, deadline not passed -> registered null (interim).
- r3_count.rb --selftest: 30 positive, 16 negative, 1 known miss. Real ledger: 0 selfapp_r3_anchor blocks.

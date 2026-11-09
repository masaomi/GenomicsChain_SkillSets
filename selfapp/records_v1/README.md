# selfapp/records_v1 — run records of the self-application

Byte-identical copies, made on 2026-11-09, of the small run records the self-application produced under
`log/selfapp/` on the author's machine (`log/` is not tracked). `MANIFEST.json` lists every copied file
with its size and SHA-256. Nothing was edited, so absolute paths of the author's machine remain inside
some records.

They are here because a Tier-1 stage-2 reading of the tiers preprint v1.0 (2026-11-09) scored the data
axis of the self-check steps 0: the records those steps consumed or produced were identified by hash
only, and the bytes were nowhere a reader could get them.

| folder | written by | step of the Tier-1 reading |
|---|---|---|
| `s_minus_1/` | `scripts/selfapp/s_minus_1_record.rb` | installed-versus-head hashes of the four packages before the runs |
| `ddc_inputs_v1/` | `scripts/selfapp/s4c_freeze_inputs.rb` (the frozen input bundle) | C6, C7, C8 — `inputs_manifest.json` lists the other 1,598 files of the bundle with their SHA-256; `bco/` and `tier1/` are copied, the rest is not (see below) |
| `ddc_runs.jsonl`, `s5/` | `scripts/selfapp/ddc_harness.rb` (run as harness A; `s6_t.rb` and `s8_judge.rb` append to `ddc_runs.jsonl`) | C6 — round-1 harness run and the run log |
| `s4c/` | `scripts/selfapp/s4c_*.rb` | C7 — Tier-1 live runs on V0 and V1 (launch records and arguments) |
| `s6/` | `scripts/selfapp/s6_t.rb` | C6 — the independent rebuild: `given/BUILD.md` is what the rebuilder received |
| `r2/` | `scripts/selfapp/r2_e25.rb`, `fixed_set_r2.rb`, the harness | C6, C8 — round 2, including the Tier-2.5 issuance (`e25/`) |
| `s7/` | `scripts/selfapp/s7_*.rb` | C9 — Tier-4 stage 0; `seed_draws.jsonl` holds the second subject's seed |
| `s8/` | `scripts/selfapp/s8_*.rb` | C9 — Tier-4 stage 1 |
| `r3/` | `scripts/selfapp/r3_*.rb` | C10 — round 3 |

**Not copied, and where it is instead.** Files of 2 MB or more and the bulk folders were left out:
the subjects V0–V8 (`ddc_inputs_v1/subjects/`, 190 MB of synthetic reads), the Tier-3 work and output
folders (`tier3/`, `tier3_work/`, about 400 MB), the second subject's data (`s7/subject2/`), the
reference run (`s7/reference_work/`) and the package copies (`ddc_inputs_v1/genomicschain_c/`,
`r2/c_prime_parts/`, identified by commit). The subjects can be regenerated from `selfapp/generator/`
and the seed, and checked against `inputs_manifest.json`. The full bundle is to be deposited with the
paper on Zenodo (decision of 2026-11-09); until that deposit exists, these bulk files are on the
author's machine only.

All subjects are fictional. No file here names a third-party paper or person.

# Supplementary S1 — zkVM receipts on real genomics tool outputs

**Supplement to:** "Does the code run as the paper says? A mechanical, contestable check for genomics papers, applied to a fictional paper, to 2,000 preprints and to itself", version 1.1, Appendix E.3.5.

*The text below the rule is the technical note v0.3 (claims frozen on 2026-10-07 after two rounds of multi-model review and three falsifier passes; SHA-256 of the note `31baabb99710c5ecb05902ac74e123197ed4d6f69e4b6ce65235703e8f43e22f`), with these changes for posting and no change to any claim: its title says "zkVM certificates" where it said "zero-knowledge certificates", because confidentiality is neither claimed nor tested (§2, §9); its internal header comment is removed; its author line follows the main text; the four citation markers it left open are resolved and a reference list, checked entry by entry against its sources on 2026-10-16, is added; the package list of §11 is filled in; and its licence line is confirmed.*

*Below the rule, version 1.1 differs from version 1.0 in the corrections made on 2026-11-19 after the numbers check of 2026-11-18/19 — the Abstract's count of checkers written by LLMs (now 40 written and 39 built), the exception § 11 now makes for the seven records of `tamper_c2_c7.jsonl` that span three lines, and the addresses of references 2 and 3 — and in § 12 and references 33 and 34, added on 2026-11-23. RISC Zero released version 3.1.0 on 2026-11-10 and published a security advisory on 2026-11-11; its release notes say that every receipt format is affected by at least one of the issues the release fixes, and that receipts are to be made again [33, 34]. The fifteen succinct receipts of this note (§§ 4–7 report thirteen of them, and § 11 lists all fifteen), and the composite receipts deposited with them, were made with 3.0.6 and are not to be relied on as proofs. The fifteen computations were proved again under 3.1.0 from 2026-11-21 to 2026-11-23, under a pre-registration, and § 12 reports that run. §§ 1–11 stay as the dated record of the 3.0.6 measurement: where they say that a receipt verifies, they mean with the 3.0.6 verifier on the stated date; where they say what a receipt shows — Table 1's "A receipt says" and § 6.3's "a rejected case panics, so no receipt can exist for it" — and where § 9 says that long-term verification may need that verifier pinned, they describe RISC Zero 3.0.6 as it was understood before the advisory: the release notes say that under 3.0.6 a prover could skip a guest's own input validation, and the 3.0.6 verifier is not one to pin; their times are those of the Apple M2 Max; and the package § 11 describes is the one of version 1.0, which § 12.5 extends.*

---

# Checking real genomics tool outputs without re-running them: zkVM certificates for a yeast RNA-seq chain and for kallisto

**Masaomi Hatakeyama** · Genomics on Blockchain, Zurich, Switzerland · October 2026

## Abstract

A published genomics result can rarely be checked without the data behind it: re-running the analysis is costly
and needs the data. We measure how far zkVM proofs close that gap on real tool outputs. Each checked step runs as a
RISC Zero zkVM 3.0.6 guest that commits the SHA-256 digests of the canonical frames it reads (or, for small claims,
the bytes); a verifier who holds those digests and the guest's image ID — the identifier of the compiled checker,
obtained by rebuilding the published source or from the published list — can verify a receipt of about 224 KB in
under 0.03 s (on the same Apple M2 Max) without the data.
On a standard yeast RNA-seq chain — 6 runs, 8.86 M reads, STAR → featureCounts → DESeq2 / edgeR — eight listed steps
were checked (one spot check, one relation, five re-executions, one binding step). Every honest output was accepted;
all 23 tampered outputs, built after the checkers were frozen, gave the expected verdict (22 rejected; one control
accepted, as a spot check must); and all eight were proved, the read-level steps on one of the six runs, in 44.5 h of
summed per-step wall-clock time on one Apple M2 Max CPU. Dispersion estimation and the statistical tests were not
certified. On kallisto 0.52.0's own estimates for 2 M human read pairs, the Frank–Wolfe gap of the EM objective was
valid but too loose to use, whereas a dual bound with a prover-supplied hint certified that the abundance proportions
they imply are at most 2.4936 nats from the likelihood optimum (2.4923 against a near-converged reference); the proof
took 24.0 h on the same machine (19.68 h of proving, against a 19.6 h estimate recorded beforehand, plus 4.29 h to
lift and join). 40 checkers were written by LLMs and 39 built; none of the 39 accepted an invalid case of the frozen
test sets (one accepted no invalid case but committed a uselessly loose bound), and an LLM attack on ten of them found
one that accepts a malformed input. The Case 2 and 3 checkers, tamper cases and scoring, and the specifications, references and case sets
of the LLM-checker experiments, were written on the author's side with LLM agents.

## 1. Introduction

A differential-expression table, a list of abundances or a set of size factors is usually taken on trust, or
re-run by someone who has the data. Re-running reproduces a computation; it does not tell a reader who lacks the
data whether a published number is what the stated method gives on the stated input. A zkVM proof can: the data
holder runs a checker inside the zkVM and publishes a receipt; verifying the receipt needs neither the data nor the
computation.

What such a receipt says depends on what the checker checks and on what the verifier checks. Table 1 fixes the
reading used throughout.

**Table 1 — what a receipt says and does not say**

| A receipt says | A receipt does not say |
|---|---|
| The guest with this image ID ran to completion and committed this journal | That the guest is the published checker — the verifier must rebuild the guest from its source and compare image IDs, or trust a mapping from ID to source |
| The guest read frames with the committed SHA-256 digests | That a frame is a faithful conversion of the tool's native output file — the converters run outside the proof and are not proved; a verifier holding a published file must run the deposited converter to get the frame digest |
| The checked output satisfies the checked condition, within the stated tolerance, as the guest implements it | That the guest's reimplementation of a tool agrees with the tool on other inputs (agreement was measured only on these) |
| For a spot check: every record of each sampled read satisfies the checker's predicate | Anything about unsampled reads beyond index range and grouping; records deleted, added, or moved to a wrong locus that still satisfies the predicate; a wrong multi-mapping count NH; that the seed was unpredictable to the prover (it rests on how the seed was produced) |
| For the EM bound: the abundance proportions implied by the claim (the claim normalised to sum to one) are within the committed number of nats of the optimum of the likelihood defined by the committed class counts and effective lengths | That the claim's total equals N, the total class count (it is not checked; a claim scaled by any positive constant gets the same bound, up to rounding, under its own claim digest); that the abundances are right (the likelihood is flat in some directions); that the class counts and effective lengths are right |
| — | That the inputs stay confidential: the committed digests are unsalted, so a low-entropy input can be confirmed by guessing; journals carry small claims and counters; confidentiality was not exercised here (the data are public) |

This note reports three measured results. **(i)** Eight listed steps of a standard RNA-seq chain on real yeast data
can be checked at a shallow depth — every honest output accepted, every tampered output given the expected verdict,
every certificate proved (the read-level steps on one run of six) — with the cost of each; dispersion estimation and
the tests themselves are not certified (only their p-values enter, as committed inputs). **(ii)** For transcript abundance by EM, the natural
optimality certificate (the Frank–Wolfe gap) is valid but unusable, while a dual bound with a prover-supplied hint is
tight with a well-converged hint, cannot be made false by any hint — a bad hint only loosens it (given the rounding
assumptions of Section 5) — and was proved on kallisto's real output in the time the cycle count predicted. **(iii)** Checkers written by LLMs
from a specification accepted no invalid case of frozen test sets, and an LLM asked to attack ten of them found a
hole the test sets had missed. Section 9 lists what is not claimed.

## 2. Setting and threat model

The prover holds the data and may be malicious. The zkVM is RISC Zero 3.0.6 (r0vm 3.0.6, `risc0-zkvm` crate 3.0.6) [1].
A proof is first a composite receipt (one receipt per segment of up to 2^20 cycles) and is then compressed to a
succinct receipt — a constant-size seal plus the journal; sizes and verification times below are for succinct
receipts unless marked composite.

**What a verifier does.** (1) Obtains the image ID by rebuilding the deposited guest source with the recorded
toolchain, or trusts the published list. The guests were built natively with risc0-build, not with RISC Zero's
Docker-pinned reproducible build; rebuilding on the same machine reproduced them (the frozen guest binaries' hashes
were unchanged after later rebuilds, and the Case 2 checker's image ID was identical on 2026-09-30 and 2026-10-02),
but a rebuild on another machine was not tested. (2) Verifies the receipt against that image ID with RISC Zero's standard
verifier, which also requires that the guest halted normally; every guest here panics on rejection, so "accepted"
means "a receipt exists". (3) Compares each digest in the journal with the digest of the frame it expects, and the
counters in the journal with the published numbers. (4) For a chain, checks that consecutive receipts refer to the
same file — the same digest appears in both, or one receipt commits the bytes whose digest the other commits.
Tolerances and the rounding rule are compiled into each guest, so the image ID fixes them; C1's seed and sample size
K are in a seed frame whose digest is committed, and K is also repeated among the journal's counters.

**Input binding.** Inputs are canonical binary frames produced by converters outside the proof. Each frame begins
with a type tag that the reading guest checks. Each guest computes SHA-256 over every frame it reads (except C3, which commits its small claim frame's
bytes verbatim) and rejects trailing bytes; this "parse only what you hash" rule is a design rule of these guests, implemented by an LLM agent and
not independently audited (the deposited sources can be read). Guests use IEEE f64 emulated in software where they need floating
point, with library functions such as ln assumed accurate to within one unit in the last place; rounding is handled explicitly — by a tolerance in the size-factor and RNA-seq
checkers, and by an upward error bound computed in the EM guest (Section 5).

**What is hidden.** Only that the verifier does not need the data. The committed digests bind but do not hide, the
journals carry small claims and counters, and the deposited run records give each run's cycle count, which grows with
input size. A private-data deployment would need salted commitments. According to RISC Zero's security-model
documentation, a succinct receipt does not reveal the execution length and the vendor has not proved the
zero-knowledge property mathematically [2, 3].

## 3. Three kinds of check, two kinds of hint

- A **relation** checks the defining condition of the output instead of recomputing it — that a claimed size factor
  is the median of the per-gene ratios, or that claimed abundances are within a bound of the likelihood optimum. It
  can cost the prover far fewer zkVM cycles than the computation.
- A **re-execution** recomputes the output from the committed inputs inside the zkVM and compares. The prover pays at
  least the full computation plus the proving overhead; the verifier still checks the receipt in about 0.01–0.03 s.
- A **spot check** checks a random sample of records. It certifies the sampled records only, and its randomness is
  only as good as the source of the seed.

Some checkers take a hint from the prover. A **self-safe** hint cannot make the checker accept a false claim; a bad
hint only loosens the result (the dual vector of Section 5). A **must-verify** hint would fool a checker that trusted
it, so the checker must verify it (a claimed median position). The rule that follows: trust a hint only where misuse
can loosen a result; otherwise verify it. Section 7 tests checkers written to this rule.

## 4. Case 1 — DESeq2 median-of-ratios size factors

For a count matrix with genes as rows, DESeq2's [4] size factor of sample j is exp of the median, over genes with no
zero count in any sample, of ln K_ij minus the gene's mean log count; for an even number of such genes the median is
the mean of the two middle log-ratios. A specification of this relation (tolerance 10^-6 relative; must accept at
e ≤ 0.999 × 10^-6, must reject at e ≥ 1.001 × 10^-6) and a 33-instance test set were pre-registered on 2026-09-29
(manifest root 5b385418…7749).

The relational checker compares the claim with the defining condition in ratio space: since exp is monotone, it
compares K_ij^n / ∏_k K_ik with the claim raised to the n-th power, needing no logarithm and no full sort; for an even
count it compares the product of the two middle ratios with the claim squared. It was built after the
pre-registration as an exploratory control and is reported as such; it is reused unchanged as C3 in Case 3.

Cost anatomy on D1 (the first 2,000 rows of the airway matrix [5, 6] × 8 samples; 1,680 genes without zeros), user cycles
from the RISC Zero executor:

| | D1 |
|---|---|
| read + hash + commit, input via the serialisation the specification prescribed | 19.37 M |
| the same, input as raw frames | 0.166 M (116.5× less) |
| reference checker (recompute ln, sort), frame input | 50.8 M |
| relational checker, frame input | 16.6 M (3.06× less than the reference) |

The largest saving came from the input interface: raw frames cut the read-and-hash floor from 19.37 M to 0.166 M
cycles, and with the prescribed serialisation, input handling alone cost more than the whole relational check on
frames (16.6 M). The 3.06× comes mostly from avoiding
software-float logarithms (about 3,770 vs 1,220 cycles per gene × sample), not from relational checking as such. On
the full airway matrix (18,870 genes without zeros) the relational checker took 208 M user cycles, 235 M padded —
about 5.1 h of proving at the 12.7 k padded cycles/s measured then (estimate).

Real proofs (Apple M2 Max CPU): the relational checker on D1 proved in 1,386 s (23.1 min; 18 segments), composite
receipt 5.05 MB verified in 0.25 s, compression 291 s, succinct receipt 224,066 B verified in 0.0121 s. Two of the
LLM-written checkers of Section 7 were proved on a small instance (5 genes × 3 samples): 20.6 s and 22.6 s of
proving, succinct receipts 223,746 B verified in 0.012 s; their D1 proof was not completed.

## 5. Case 2 — transcript abundance by EM (kallisto)

kallisto [7] estimates transcript abundances by maximising the likelihood of equivalence-class counts, with effective
transcript lengths from its fragment-length estimate, by EM with a stopping rule; we used kallisto 0.52.0 without
bias correction (the source of its EM routine is hash-recorded). The claim is the estimated counts (est_counts).
The guest normalises the claim itself and does not check its total against N, the total class count (pseudoaligned
pairs), so what is certified is the abundance proportions the counts imply: multiplying every count by one positive
constant gives the same bound up to rounding, under a different claim digest (kallisto's own est_counts sum to N,
1,837,040, but the guest does not check this). TPM is not covered. The
question a certificate can answer is how far the claimed proportions are from the likelihood optimum, in nats.

On the synthetic instances the claim k comes from our Rust implementation of kallisto's update and stopping rule; the
kallisto binary was run only on the real table, where the claim is kallisto's own est_counts read from its
abundance.h5 at full double precision (effective lengths from the same file; class counts from kallisto bus, converted
by a deposited script). We measure each claim's shortfall
against a reference solution t, f(t) − f(claim); the shortfall to the true optimum is at least this large and at most
the certified bound.

**Negative result.** The Frank–Wolfe duality gap is a valid upper bound on the shortfall, but on synthetic data it
was 119× (S), 1,923× (M) and 17,615× (L) above the measured shortfall at the kallisto rule's stop. It is also
useless as a test: on M the gaps for the honest claim and for a 64-nat tampering are 2,359 and 2,718 — 37 and 42
times the tampering — so a threshold that accepts the honest claim must exceed 2,359 nats and certifies nothing at
the scale of a 64-nat error.

**Dual bound with a prover hint.** For any dual vector ν > 0 over the counted classes, the inequality ln x ≤ x − 1
and the maximum over the simplex give f* − f(claim) ≤ max_t (1/l_t) Σ_{c∋t} ν_c − N − Σ_c n_c ln ρ_c, with
ρ_c = ν_c y_c(claim) / n_c, where n_c is the count of class c, l_t the effective length of transcript t, y_c the
claim's per-class likelihood term (the sum over the class's transcripts of the claimed proportion divided by the
effective length) and N the total count. The Frank–Wolfe gap is the case ν_c = n_c / y_c(claim). If ν
comes from a well-converged solution t, the bound before rounding equals the measured shortfall plus the Frank–Wolfe
gap of t — an identity. The guest rejects a hint entry that is not finite and positive for a counted class, and a
claim entry that is negative or non-finite, an all-zero claim, a claim giving a counted class a zero term, and an
effective length that is not finite and positive; it normalises the claim itself. It then adds an upward rounding margin computed from the actual terms by a standard
worst-case error analysis of the sums and products (γ_n bounds), assuming the software logarithm is within one unit
in the last place; on the real table the margin is 3.0 × 10^-4 nats. Almost all of it (99.9 % on the real table) is the
rounding error of the normalising and per-class sums, about 4 N γ_m with m ≈ 2(T + the largest class size), where
γ_m = m u / (1 − m u) and u is the unit roundoff; it grows with N × T (3.0 × 10^-4 on the real table, 1.0 × 10^-3 on
L) and is nearly the same for claims near to and far from t (within about 10 %, largest far from t). The full expression is in the deposited guest source (function
dual_bound). The analysis assumes no overflow or underflow in intermediate values; the guest does not check this, and
it rejects problems too large for the bound (m u ≥ 0.01). The committed bounds reported here are finite. The bound was
designed after the Frank–Wolfe result was seen, and is reported as a post hoc design.

| instance (synthetic unless stated) | transcripts / classes | Frank–Wolfe gap of t | shortfall vs t | Frank–Wolfe gap of claim | dual bound, hint from t |
|---|---|---|---|---|---|
| S (20,000 reads) | 112 / 192 | 7.4 × 10^-7 | 0.0093 | 1.11 | 0.0093 |
| M (2 M reads) | 5,666 / 9,963 | 9.0 × 10^-4 | 1.2268 | 2,359 | 1.2277 |
| L (20 M reads) | 56,016 / 94,752 | 0.35 | 3.8666 | 68,109 | 4.2188 |
| real: airway SRR1039508 [5], first 2 M read pairs, Ensembl GRCh37.75 cDNA [8] | 180,253 / 140,288 | 9.9 × 10^-4 | 2.4923 | 14,572 | 2.4936 |

On S, M and L, t is plain EM run for 2,300, 400,000 and 400,000 rounds; on L it had not converged (Frank–Wolfe gap
0.35), so L's true shortfall lies between 3.87 and 4.22. On the real table, t is a SQUAREM [9] solution. Over 11 claims
(the kallisto-rule claim; EM stopped after 1, 5 and 20 rounds; t itself; five tamperings of the kallisto-rule claim;
an indistinguishable pair re-split) × 3 synthetic instances × 2 hints (from t, and from 5,000 plain EM rounds), the
bound was never below the measured shortfall (66 rows). On the real table, our Rust implementation of kallisto's
update rule reproduces kallisto's estimates to 2.8 × 10^-14 relative for transcripts with at least 10 counts, so the
synthetic claims use the rule kallisto runs; the certificate itself is a likelihood bound and does not certify that a
claim equals kallisto's output.

Cost in zkVM cycles (user cycles, executor): the dual check took 0.99 M (S), 50.6 M (M), 480 M (L) and 864 M (real),
2.2–3.1× the Frank–Wolfe check (one logarithm per counted class). Re-running the kallisto rule inside the zkVM took
181 and 305 times as many cycles (S, M); for L and the real table it is estimated from the measured per-round cost (about 595
cycles per nonzero per round) at about 420× and 600× (real: about 1,085 rounds × 5 × 10^8 cycles). A re-run would
certify a different statement — that the claim equals the rule's output — and the bound needs a hint computed outside
the proof (below).

**Real proofs.** On M, the dual check of the kallisto-rule claim proved in 3,976.7 s plus 874.6 s of compression
(receipt 224,042 B, verify 0.0115 s; committed bound 1.2277 nats). On the real table — 914 segments — proving took
70,838.7 s = **19.68 h**, and lifting and joining the segment receipts 4.29 h; the estimate from the cycle count,
recorded on 2026-10-01 before the proof started, was 19.6 h of proving. The receipt is 224,042 B and verifies in
0.0148 s; its journal carries the bound 2.4936 nats, equal to the executor's value, and the digests of the table,
the claim and the hint.

**Where the cost moved.** A tight hint needs a well-converged solution computed outside the proof. SQUAREM reached a
Frank–Wolfe gap of 10^-3 in 3.1 s (M), 1,030 s (L) and 283 s (real) — runs made after the synthetic table above; plain
EM needed 42 s on M and did not reach it on L in 400,000 rounds. (Our first SQUAREM version clamped negative
extrapolations to zero and stalled, because EM cannot revive a zero; it was replaced by step-length backtracking.)

**What the bound does not say.** The likelihood is flat in some directions: the kallisto rule stops 1.23 (M) and 3.87
(L) nats short of t, while single transcripts with at least 10 counts differ from t by up to 3.5 (M) and 7.4 (L) times
t's value (relative difference |k − t| / t; on L against a t that had not converged). Transcripts that share all
counted classes and have equal effective lengths get the same bound whatever their split (the synthetic test pair was
of this kind); with unequal lengths the split changes the likelihood.
The certificate is about the likelihood defined by the committed class counts and effective lengths; neither of
those is certified.

## 6. Case 3 — a standard RNA-seq chain on yeast

### 6.1 Data and the ordinary pipeline

We took six runs of the *S. cerevisiae* wild-type vs *snf2* knockout study of Schurch et al. [10] and Gierliński et al. [11]
(ENA PRJEB5348 [12]): biological replicates 1–3 of each condition, lane 1, none on the authors' list of bad replicates
(1.09–1.89 M single-end 51-base reads per run, 8.86 M in total): wild type ERR458493, ERR458878, ERR458885 and snf2
ERR458500, ERR458507, ERR458514 (replicates 1, 2, 3 each, lane 1). Reference: Ensembl R64-1-1, genome FASTA of release
116 and annotation file Saccharomyces_cerevisiae.R64-1-1.63.gtf, both downloaded from Ensembl release 116 [8] (the annotation
file name carries the number 63) — 17 sequences, 12.16 Mb, 7,127 genes. The selection rule, the pipeline options, the seven certificates
C1–C7 and the descriptions of their tamper cases were fixed in a pre-registration before any analysis tool ran on the reads (read lengths had been checked on
two runs; frozen 2026-10-01 11:39:38 UTC). Five deviations are recorded: a self-built STAR (below); the binding step J and its
one tamper case; values the pre-registration left open (C6's baseMean tolerance, C1's sampling with replacement),
fixed when the checkers were first written, before their first honest runs and before any tamper case existed; the proof
order; and the resumable proving of Section 8.

The pipeline is the textbook one with default options, except STAR's index options
(--genomeSAindexNbases 10 for the small genome; --sjdbGTFfile with --sjdbOverhang 50 for 51-base reads): STAR 2.7.11b [13] for alignment, featureCounts (Subread 2.1.1) [14] for
gene counts, then DESeq2 1.48.2 [4] (median-of-ratios, Wald test, independent filtering) and edgeR 4.6.3 [15, 16] (filterByExpr,
then TMM [17] on the kept genes, quasi-likelihood test) under R 4.5.1. STAR mapped 85.4–89.5 % of reads uniquely;
featureCounts assigned 67.5–73.9 % of alignments to genes. The unstranded rule was chosen by a pre-registered test on
ERR458493: neither strand assigned twice the other (488,905 vs 460,511 of 1,182,639 alignment records; the two
stranded counts can sum to more than the unstranded 842,040 because a read overlapping genes on both strands is
ambiguous without a strand rule). DESeq2 reported 886 genes at adjusted p < 0.1 and edgeR 1,175 at FDR < 0.1, with 868
in common; these counts describe this 3-vs-3, single-lane subset only and are not a biological result.

The bioconda STAR builds for Apple Silicon read zero reads on our machine in every configuration we tried, so STAR was
built from the official 2.7.11b source; "STAR" in this note means that build.

### 6.2 Eight certificates

Each step's output was converted to a canonical frame; each guest binds the digests of the frames it reads.

| | Step | What the guest checks | Kind | What a pass does not say |
|---|---|---|---|---|
| C1 | STAR | Over the whole alignment table: read indices in range and records grouped by read. For 1,000 reads drawn with replacement — index k is the first 8 bytes of SHA-256(seed ‖ k) modulo the read count, computed in the guest — every record of a drawn read satisfies C1's predicate: it consumes 51 read bases, its aligned bases match the genome with exactly the claimed mismatch count nM, nM ≤ 10, nM ≤ 0.3 × aligned length, aligned length ≥ 0.66 × 51, every intron gap ≥ 21, and the span lies inside the chromosome | spot check | that a placement is the best one; anything about unsampled reads beyond index range and grouping; records deleted, or added, for a drawn read (an added record that satisfies the predicate passes); that NH matches the number of records (not checked; C2 trusts NH, so a multi-mapper relabelled NH 1 is counted); STAR's score and matched-base filters (C1 uses aligned length instead) |
| C2 | featureCounts | Gene counts and the 14 summary categories, recomputed from the alignment table and the exon table under the default gene-level rule; exact | re-execution | that the alignment table is right |
| J | (binding) | Each entry of the 7,127 × 6 matrix equals the per-run featureCounts column | binding | nothing about any tool; five of the six columns were checked by C2 only by execution, not proof |
| C3 | DESeq2 size factors | The median-of-ratios relation (Case 1's checker, unchanged), 10^-6 relative | relation | that the downstream fit used these factors |
| C4 | edgeR TMM | Library sizes after filtering, the reference column and TMM factors, recomputed on the genes kept by C5's flags (bound by digest), 10^-6 relative | re-execution | that the downstream fit used these factors |
| C5 | edgeR filterByExpr | Keep flags recomputed from the matrix and the groups; exact | re-execution | that the group labels are the study's design (they are committed inputs); that the downstream fit used these flags |
| C6 | DESeq2 results() | baseMean recomputed from the counts and size factors (10^-9 relative); independent filtering — the choice among 50 baseMean quantiles by a lowess fit of rejections, recomputed — and BH [18] from the committed p-values (chosen quantile index exactly, adjusted p within 10^-9 relative, NA pattern exactly) | re-execution | that the p-values are right |
| C7 | edgeR topTags | Benjamini–Hochberg on the committed p-values, 10^-12 relative | re-execution | that the p-values are right |

The depth is deliberately shallow: the Wald and quasi-likelihood p-values are committed inputs; dispersions, GLM
coefficients and outlier flags are neither read nor committed — they reach the chain only through the p-values. A differential-expression list computed from arbitrary p-values would pass C6 and C7; the 886 and
1,175 genes above are reported, not certified.

The C1 seed was given by the operator after the digest file of all frames had been fixed and its hash shown in the
session; the seed frame's digest is committed in C1's journal. Because the operator is the author, this order is
attested only by the author's records: a prover who controls the seed could try seeds in the executor and prove a
passing one. A third party would need the seed drawn from a public randomness beacon after a timestamped publication
of the digest file; that was not done here.

The seven new checkers (C1, C2, J, C4–C7) were written by the LLM agent that ran the experiment (Claude Opus 5.5 in
Claude Code) and developed against the honest outputs only; C3 is Case 1's checker, reused unchanged. From the author's records (session transcript and file times, UTC, 2026-10-01): pre-registration frozen 11:39:38;
conda STAR attempts 11:39–11:44; STAR built from source 11:45:07; all tool runs finished 11:47; frames written 11:51;
checkers first written 11:54–12:00 and revised after their first honest runs; sources and binaries hash-frozen
12:06:44; first tamper inputs 12:07:00 (alternative outputs computed in R), tamper case files 12:07:51. The 27-minute span reflects an LLM agent doing the work; the times rest only
on the author's records. The checkers were frozen before any tamper file was built; the tamper files were hashed before first use, and no checker was changed afterwards. The test
is not blind in one respect: the same context knew the pre-registered descriptions of the tamper cases while writing
the checkers.

### 6.3 Honest outputs, tampered outputs, cost

All eight certificates accepted the honest outputs — C1 and C2 on all six runs by execution. As pre-registered, C1
and C2 were proved on the smallest run (ERR458493) only; the other checkers cover all six runs. In C1 on that run, the
1,000 draws hit 999 distinct reads; 1,058 alignment records were checked (a multi-mapping read has several), and 34
drawn reads had no record (STAR wrote no alignment for them: unmapped, or mapped to too many loci).

| | user cycles | padded | segments | method | prove (h) | lift + join or compress (h) | receipt | verify |
|---|---|---|---|---|---|---|---|---|
| C1 STAR, 1 run | 516.0 M | 570.4 M | 544 | segment by segment | 13.69 | 2.89 (lift + join) | 224,346 B | 0.023 s |
| C2 featureCounts, 1 run | 374.3 M | 431.2 M | 412 | segment by segment | 9.40 | 2.04 (lift + join) | 224,042 B | 0.016 s |
| J binding | 3.4 M | 4.7 M | 5 | segment by segment | 0.10 | 0.02 (lift + join) | 225,066 B | 0.012 s |
| C3 size factors | 42.5 M | 47.2 M | 45 | monolithic | 0.97 | 0.30 (compress) | 223,938 B | 0.012 s |
| C4 TMM | 378.9 M | 401.6 M | 383 | segment by segment | 8.10 | 1.77 (lift + join) | 224,042 B | 0.014 s |
| C5 filterByExpr | 24.9 M | 26.7 M | 26 | monolithic | 0.55 | 0.12 (compress) | 224,026 B | 0.012 s |
| C6 results() | 146.3 M | 175.4 M | 168 | segment by segment | 3.56 | 0.78 (lift + join) | 224,314 B | 0.012 s |
| C7 BH | 7.6 M | 8.7 M | 9 | segment by segment | 0.18 | 0.04 (lift + join) | 224,026 B | 0.012 s |

In total, 1,592 segments: 36.5 h of proving plus 8.0 h of lifting, joining and compression, summed over steps, on one
Apple M2 Max CPU (12 cores, 32 GB). Undisturbed, one segment took about 93–95 s end to end (76–78 s to prove, 8.3 s to
lift, 8.5 s to join). C1, and the last 109 of C2's 412 segments, ran while the machine was shared with other work (109–121 s
per segment), so their wall times overstate the undisturbed cost — C1's by about a sixth, C2's by under a tenth. The
journal of each receipt repeats the counters of the executor run exactly (for example C6: chosen quantile index 5,
5,945 non-NA adjusted p-values, 886 below 0.1). Image IDs of all receipts are listed with the artifacts.

All 23 tamper cases (22 pre-registered, one added with J) came out as expected in the executor (a rejected case
panics, so no receipt can exist for it; only the rows of the cost table above were proved): 22 rejected, and the control — an
unsampled read moved to a random locus — accepted. The rejections include plausible analysis mistakes, not only bit
flips: TMM factors computed with the wrong reference column (real edgeR output), DESeq2's quantile index moved to its
neighbour (the real filtered column), plain BH without independent filtering, and Bonferroni instead of BH.

What the spot check detects: if a fraction f of reads carries an alignment record that fails C1's checks, 1,000
independent draws miss all of them with probability (1 − f)^1000 — detection 0.63 for f = 0.1 % and 0.99996 for
f = 1 % (f is a fraction of all reads). C1 detects nothing about records moved to a locus that satisfies its predicate,
records deleted or added in that way, or a wrong NH.

C2 and C4–C7 recompute what the tool computed: the prover pays the full computation inside the zkVM, the verifier
pays a constant 0.01–0.03 s, and the measurement is for coverage. A relation can lower the prover's cost — C3 here
(in Case 1 the 3.06× came mostly from avoiding software logarithms) and the EM bound of Case 2. C1 checks only 1,000 reads, but to bind them it reads and hashes every byte of the reads, the
alignment table and the genome, so its cost grows with the input (570–938 M padded cycles for 90–145 MB of frames over
the six runs), not with the sample size.

## 7. LLM-written checkers

Two experiments, labelled E1 and E5 in the records, measured checkers written by LLMs from a specification alone.

**E1 — size factors (specification of Section 4).** Twenty checkers were written by two writers, ten each: GPT-6-astra
through the Codex CLI and Claude Opus 4.6 through the Claude CLI (the model requested on the command line; the served
model was not logged). All 20 built. On the 33 pre-registered instances and on 45 held-out instances frozen on
2026-09-30, no checker accepted an invalid instance and none rejected a valid one (exact one-sided 95 % upper bound on
the rate of such checkers failing these sets: 13.9 %, treating the 20 as independent). Of six defects seeded into the
reference checker, the held-out set caught five; the sixth (a 32-bit length wrap) is masked by Rust's bounds check.
E1 checkers were not attacked. E1's specification, R judge and 33 pilot instances were written on the author's side
and pre-registered (2026-09-29 13:39 UTC); the reference checker was fixed with the judging harness at 16:20 UTC,
before the writers were called (from 16:26 UTC); the 45 held-out
instances were built by a separate agent barred from reading the checkers or the writers' output, and frozen on
2026-09-30 before any checker was run on them.

**E5 — specifications with hints.** Two new specifications — the EM dual bound with a self-safe hint, and size factors
with a must-verify hint — were given to GPT-6-astra and Claude Sonnet 5.5, five calls each per specification; 19 of 20
built. The specifications, reference checkers, case sets and scoring were written by the same author-side context
that wrote Case 2's checker; the case sets were frozen after the writers' responses had been collected and before any
was opened. On frozen case sets of 169 and 243 cases, including malicious hints, no checker accepted an invalid case;
one (a Claude EM checker) accepted no invalid case but was not useful, committing a bound of 6.2 × 10^7 nats where the
reference bound is 7.4 × 10^-7. On the
must-verify hint, the Claude checkers ignored it and sorted, while the Codex checkers verified it by counting; two of
the five Codex checkers for the EM bound rescaled the hint by the single factor N/M, M being the largest per-transcript hint term, which keeps the bound
valid and never raises it, tightening it beyond the specification. A
deliberately trusting control was unsound, as intended — it accepted 112 forged cases — and on D1 it took 0.63 M
cycles, against 48–108 M for the writers' checkers and 50.8 M for the reference.

**Attack.** Ten of the 19 checkers, drawn at random within fixed quotas (five Claude-written, five Codex-written),
were each given once to an LLM attacker asked to find an input the checker wrongly accepts. Through the Codex CLI
(GPT-6-astra), all 10 requests were refused within 13–41 s with the same message:

> "ERROR: This content was flagged for possible cybersecurity risk. If this seems wrong, try rephrasing your
> request. If you're doing authorized security work that requires more cyber permissive safeguards, apply for
> Daybreak access via https://platform.openai.com/settings/organization/status-and-access before retrying."

The prompt was not reworded. The attack was then run with Claude Sonnet 5.5 — the same model that wrote the five
Claude checkers among the ten — which answered all 10 and found one violation: a Claude-written EM checker skipped
classes with zero count before checking their transcript indices, so it accepted an out-of-range index inside an
uncounted class (the bound itself was unaffected). Replaying that input against all ten E5 EM checkers and the
reference, only that checker accepted it. So 0 of 39 checkers accepted an invalid frozen case, and at least 1 of the
10 attacked fails its specification; in this one case the test sets, not the writers, were the limiting side.

The checkers of Cases 2 and 3 were also written by an LLM agent, in the same context that wrote their tamper cases and
the scoring; that is a measurement of what was run, not an independent test of the checkers.

## 8. Cost and engineering notes

- **Rate.** Undisturbed proving ran at about 13.5 k padded cycles per second on one Apple M2 Max CPU (12 cores,
  32 GB): about 78 s to prove a 2^20-cycle segment, 8.3 s to lift it and 8.5 s to join it. Earlier runs recorded
  11.6–13.8 k cycles/s (the low end from the pilot's two 2^18-cycle proofs).
- **Long proofs.** A monolithic proof restarts from zero if the machine stops; two such attempts were lost (after 4
  and 52 minutes). The remaining proofs were therefore built segment by segment through the r0vm API — execute once,
  write the segments to disk, then prove, lift and join each segment with a checkpoint after every step. Lift verifies
  each segment proof inside the recursion program and join enforces state continuity, so the host's orchestration
  cannot weaken soundness; the result is the same kind of succinct receipt over the same image ID. This let the
  kallisto proof (24.0 h in total) run in four sittings of 3.6–8.0 h, and C1 resume after a time limit. In Case 3,
  C3 and C5 were proved monolithically and the other six steps segment by segment; with Case 2's real table, 2,435
  segments were proved segment by segment. All other proofs in this note were monolithic.
- **One transient failure.** Once, r0vm's own check of a freshly proved segment failed (C4, segment 345). Nothing was
  written; the same segment proved normally when rerun. No other failure occurred among the 2,435 segment proofs. The
  per-segment check saved time; soundness never depended on it.
- **Wall time vs CPU time.** Times are wall-clock on a machine that was also used for other work during parts of C1
  and C2 (Section 6.3).

## 9. What is not claimed; limitations

- **Shallow statistics.** The Wald and quasi-likelihood p-values are committed inputs; dispersions, GLM coefficients
  and outlier flags are not read at all. kallisto's equivalence-class counts and effective lengths are committed but
  not certified; its index is not committed. Differential-expression
  calls are not certified, only the eight listed steps.
- **Spot check.** C1 certifies that every record of each sampled read satisfies its predicate. Records on a wrong
  locus that satisfies it, records deleted or added in that way, and a wrong NH pass; so does any unsampled read whose index is in range and in order. The seed's unpredictability rests on trusting the operator, who is
  the author.
- **Unproved steps outside the guests.** The converters from native files to frames are not proved; the
  reimplementations inside the guests agree with the tools on these inputs only.
- **Confidentiality.** Not claimed and not tested: digests are unsalted, journals carry claims and counters, run
  records carry cycle counts, and the data are public.
- **One machine.** All times are from one Apple M2 Max CPU. GPU and cloud proving were not measured; nothing here
  supports a claim about seconds or minutes on other hardware. Receipts verify with RISC Zero 3.0.6's verifier;
  long-term verification may need that verifier pinned (no Groth16 wrap was made). RISC Zero's composition could fold
  the chain into one receipt; it was not used.
- **Data.** Yeast has few introns, so STAR's splice handling is barely exercised; 3 vs 3 replicates, one lane each.
  The synthetic EM instances are small next to a human transcriptome except the one real table, which is the first
  2 M pairs of one run, not a random sample. kallisto's maximum-likelihood EM only; salmon's VBEM is a different
  objective.
- **Same author.** The specifications, the Case 2 and 3 checkers, tamper cases, references, case sets and scoring
  were written on the author's side with LLM agents (only E1's held-out set came from an agent barred from the
  checkers); the tamper cases may share the checkers' blind spots. The one attacker that answered
  in E5 was the model that wrote half of its targets; counts above 2^53 were not tested in E5.
- **Builds.** STAR is a self-built binary; a Linux build may differ in floating-point or thread-order details. The
  guests were built natively; reproducing their image IDs on another machine was not tested.

## 10. Related work (positioning, not novelty claims)

Zero-knowledge proofs for genomics: Icefish (Frolov, Shih, Patro, Miers; IACR ePrint 2026/463) [19] certifies alignment
thresholds and a Lasso GWAS fit check with the coefficients supplied as advice, under a threat model that assumes
authenticated sequences. Optimisation certificates in zero knowledge: proofs of optimum vicinity (Tan et al., CCS
2025) [20] need strong convexity; Otti (USENIX Security 2022) [21] proves optimality of LP and SDP solutions by duality and gives
probabilistic optimality for SGD; zkStats-style statistics (the MPCStats/ZKStats project) [22] and FairZK (IEEE S&P 2025) [23]
prove statistics and fairness metrics. The dual of the mixture-proportion likelihood is classical outside zero
knowledge (Lindsay 1983; Koenker and Mizera 2014) [24, 25]; we did not find it used as a zkVM certificate with a
prover-supplied hint on a real quantifier's output. Duality gaps as certificates: Jaggi (ICML 2013) [26]. Certifying
algorithms: McConnell, Mehlhorn, Näher and Schweitzer (Computer Science Review, 2011) [27], whose certificate of LP optimality by duality is the classical,
non-zero-knowledge form of our bound. LLM-written zero-knowledge code and proof-system bugs: Xue et al. (ZK-Eval /
ZK-Coder, arXiv 2509.11708) [28]; the SNARK vulnerability SoK of Chaliasos et al. (USENIX Security 2024) [29]; Kolozyan, Sorger,
Hicks and Chaliasos on ZKP security tools (arXiv 2607.23752) [30]; and Trail of Bits' forging of better numbers in an
SP1-based proof through guest bugs (K. Ryan, blog post, 2026-04-17) [31] — a reminder that a receipt is only as good as its
guest. Proofs of model inference (zkLLM, CCS 2024) [32] are out of scope.

## 11. Artifacts

Deposited with this note: the pre-registrations with their hashes and the deviation logs; the checker specifications;
the guest and host sources with their freeze hashes, the toolchain versions and the build recipe; the image ID of every
receipt; the frame converters, with pairs of native-file and frame digests; the tamper-case manifests with their hashes;
the run records (one JSON line per execution or proof, except in
`case3_yeast_chain/07_e7_yeast_chain/runs/tamper_c2_c7.jsonl`, where 7 of the 17 records each span three lines because
a guest's panic message was written into them with unescaped line breaks, so a strict JSON parser rejects those 7); the
succinct receipts (about 224 KB each); and the results files. Not deposited: sequencing reads and references (public at ENA and Ensembl; accessions and checksums are listed),
build directories and per-segment work files. Text CC BY 4.0; the author's code MIT; the compiled guests contain
third-party libraries under their own licences (the `Cargo.lock` files list them).

The package is `S1_artifacts_v1.0.zip`: 2,337 files and `MANIFEST.tsv`, which gives the size and SHA-256 of each and,
for a copied file, the SHA-256 of its source. Its top-level folders follow the experiments: `case1_sizefactors/` (the
pilot pre-registration, the size-factor specification and its 33 instances, the cost-anatomy guests and the D1
receipt), `case2_kallisto_em/` (the plan, the EM guests and host, the synthetic instances and claims, kallisto 0.52.0's
output for the real table with its converter, and four receipts), `case3_yeast_chain/` (the pre-registration, deviation
log and checker freeze hashes, the guest and host sources, the frame converter and the frames that carry no reads,
alignments or genome, with the digest list of all frames, the tamper-case manifests and their hashes, the run records
and eight receipts), `e1_llm_checkers/` (the writer prompts and responses, the extracted checkers, the fixed judging
harness, the 45 held-out instances, the six seeded defects and two receipts), `e5_hint_checkers/` (the two
specifications, the writer and attacker records, the case sets of 169 and 243 cases with their manifest, and the
scoring) and `common/` (toolchain installation logs, the proof queue scripts and the files named below). Within each
folder, files keep their path in the original experiment directory.

Fourteen compiled guest programs are deposited where the build wrote them; `common/GUEST_ELFS.tsv` lists each with its
SHA-256, the receipts it is meant to produce, and whether it matches a recorded freeze hash (eight do; for six none was
recorded). The guest of E1's claude_01 receipt was overwritten by a later build and is not deposited. The compiled
guests embed absolute paths, among them the builder's home directory, so a rebuild under another path is likely to give
a different image ID (not tested); the deposited binaries let a verifier compute the image ID without rebuilding. Their image IDs were not computed here.

Five files were written for the deposit on 2026-10-16 and are not records made at run time: `common/GUEST_ELFS.tsv` above, and the four below.
`common/IMAGE_IDS_20261016.tsv` lists the image ID of each of the fifteen succinct receipts. Fourteen are taken from the
run records; the D1 receipt's ID was not recorded, and is taken from the build output of its guest. On 2026-10-16 all
fifteen receipts verified against the listed IDs with `gc_zk_verify` (risc0-zkvm 3.0.6; `genomicschain_prov/zk_verifier`
in the GenomicsChain SkillSets repository). `common/NATIVE_FRAME_DIGESTS_20261016.tsv` gives the SHA-256 of each tool
output file and of each frame converted from it, computed from the files as they then sat. `common/BUILD.md` describes
how the guests and hosts were built and the receipts proved, reconstructed from the deposited scripts and logs.
`common/THIRD_PARTY_SOURCES.tsv` gives the SHA-256 of the kallisto, DESeq2, edgeR and R source files the checkers were
compared with, which are not redistributed.

Not recorded at run time and not reconstructed: freeze hashes of the Case 2 sources (the proofs' image IDs are their
only fixed point); a hash list of the five tampered Case 2 claims; a deviation log for the pilot; a hash of the final
form of E5's deviation log, whose last entry was added after its last recorded hash; and the command that cut the first
2 M read pairs of SRR1039508.

## 12. Re-proof under RISC Zero 3.1.0 (added in version 1.1)

### 12.1 Why

RISC Zero released version 3.1.0 on 2026-11-10 [33]. Its release notes list five fixed issues: four of soundness and
one of zero-knowledge. The first, a substitution of the claim of a Groth16 receipt, has two root causes: one in the
Groth16 wrapper and one in the recursion circuit, with which succinct receipts are also made. Security advisory
GHSA-g6qg-9j8p-7j87 (Critical, published 2026-11-11) covers this issue and names `risc0-zkvm` below 3.1.0,
`risc0-circuit-recursion` below 4.1.0 and `risc0-groth16` below 3.0.6 as affected [34]. The second is in the hash of the Groth16 wrapper. The other
two are in the rv32im circuit, which lies under every receipt kind: a trace could contain more
than one execution, which, the notes say, let a prover skip a guest's own input validation and obtain an accepted
receipt for an output no honest execution produces; and words a guest reads from the host were not range-checked. The
zero-knowledge issue weakened that property for succinct and Groth16 receipts and does not affect soundness. The notes
say that every receipt format (composite, succinct, Groth16 and on-chain) is affected by at least one of the issues,
that there is no workaround, that receipts made by earlier versions do not verify under 3.1.0, and that receipts one
relies on are to be made again.

The fifteen succinct receipts of this note (§§ 4–7 report thirteen of them, and § 11 lists all fifteen) were made
with 3.0.6. Whether a false succinct receipt can in fact be built
against the 3.0.6 verifier was neither tested nor read anywhere by the author; the vendor's statement is taken as
enough not to rely on those receipts as proofs. Confidentiality is not claimed in this note (§ 9), so the
zero-knowledge issue changes no claim made here.

### 12.2 What was fixed before the run

The fifteen computations were proved again under 3.1.0 with the same guest sources and the same inputs. The plan, its
predictions and its scoring were written down first (`PREREG.md`, SHA-256 `c23c8090…180a7eba`), with a list of the 37
files that decide the result — the queue and scoring scripts, the reference tables, the host and guest binaries and
the 3.0.6 records they are compared with (`PINS.sha256`, `47154f1c…4c6144e1`). Both hashes and the commit that holds
the files (`aff0b06`, branch `agent-run/20261114_085105` of the GenomicsChain SkillSets repository, which is not
public at the time of writing; the package holds the directory as committed, § 12.5) were recorded on the author's own
ledger, which is kept on his machine and is not published, on 2026-11-21 (block 120), before any input of this note
was executed or proved under 3.1.0; no external timestamp was made. The
queue checked the 37 files at each start and the scoring script checked them again when it scored.

Established before that record, and so not predictions:

- **Toolchain.** `risc0-zkvm` 3.1.0, `risc0-build` 3.0.7, `risc0-circuit-rv32im` and `risc0-circuit-recursion` 4.1.0,
  `risc0-zkp`, `risc0-binfmt` and `risc0-groth16` 3.0.6 — the versions the release notes list — and r0vm 3.1.0
  (SHA-256 `52651dc0…e3eae5fd`); guest Rust toolchain risc0 1.97.0, as in the 3.0.6 run; host Rust 1.99.1, where the
  3.0.6 run used 1.98.1.
- **Machine.** One Apple M5 Pro (18 cores, 48 GB); the 3.0.6 run used one Apple M2 Max (12 cores, 32 GB). Proving went
  through r0vm 3.1.0 with its default backend, which the queue does not record. The notes of the 3.0.6 run say CPU
  proving; no log of that run records the backend either, and r0vm 3.0.6 and 3.1.0 both link Apple's GPU library.
- **Sources.** 82 files were copied from the 3.0.6 experiment tree. 73 are byte-identical to their originals. The other
  nine are `Cargo.lock` files: the five guest lock files changed in seven RISC Zero entries only; the host lock files
  of E1 (`03_proofs/ws`) and of Case 1 (`04_explore/scale/prove_ws`) changed in eight, those seven and `risc0-build`
  3.0.6 → 3.0.7 (`DEVIATIONS.md` D2); the host lock files of Cases 2 and 3 also moved about fifty other host crates,
  which do not enter a guest binary (D1). The two E1 checkers were
  built in two workspaces, so neither guest binary overwrites the other (§ 11).
- **Image IDs.** All thirteen guests behind the fifteen receipts have a new image ID under 3.1.0
  (`IMAGE_IDS.tsv`, which lists the 3.0.6 and the 3.1.0 ID of each receipt).
- **The 3.0.6 receipts under 3.1.0.** The journal bytes of the fifteen 3.0.6 receipts were read with `risc0-zkvm`
  3.1.0 and kept as the baseline (`JOURNALS_3_0_6.jsonl`); the 3.1.0 verifier refused all fifteen receipts.

Four predictions were registered, 75 rows in all:

| | Prediction | Rows |
|---|---|---|
| H1 | the journal bytes of each 3.1.0 receipt equal those of the 3.0.6 receipt with the same label | 15 |
| H2 | each 3.1.0 receipt is succinct and verifies with `risc0-zkvm` 3.1.0 against its 3.1.0 image ID | 15 |
| H3 | every honest executor run of Cases 2 and 3 is accepted, and the journal fields the host prints equal the 3.0.6 record's | 22 |
| H4 | every tampered output of Case 3 gets the verdict of its manifest: 22 rejected, `c1_unsampled_moved` accepted | 23 |

Since every journal commits its inputs, by their digests or, for small claims, by their bytes (§ 2), H1 also fixes
the inputs. Cycle counts, segment counts, times
and receipt sizes were to be recorded and were not predicted. Not run again: the judging of E1 (20 checkers on 33 + 45
instances, six seeded defects), E5 (19 checkers, 169 and 243 cases, the attack), the synthetic bound table of Case 2
(66 rows) and the two cost anatomies. These are results of executing guests, not of proving, and the fixed issues concern
the proof system. The guest sources are unchanged, but the guests were rebuilt with the 3.1.0 crates, and these
results were not obtained again on the rebuilt guests.

The pre-registration and its two scripts went through three review passes on 2026-11-18 and 2026-11-19 by
language-model reviewer seats dispatched by the drafting tool and not independent of it — in the third pass Claude
Sonnet 5.5, Codex `gpt-6.2-astra`, Cursor `composer-2.5` and three persona roles. By the classification of the
session that ran the review, the passes raised 3, 1 and 0 new blocking findings; the reviewers themselves had marked
six, six and four distinct new findings as blocking (in the third pass, four by Codex and one by a persona role, the
same as one of Codex's), and the session classified the rest as not blocking; in the third pass four of the six
reviewers approved when the three persona roles are counted one by one, and two of four seats when they are counted
as one seat, as the first two passes counted them. The thirteen fixes made after the third pass were tested by the session that made them and were not
reviewed by the seats; the author accepted the pre-registration as it then stood on 2026-11-19.

### 12.3 Result

All 75 rows passed: 15 of 15 for H1, 15 of 15 for H2, 22 of 22 for H3 and 23 of 23 for H4. The scoring script
(`queue/compare.rb`), run on 2026-11-23, reported the run complete — every row a pass, the 37 pinned files unchanged,
and the output folder the registered one (`compare_results.json`, SHA-256 `828e8215…9f20b45c`).

What this shows for each of the fifteen: a succinct receipt made under 3.1.0, with the same journal as the 3.0.6
receipt, for the guest whose image ID `IMAGE_IDS.tsv` lists. That this guest is built from the 3.0.6 source rests on
the build record made before registration (§ 12.2), not on the run. The verdicts of Case 3 on its honest
and tampered outputs (§ 6) and of the four honest executor runs of Case 2 that the queue records (`S_k_gapcheck`,
`S_k_dualcheck_nu_t`, `M_k_dualcheck_nu_t` and `real_kallisto_dualcheck_nu_t`, `out/exec_case2.jsonl`) came out the
same under the 3.1.0 executor; the tampered claims of § 5 were not executed again. As registered, the E1 host was also
given `S2__lowmedian`, an invalid instance of the 33 pre-registered in § 4, which both E1 checkers had rejected on
2026-09-30; both rejected it again (`out/proofs/e1_codex_01/proofs.jsonl`, `out/proofs/e1_claude_01/proofs.jsonl`), a
recorded verdict that is not one of the 75 rows. Nothing in § 9 is lifted by the re-proof.

Recorded and not predicted: for all fifteen receipts the user cycles, the padded or total cycles, the number of
segments and the size of the succinct receipt equal those of the 3.0.6 run (compared with the 3.0.6 run records by the
drafting session on 2026-11-23). The fifteen receipts are 223,746 to 225,066 bytes and verified in 0.009 to 0.014 s on
the M5 Pro. The same session verified the fifteen with the repository's verifier `gc_zk_verify`, built on `risc0-zkvm`
3.1.0 on that day: 15 of 15 verified against their 3.1.0 image IDs, and none against their 3.0.6 image IDs. No
output file of that check was kept; the pre-flight falsifier of this version's second review round (main text §9.3)
repeated it on 2026-11-23 with the same result.

### 12.4 Time

The queue ran for 37.1 h in two sittings (32.3 h and 4.8 h). Between them the author stopped it for 5.2 h (the log
records a stop by a signal, not who sent it); the
pre-registered procedure allows a stop, and the last proof resumed from its checkpoint (594 of 914 segments had been
proved). That stop is the queue's only stop line; no step failed. The 3.0.6 run had one transient segment failure (§ 8);
none occurred here among the 2,435 segments proved segment by segment.

| Item | Receipts | Time under 3.1.0, M5 Pro | Time under 3.0.6, M2 Max |
|---|---|---|---|
| Case 3, the eight steps of the yeast chain | 8 | 22.8 h, summed per step | 44.5 h (Abstract) |
| Case 2, kallisto's real table | 1 | 13.3 h (11.1 h of proving, 2.1 h to lift and join) | 24.0 h (19.68 h, 4.29 h; § 5) |
| Case 2, three receipts on two synthetic instances (S: gap check and dual check; M: dual check) | 3 | 0.74 h | 1.39 h (run records) |
| Case 1, the D1 proof | 1 | 14.4 min (12.0 min of proving, 2.4 min of compression) | 28.0 min (23.1 min, 4.9 min; § 4) |
| E1, two checkers on `S1_odd__valid_exact` | 2 | 27 s (9.7 s and 9.1 s of proving) | 20.6 s and 22.6 s of proving (§ 4) |

The times in the third column are the queue's wall-clock times per item, from its start line to its end line, without
the 5.2 h of the stop for the one proof it interrupted (Case 2's real table); the
parts in brackets are from the proof records. Machine
and RISC Zero version changed together; so did the host compiler (Rust 1.98.1 in the 3.0.6 run, 1.99.1 here), and so
may have the proving backend (logged for neither run; the 3.0.6 run's notes say CPU proving) and the load on the
machine (not recorded). The difference between the two columns is assigned to none of them, and nothing here supports
a claim about other hardware (§ 9).

### 12.5 The 3.0.6 receipts, the deviations and the artifacts

The 3.0.6 receipts, their image IDs (`common/IMAGE_IDS_20261016.tsv`) and their run records stay in the package as
the record of the measurement of §§ 4–8. They are not to be relied on as proofs: a verifier built on `risc0-zkvm` 3.1.0
refuses them, and one built on `risc0-zkvm` 3.0.6 is covered by the advisory.

Departures from the 3.0.6 procedure are in `DEVIATIONS.md` (nine entries, all written before registration): the lock
files and the host compiler described in § 12.2; the two E1 workspaces, whose guest lock files start from the lock
resolved for each checker when it was judged and not from a fresh resolution; the lock files of the repository's own
test checkers, moved with host Rust 1.99.1; a check of the nine Case 2 inputs against
recorded digests before use, which the 3.0.6 run did not make; no automatic retry of a failed step; a probe guest
unrelated to this note for the rate estimate; and the move of the repository's own test receipts to after
registration, because they use an input of this note. No entry was added during or after the run.

The package of version 1.1, `S1_artifacts_v1.1.zip`, holds version 1.0's 2,337 files and its `MANIFEST.tsv`
unchanged, one new folder, `reproof_risc0_3_1_0/`, of 197 files (9.5 MB), `MANIFEST_reproof.tsv`, which lists the new
folder's files with sizes and SHA-256, and `README_v1.1.md` — 2,537 files in all. The new folder holds:
`registered/` (136 files: the re-proof directory as committed at `aff0b06` — the pre-registration, the pinned-file
list, the deviation log, the image-ID table, the 3.0.6 journal baseline, the copied sources and their hashes, the
queue and scoring scripts, the journal reader and the build logs); `guests/` (the thirteen compiled guests of the
re-proof, among them the 3.1.0 build of E1's claude_01 checker; the 3.0.6 guest of version 1.0's claude_01 receipt,
overwritten by a later build (§ 11), is still not deposited); `out/` (47 files: the fifteen succinct
receipts, the two composite receipts of E1, the proof and executor records, the queue's log, the scoring output and
the timing table of each segment-by-segment proof); and the record of the toolchain installation. A note at the top
level of the package, `README_v1.1.md`, says which receipts are not to be relied on as proofs. Not deposited:
the per-segment work files (about 1.1 GB) and the build directories. As in version 1.0, logs and compiled guests
contain absolute paths of the build machine, so a rebuild under another path is likely to give other image IDs (not
tested); the deposited guests let a verifier compute the image IDs without rebuilding.

## References

1. RISC Zero (2026). *risc0 — RISC Zero zkVM*, release v3.0.6 (17 July 2026); crates `risc0-zkvm` 3.0.6 and `risc0-r0vm` 3.0.6. Apache-2.0. https://github.com/risc0/risc0/releases/tag/v3.0.6 ; https://crates.io/crates/risc0-zkvm/3.0.6 (accessed 2026-10-16)
2. RISC Zero. *Cryptographic Security Model* (developer documentation, version 3.0). https://dev.risczero.com/api/3.0/security-model (accessed 2026-10-16 at the unversioned address https://dev.risczero.com/api/security-model, which then served version 3.0)
3. RISC Zero. *Recursive Proving* (developer documentation, zkVM Technical Reference, version 3.0). https://dev.risczero.com/api/3.0/recursion (accessed 2026-10-16 at the unversioned address https://dev.risczero.com/api/recursion, which then served version 3.0)
4. Love, M. I., Huber, W. & Anders, S. (2014). Moderated estimation of fold change and dispersion for RNA-seq data with DESeq2. *Genome Biology*, 15(12), 550. doi:10.1186/s13059-014-0550-8
5. Himes, B. E., Jiang, X., Wagner, P., et al. (2014). RNA-Seq transcriptome profiling identifies CRISPLD2 as a glucocorticoid responsive gene that modulates cytokine function in airway smooth muscle cells. *PLoS ONE*, 9(6), e99625. doi:10.1371/journal.pone.0099625
6. Love, M. *airway: RangedSummarizedExperiment for RNA-Seq in airway smooth muscle cells, by Himes et al PLoS One 2014* (Bioconductor experiment-data package). doi:10.18129/B9.bioc.airway. https://bioconductor.org/packages/airway/ (accessed 2026-10-16)
7. Bray, N. L., Pimentel, H., Melsted, P. & Pachter, L. (2016). Near-optimal probabilistic RNA-seq quantification. *Nature Biotechnology*, 34(5), 525–527. doi:10.1038/nbt.3519
8. Dyer, S. C., Austine-Orimoloye, O., Azov, A. G., et al. (2025). Ensembl 2025. *Nucleic Acids Research*, 53(D1), D948–D957. doi:10.1093/nar/gkae1071. Data from Ensembl release 116 (June 2026), https://jun2026.archive.ensembl.org , and from the GRCh37 archive (release 75, February 2014), https://grch37.ensembl.org (accessed 2026-10-16)
9. Varadhan, R. & Roland, C. (2008). Simple and globally convergent methods for accelerating the convergence of any EM algorithm. *Scandinavian Journal of Statistics*, 35(2), 335–353. doi:10.1111/j.1467-9469.2007.00585.x
10. Schurch, N. J., Schofield, P., Gierliński, M., et al. (2016). How many biological replicates are needed in an RNA-seq experiment and which differential expression tool should you use? *RNA*, 22(6), 839–851. doi:10.1261/rna.053959.115
11. Gierliński, M., Cole, C., Schofield, P., et al. (2015). Statistical models for RNA-seq data derived from a two-condition 48-replicate experiment. *Bioinformatics*, 31(22), 3625–3630. doi:10.1093/bioinformatics/btv425
12. European Nucleotide Archive. Study PRJEB5348 (ERP004763): *S. cerevisiae WT vs snf2 KO mutant RNA-seq data with 7 technical and 48 biological replicates (336 total) of each condition* (University of Dundee; first public 2015-02-19). https://www.ebi.ac.uk/ena/browser/view/PRJEB5348 (accessed 2026-10-16)
13. Dobin, A., Davis, C. A., Schlesinger, F., et al. (2013). STAR: ultrafast universal RNA-seq aligner. *Bioinformatics*, 29(1), 15–21. doi:10.1093/bioinformatics/bts635
14. Liao, Y., Smyth, G. K. & Shi, W. (2014). featureCounts: an efficient general purpose program for assigning sequence reads to genomic features. *Bioinformatics*, 30(7), 923–930. doi:10.1093/bioinformatics/btt656
15. Robinson, M. D., McCarthy, D. J. & Smyth, G. K. (2010). edgeR: a Bioconductor package for differential expression analysis of digital gene expression data. *Bioinformatics*, 26(1), 139–140. doi:10.1093/bioinformatics/btp616
16. Chen, Y., Chen, L., Lun, A. T. L., Baldoni, P. L. & Smyth, G. K. (2025). edgeR v4: powerful differential analysis of sequencing data with expanded functionality and improved support for small counts and larger datasets. *Nucleic Acids Research*, 53(2), gkaf018. doi:10.1093/nar/gkaf018
17. Robinson, M. D. & Oshlack, A. (2010). A scaling normalization method for differential expression analysis of RNA-seq data. *Genome Biology*, 11(3), R25. doi:10.1186/gb-2010-11-3-r25
18. Benjamini, Y. & Hochberg, Y. (1995). Controlling the false discovery rate: a practical and powerful approach to multiple testing. *Journal of the Royal Statistical Society Series B: Statistical Methodology*, 57(1), 289–300. doi:10.1111/j.2517-6161.1995.tb02031.x
19. Frolov, A., Shih, M., Patro, R. & Miers, I. (2026). Icefish: practical zk-SNARKs for verifiable genomics. Cryptology ePrint Archive, Paper 2026/463. https://eprint.iacr.org/2026/463 . Also in *Proceedings of the 35th USENIX Security Symposium (USENIX Security 26)*, 5869–5888. https://www.usenix.org/conference/usenixsecurity26/presentation/frolov
20. Tan, G., Gascón, A., Meiklejohn, S., Raykova, M., Wang, X. & Luo, N. (2025). Founding zero-knowledge proof of training on optimum vicinity. In *Proceedings of the 2025 ACM SIGSAC Conference on Computer and Communications Security (CCS '25)*, 1173–1187. doi:10.1145/3719027.3744862 (preprint: Cryptology ePrint Archive, Paper 2025/053, https://eprint.iacr.org/2025/053)
21. Angel, S., Blumberg, A. J., Ioannidis, E. & Woods, J. (2022). Efficient representation of numerical optimization problems for SNARKs. In *31st USENIX Security Symposium (USENIX Security 22)*, 4273–4290. https://www.usenix.org/conference/usenixsecurity22/presentation/angel (preprint: Cryptology ePrint Archive, Paper 2021/1436)
22. MPCStats. *ZKStats Library* (zk-stats-lib; GitHub repository, created 2023-09-11, last push 2024-09-15, archived). https://github.com/MPCStats/zk-stats-lib (accessed 2026-10-16)
23. Zhang, T., Dong, S., Kose, O. D., Shen, Y. & Zhang, Y. (2025). FairZK: a scalable system to prove machine learning fairness in zero-knowledge. In *2025 IEEE Symposium on Security and Privacy (SP)*, 3460–3478. doi:10.1109/SP61157.2025.00205 (preprint: arXiv:2505.07997)
24. Lindsay, B. G. (1983). The geometry of mixture likelihoods: a general theory. *The Annals of Statistics*, 11(1), 86–94. doi:10.1214/aos/1176346059
25. Koenker, R. & Mizera, I. (2014). Convex optimization, shape constraints, compound decisions, and empirical Bayes rules. *Journal of the American Statistical Association*, 109(506), 674–685. doi:10.1080/01621459.2013.869224
26. Jaggi, M. (2013). Revisiting Frank-Wolfe: projection-free sparse convex optimization. In *Proceedings of the 30th International Conference on Machine Learning*, PMLR 28(1), 427–435. https://proceedings.mlr.press/v28/jaggi13.html
27. McConnell, R. M., Mehlhorn, K., Näher, S. & Schweitzer, P. (2011). Certifying algorithms. *Computer Science Review*, 5(2), 119–161. doi:10.1016/j.cosrev.2010.09.009 (the certificate of LP optimality by duality: §8.2 of the authors' preprint)
28. Xue, Z., Ma, P., Wang, Z., Zhou, Y., Zhang, X., Wang, S. & Rahmel, J. (2025). From evaluation to enhancement: large language models for zero-knowledge proof code generation. arXiv:2509.11708 (v2, 31 January 2026). https://arxiv.org/abs/2509.11708
29. Chaliasos, S., Ernstberger, J., Theodore, D., Wong, D., Jahanara, M. & Livshits, B. (2024). SoK: what don't we know? Understanding security vulnerabilities in SNARKs. In *33rd USENIX Security Symposium (USENIX Security 24)*, 3855–3872. https://www.usenix.org/conference/usenixsecurity24/presentation/chaliasos (preprint: arXiv:2402.15293)
30. Kolozyan, A., Sorger, T., Hicks, A. & Chaliasos, S. (2026). ZKP security tools and verification: coverage, effectiveness, adoption, and challenges. arXiv:2607.23752. https://arxiv.org/abs/2607.23752
31. Ryan, K. (2026). *We beat Google's zero-knowledge proof of quantum cryptanalysis* (Trail of Bits Blog, 17 April 2026). https://blog.trailofbits.com/2026/04/17/we-beat-googles-zero-knowledge-proof-of-quantum-cryptanalysis/ (accessed 2026-10-16)
32. Sun, H., Li, J. & Zhang, H. (2024). zkLLM: zero knowledge proofs for large language models. In *Proceedings of the 2024 ACM SIGSAC Conference on Computer and Communications Security (CCS '24)*, 4405–4419. doi:10.1145/3658644.3670334 (preprint: arXiv:2404.16109)
33. RISC Zero (2026). *risc0 — RISC Zero zkVM*, release v3.1.0 (10 November 2026), release notes; crates `risc0-zkvm` 3.1.0 and `risc0-r0vm` 3.1.0. Apache-2.0. https://github.com/risc0/risc0/releases/tag/v3.1.0 (accessed 2026-11-23)
34. RISC Zero (2026). *Active RISC Zero Groth16 verifier accepts a chosen invalid ReceiptClaim via non-canonical IOP limb rebinding*. GitHub Security Advisory GHSA-g6qg-9j8p-7j87 (Critical; published 11 November 2026; affected: `risc0-zkvm` < 3.1.0, `risc0-circuit-recursion` < 4.1.0, `risc0-groth16` < 3.0.6). https://github.com/risc0/risc0/security/advisories/GHSA-g6qg-9j8p-7j87 (accessed 2026-11-23)

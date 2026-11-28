# PDF build for the Tiers preprint, version 1.1

This folder turns the Markdown of the preprint and its three supplements into PDFs, in one command, so that a late edit to the text (or the filling of `@@ZENODO_DOI@@` and `@@VERSION_DATE@@` at posting) is followed by a rebuild, not by hand work.

```
Markdown (read only)            this folder                         output (here)
preprint.md ─────────┐
supplementary_S1 ────┤                                                        ├─ supplementary_S1_zkvm.pdf
supplementary_S2 ────┼─ pandoc + manuscript.lua + manuscript.latex ─ xelatex ─┼─ preprint.pdf
supplementary_S3 ────┘                                                        ├─ supplementary_S2_survey.pdf
figures/*.svg ──────── rsvg-convert ─ build/figures/*.pdf ────────────────────┤─ supplementary_S3_medrxiv.pdf
                                                                              └─ build_info.json
```

| File | What it is |
|---|---|
| `build_pdf.rb` | the build: figures, then each document, then `build_info.json` |
| `manuscript.lua` | pandoc filter: title, metadata, table layout, code line breaks, figure paths |
| `manuscript.latex` | pandoc LaTeX template: page, fonts, line numbers, running head, footer |
| `build_info.json` | SHA-256 and size of every input and output, page counts, glyph and overflow counts, tool versions, font-file hashes |
| `build/` | intermediate `.tex`, `.log`, figure PDFs, a private fontconfig file — disposable |
| `check/` | page renders made for the layout check — disposable |

## Build

```sh
cd docs/zenodo/genomicschain_tiers_preprint_v1.1/pdf_build
ruby build_pdf.rb                 # all four PDFs
ruby build_pdf.rb preprint        # one document
```

Needs Ruby 3.x, pandoc (3.12.1 was used), TeX Live with `xelatex` (2026 was used) and `rsvg-convert` (2.63.4). The fonts come from TeX Live — Libertinus Serif for text, DejaVu Sans Mono for code, TeX Gyre Heros and DejaVu Sans for the text inside figures — so the build does not depend on the fonts installed on the machine. A build of all three takes under ten seconds.

The Markdown is never written. Rebuilding from the same inputs on the same machine gives byte-identical PDFs (checked twice on 2026-11-10): `SOURCE_DATE_EPOCH` is set for every tool, from the environment if given, otherwise from each input file's modification time. Setting it explicitly (`SOURCE_DATE_EPOCH=… ruby build_pdf.rb`) fixes the dates of all files to that value. Byte identity across machines has not been tested; it needs the same pandoc, TeX Live and font versions, which `build_info.json` records.

## The form, and why

bioRxiv has no template. The aim is the form a research manuscript usually has there, so that a later bioRxiv submission needs few changes.

| Choice | Setting |
|---|---|
| Page | US Letter (612 × 792 pt), single column, margins 1.15 in left (room for line numbers) and 1 in elsewhere |
| Body | Libertinus Serif 11 pt, line spacing 1.2, block paragraphs (no indent, space between) |
| First page | the title block exactly as written — title, the "GenomicsChain SkillSets" line, byline with ORCID, affiliation and e-mail, version and licence line, deposit handles, the italic note — then Abstract and Keywords; the main text starts on a new page |
| Line numbers | continuous, left margin, every line of running text (table rows and code lines are not numbered; landscape pages carry none, because the page footer sits in their left margin) |
| Running head | the title up to its first "?" (or ":"), for example "Does the code run as the paper says?" |
| Footer | "page X of Y" |
| Headings | the numbers written in the Markdown ("2.1 Tier 1 — …"); LaTeX numbers nothing. Levels: `##` section, `###` subsection, `####` subsubsection. They appear as PDF bookmarks |
| Figures | where the Markdown places them, scaled to the text width; the alt text ("Figure 1. Four tiers, one question each.") is the bold caption under the image, and the Markdown's italic legend paragraph follows as written; no second "Figure 1:" label is added |
| Tables | see below |
| Code | DejaVu Sans Mono; spans may break after `/ . _ - : , =` and inside long hashes, never with an added hyphen; blocks wrap long lines with a ↪ mark |
| References and appendices | in the Markdown's order (Appendices A–E, then References); reference numbers are those of the Markdown list; URLs, DOIs and links are active, in dark blue |
| PDF metadata | title, author ("Masaomi Hatakeyama", the first part of the byline), subject (the line under the title), keywords (the Keywords line); a supplement without a byline gets the main paper's author |

**Tables.** Each table's column widths are worked out from its cell text, and the table is set in the smallest change that fits:

```
fits at 11 pt as it is ───────────────────── as it is
fits at 10 pt ────────────────────────────── 10 pt
6 or more columns, much text per row ─────── landscape page, 9 pt   (Table 9, Table D2)
6 or more columns, otherwise ─────────────── 9 pt, cells wrap
otherwise ────────────────────────────────── 10 pt, cells wrap
```

Long tables break across pages and repeat their header row. A "**Table N. …**" paragraph directly above a table becomes the table's caption (text unchanged, no added label), so it cannot be left at the foot of a page without its table. An italic paragraph directly after a landscape table (the "*Not shown:* …" note of Table 9) stays on the landscape page.

## What the build changes in the text, and what it does not

Nothing is added, removed or reworded. The placeholders `@@ZENODO_DOI@@` and `@@VERSION_DATE@@` print as they are. The changes are typographic only:

- straight quotes become typographic quotes in running text (pandoc's smart typography); code keeps straight quotes;
- `--flag` spellings in running text (three in Supplementary S1: `--genomeSAindexNbases`, `--sjdbGTFfile`, `--sjdbOverhang`) are printed with two hyphens, not the en dash smart typography would make of them — only words the source spells with `--` are touched;
- `doi:10.…` text and bare `https://…` addresses become links; their visible text is unchanged;
- long words with `_ / = .` in running text (identifiers and paths written without backticks, such as `Saccharomyces_cerevisiae.R64-1-1.63.gtf`) may break after those characters, without a hyphen.

pandoc reads the Markdown with the extensions that could reinterpret this text switched off (citation syntax `@…`, raw HTML and TeX, `$` math, `^`/`~` super- and subscript, YAML blocks), so `@@ZENODO_DOI@@`, `$1` and `10^-6` print as written.

## Layout check of this draft (2026-11-10)

Built from `preprint.md` with SHA-256 `e791ce34…` (408,667 bytes; the exact hash of every input is in `build_info.json`).

| | preprint | S1 | S2 |
|---|---|---|---|
| Pages | 131 | 18 | 10 |
| Landscape pages | 4 (Table 9 with its note on three, Table D2 on one) | 0 | 0 |
| "Missing character" in the xelatex log | 0 | 0 | 0 |
| Overfull lines in the log | 0 | 0 | 0 |
| File size | 0.79 MB | 0.13 MB | 0.08 MB |

Pages rendered to PNG with `pdftoppm` and read: the title page and abstract, Table 1, Figures 1 and 5, the landscape pages of Table 9 and D2, the code blocks of Appendix B.1, the hash-carrying paragraphs of B.2, the 49-row table of B.8, Table D1, the References and the last page, and the title pages and tables of S1 and S2. No text crosses a margin; every glyph is present (★, →, ≥, ≤, ≈, ≠, −, κ, €, §, accented names). All fonts are embedded, none is Type 3. A word-by-word comparison of `pdftotext` output with pandoc's plain-text rendering of the Markdown found no missing text; the differences are the running heads and words split by end-of-line hyphenation. To repeat the visual check:

```sh
pdftoppm -f 1 -l 1 -r 80 -png -singlefile preprint.pdf check/p1     # any page
pdfinfo -f 1 -l 200 preprint.pdf | grep 'rot: *90'                 # landscape pages
grep -c 'Missing character' build/preprint.log
```

Seen in the Markdown, not a conversion problem, left as written: in Table D1 the cell of the row "Tier 1, human sign-off at the submit gate" ends mid-sentence — "…the rubric's human review is not enforced, while the operator's cryptographic signature is" (preprint.md line 1010).

## Left for bioRxiv

Marked "not verified" where this rests on memory, not on a check of bioRxiv's current pages.

- **The submission form asks for the metadata separately**: title, authors with affiliations, the corresponding author, the abstract as plain text, a subject category (Genomics or Bioinformatics), a licence choice and a competing-interest statement (not verified for the current form). The licence chosen there should match the "Text: CC BY 4.0" line.
- **Abstract length.** The abstract is 711 words, 4,184 characters as plain text. Whether bioRxiv's abstract field caps the length is not verified. A plain-text copy for the form: `awk '/^## Abstract/{f=1;next} /^\*\*Keywords/{f=0} f' ../preprint.md | pandoc -f markdown-citations-smart -t plain --wrap=none`.
- **File size.** The PDFs are under 1 MB each; bioRxiv's size limits (not verified) are far above that.
- **bioRxiv's own stamp.** bioRxiv adds a line with its DOI and licence to the top of each page (not verified for the current layout); check in the proof that it does not collide with the running head, and how it falls on the four landscape pages.
- **The title block names the Zenodo deposit as "this version".** For bioRxiv, the version line and deposit handles may need an author's decision; the pipeline prints whatever the Markdown says.
- **Supplements** are uploaded as separate files; the two supplement PDFs are built for that.
- **Funding and data-availability statements** are entered in the form if bioRxiv asks for them (not verified); the paper's own text is not changed by this build.

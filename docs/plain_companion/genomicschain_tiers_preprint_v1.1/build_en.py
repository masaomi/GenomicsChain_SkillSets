#!/usr/bin/env python3
"""Build the English plain-language companion (synced to version 1.1 of the paper, the posted text 19e36373…, 2026-11-28).

    python3 build_en.py         # writes figures_en/*.svg (15), then plain_en.html from plain_en.md

The English figures say the same as the Japanese figures that build.py draws, with English labels;
the drawing primitives, colours, CSS, front-matter reader and contents list are imported from build.py,
so the two builds stay in one style. build.py itself is unchanged by this script and still builds the
Japanese side (`python3 build.py`).

Requires python3 (standard library) and pandoc. Reads and writes only inside this folder.
"""
import html
import os
import re
import subprocess
import sys

sys.dont_write_bytecode = True  # do not leave __pycache__ in the folder
import build as B  # noqa: E402
from build import (NAVY, CYAN, ORANGE, GREY, LGREY, TINT, OTINT, PALE, WHITE, RUST, W,  # noqa: E402
                   tw, wrap, T, TL, ML, R, pill, arrow, line, svg, ttl, GRADE)

HERE = os.path.dirname(os.path.abspath(__file__))
FIGDIR = os.path.join(HERE, "figures_en")


def lines_h(s, size, maxw, weight=400, lh=1.4):
    return len(wrap(s, size, maxw, weight)) * size * lh


def para(x, y, s, size=12, color=NAVY, anchor="start", weight=400, maxw=760, lh=1.4):
    """Wrapped paragraph; returns (svg, height)."""
    return TL(x, y, s, size, color, anchor, weight, maxw, lh)


# ---------------------------------------------------------------- figure 1: the argument on one page

def fig01():
    t = "The paper's argument on one page"
    b = [ttl(t)]
    y = [44]

    def block(tag, text, col=NAVY, fill=TINT, size=13.5, weight=600):
        lines = []
        for p_ in text.split("\n"):
            lines += wrap(p_, size, W - 210, weight)
        h = max(44, len(lines) * size * 1.4 + 18)
        y0 = y[0]
        out = R(30, y0, W - 60, h, fill, col, 1.6, 10)
        p, _ = pill(30 + 18 + 42, y0 + h / 2, tag, 12, col)
        out += p
        ty = y0 + h / 2 - (len(lines) - 1) * size * 0.7 + size * 0.36
        out += "".join(T(150, ty + i * size * 1.4, ln, size, NAVY, "start", weight) for i, ln in enumerate(lines))
        y[0] = y0 + h
        return out

    def down():
        b.append(arrow(W / 2, y[0] + 2, W / 2, y[0] + 16))
        y[0] += 20

    b.append(block("Problem", "From a paper's self-reports alone, a reader cannot check whether its computation reproduces as the paper says"))
    down()
    b.append(block("Claim", "A tiered, mechanical record can show how far a computation can be reproduced and where the path breaks, in a form a third party can re-derive"))
    down()
    b.append(block("Tool", "Four tiers (1, 2, 2.5, 3) and signed records"))
    cols = [
        ("Application 1", "a fictional paper with planted defects",
         "○ The deterministic part was re-derived (19 of 19 at two commits of the checker)",
         "× That Tier 1 finds the planted defect has not been shown"),
        ("Application 2", "bioRxiv and medRxiv, 1,000 each, etc.",
         "○ The first step, the declaration, seldom holds (one reader's estimate, on bioRxiv: 5.7%)",
         "× The figures change with the reader (14.5% and 5.5% on the same 200 papers)"),
        ("Application 3", "this paper and the tool's computation",
         "○ It applied to its own text too (all 51 reads valid; 6 pre-posting reads by one reader)",
         "× 4 to 25 steps on the same text; the pre-posting result comes after fixes made for that reader"),
    ]
    cw, gap = 246, 11
    ytop = y[0] + 28
    ch = 0
    for head, sub, ok, ng in cols:
        h = 72 + lines_h(ok, 12.5, cw - 28, 600) + 12 + lines_h(ng, 12.5, cw - 28, 600) + 10
        ch = max(ch, h)
    for i, (head, sub, ok, ng) in enumerate(cols):
        x = 30 + i * (cw + gap)
        b.append(arrow(W / 2, y[0] + 2, x + cw / 2, ytop - 4, LGREY, 1.6))
        b.append(R(x, ytop, cw, ch, WHITE, NAVY, 1.6, 10))
        b.append(T(x + cw / 2, ytop + 24, head, 14, NAVY, "middle", 700))
        b.append(T(x + cw / 2, ytop + 44, sub, 11, GREY, "middle", 400))
        txt, h1 = TL(x + 14, ytop + 72, ok, 12.5, NAVY, "start", 600, cw - 28)
        b.append(txt)
        txt, _ = TL(x + 14, ytop + 72 + h1 + 12, ng, 12.5, ORANGE, "start", 600, cw - 28)
        b.append(txt)
        b.append(arrow(x + cw / 2, ytop + ch + 2, W / 2, ytop + ch + 26, LGREY, 1.6))
    y[0] = ytop + ch + 30
    b.append(block("Learned", "The tool runs, and what it reports can be seen. But all three are self-reported demonstrations, not an independent judgment", NAVY, TINT, 13))
    down()
    b.append(block("Not claimed", "No paper is called “reproducible”. The record keeper's signature is, today, only its own word.\n"
                   "Only Tier 1, and Tier 2 at one entrance linked from nowhere on the site, are hosted.\n"
                   "Tier 2.5 is not deployed", ORANGE, OTINT, 12.5))
    b.append(T(W / 2 - 12, y[0] + 24, "○ shown", 12, GREY, "end", 600))
    b.append(T(W / 2 + 12, y[0] + 24, "× not shown", 12, GREY, "start", 600))
    return svg(int(y[0] + 38), "".join(b), t)


# ---------------------------------------------------------------- figure 2: target declared before the run

def fig02():
    t = "The same mismatch, with and without a target declared first (an illustration)"
    b = [T(W / 2, 26, t, 15, NAVY, "middle", 700)]
    for k, side in enumerate(("Nothing declared before the run", "A target declared and dated before the run")):
        x0 = 20 + k * 400
        col = ORANGE if k == 0 else NAVY
        b.append(R(x0, 44, 380, 250, PALE if k == 0 else TINT, col, 1.8, 12))
        b.append(T(x0 + 190, 70, side, 14, col, "middle", 700))
        if k == 0:
            b.append(R(x0 + 12, 92, 150, 58, WHITE, NAVY, 1.4, 8) + ML(x0 + 87, 116, "Table T\n(the paper's table)", 12, NAVY, 600))
            b.append(R(x0 + 218, 92, 150, 58, WHITE, NAVY, 1.4, 8) + ML(x0 + 293, 116, "Table T′\n(the re-run's result)", 12, NAVY, 600))
            b.append(T(x0 + 190, 132, "≠", 34, ORANGE, "middle", 800))
            b.append(T(x0 + 293, 168, "the reader re-runs", 11, GREY))
            txt, _ = TL(x0 + 190, 200, "The paper's error? Your computer? An allowed difference?", 13, GREY, "middle", 600, 340)
            b.append(txt)
            p, _ = pill(x0 + 190, 264, "Cannot be decided", 14, ORANGE)
            b.append(p)
        else:
            b.append(R(x0 + 10, 92, 206, 58, WHITE, NAVY, 1.8, 8) + ML(x0 + 113, 116, "Target: fingerprint of table T\nexact match, dated", 11.5, NAVY, 700))
            b.append(R(x0 + 262, 92, 108, 58, WHITE, NAVY, 1.4, 8) + ML(x0 + 316, 116, "fingerprint\nof T′", 12, NAVY, 600))
            b.append(T(x0 + 239, 130, "=?", 24, NAVY, "middle", 800))
            b.append(T(x0 + 316, 168, "the reader re-runs", 11, GREY))
            txt, _ = TL(x0 + 190, 204, "Match or mismatch — the same answer whoever checks", 13.5, NAVY, "middle", 700, 300)
            b.append(txt)
            b.append(T(x0 + 190, 264, "(why it differs is not settled by this)", 12, GREY, "middle", 400))
    b.append(T(W / 2, 318, "Only one thing changed: the target was written down and dated before the run.", 13, GREY, "middle", 600))
    return svg(332, "".join(b), t)


# ---------------------------------------------------------------- figure 3: the path and the four tiers

def fig03():
    t = "The path from paper to result, and the four tiers"
    b = [ttl(t)]
    cols = [
        ("Paper's text", "Tier 1", "Does the text declare what a re-run needs?", "anyone (with the paper)",
         "no", [("hosted (free)", NAVY), ("a person's sign-off not yet enforced", GREY)]),
        ("Code's declarations", "Tier 2", "What does the code pin, and how firmly?", "anyone (with the repository)",
         "no", [("built", NAVY), ("hosted at one entrance", NAVY), ("reads five formats", GREY)]),
        ("Record of a past run", "Tier 2.5", "What did that run record, and how firmly?", "whoever ran the analysis",
         "no (the party that ran it did)", [("built", NAVY), ("not deployed", ORANGE)]),
        ("A new run", "Tier 3", "Does it run? Does it match a target declared in advance?", "whoever can obtain the input data",
         "yes", [("built", NAVY), ("exact match only", GREY), ("no record signed in production", ORANGE)]),
    ]
    cw, gap = 186, 18
    x0 = (W - (4 * cw + 3 * gap)) / 2
    b.append(T(x0 - 2, 62, "paper", 12, GREY, "start", 700))
    b.append(arrow(x0, 70, W - x0 - 4, 70, LGREY, 2.2))
    b.append(T(W - x0, 62, "result", 12, GREY, "end", 700))
    # state lines may wrap; compute the tallest column
    sh = 0
    for *_, st in cols:
        sh = max(sh, sum(lines_h("· " + s, 11.5, cw - 24, 600, 1.35) for s, _ in st))
    bh = 396 - 136 + sh + 14
    for i, (place, tier, q, who, run, st) in enumerate(cols):
        x = x0 + i * (cw + gap)
        cx = x + cw / 2
        b.append(R(x, 84, cw, 44, NAVY, NAVY, 0, 10) + T(cx, 111, place, 14, WHITE, "middle", 700))
        if i < 3:
            b.append(arrow(x + cw + 2, 106, x + cw + gap - 2, 106, NAVY, 2.0))
        b.append(R(x, 136, cw, bh, PALE, LGREY, 1.0, 10))
        p, _ = pill(cx, 158, tier, 13, CYAN)
        b.append(p)
        txt, _ = TL(cx, 190, q, 12.5, NAVY, "middle", 700, cw - 22)
        b.append(txt)
        b.append(T(x + 12, 262, "Who uses it", 11, GREY, "start", 700))
        txt, _ = TL(x + 12, 280, who, 12, NAVY, "start", 400, cw - 24)
        b.append(txt)
        b.append(T(x + 12, 322, "Runs code?", 11, GREY, "start", 700))
        txt, _ = TL(x + 12, 340, run, 12, ORANGE if run == "yes" else NAVY, "start", 600, cw - 24)
        b.append(txt)
        b.append(T(x + 12, 378, "State", 11, GREY, "start", 700))
        yy = 396
        for s, c in st:
            txt, h = TL(x + 12, yy, "· " + s, 11.5, c, "start", 600 if c != GREY else 400, cw - 24, 1.35)
            b.append(txt)
            yy += h
    yb = 136 + bh + 24
    b.append(T(W / 2, yb, "The second question (does it run as the paper says?) can fail at any of these four places.", 12.5, NAVY, "middle", 600))
    b.append(T(W / 2, yb + 20, "When a check fails, the four records together show where the path broke.", 12.5, NAVY, "middle", 600))
    b.append(T(W / 2, yb + 42, "Even a record from every tier does not make a paper reproducible, or its result correct.", 12, ORANGE, "middle", 600))
    return svg(int(yb + 58), "".join(b), t)


# ---------------------------------------------------------------- figure 4: (223 + 553) ÷ 2 = 388

def fig04():
    t = "One computation, recorded with and without fingerprints (the paper's example)"
    b = [ttl(t)]
    b.append(R(150, 42, 520, 34, TINT, CYAN, 1.4, 17))
    b.append(T(410, 64, "Step 1: 223 + 553 = 776   →   Step 2: 776 ÷ 2 = 388", 14, NAVY, "middle", 700))
    xa, xb = 330, 460
    b.append(T((xa + xb) / 2, 94, "only this changed →", 11, ORANGE, "middle", 600))
    b.append(ML(xa, 112, "All fingerprints\ncollected", 13, NAVY, 700, 1.3))
    b.append(ML(xb, 112, "No fingerprints\ncollected", 13, ORANGE, 700, 1.3))
    rows = [
        ("Workflow (the script)", "immutable", "floating", "no fingerprint of the script, no commit"),
        ("Runtime", "immutable", "versioned", "the version names are still there"),
        ("Environment (tools used)", "immutable", "versioned", "the version names are still there"),
        ("Inputs", "immutable", "local_path", "the plan names them only by a relative location"),
    ]
    y = 140
    for i, (name, ga, gb, why) in enumerate(rows):
        if i % 2 == 0:
            b.append(R(24, y, W - 48, 44, PALE, PALE, 0, 8))
        b.append(T(40, y + 27, name, 13, NAVY, "start", 600))
        p, _ = pill(xa, y + 22, ga, 12, GRADE[ga], WHITE, 12, 700, True)
        b.append(p)
        p, w = pill(xb, y + 22, gb, 12, GRADE[gb], WHITE, 12, 700, True)
        b.append(p)
        b.append(T(xb + 58, y + 26, why, 11, GREY, "start", 400))
        y += 48
    b.append(R(24, y + 6, W - 48, 50, WHITE, NAVY, 1.8, 10))
    b.append(T(40, y + 37, "Overall = the weakest part", 13.5, NAVY, "start", 800))
    p, _ = pill(xa, y + 31, "immutable", 12.5, NAVY, WHITE, 12, 700, True)
    b.append(p)
    p, _ = pill(xb, y + 31, "local_path", 12.5, RUST, WHITE, 12, 700, True)
    b.append(p)
    b.append(T(W / 2, y + 82, "Same plan, same steps. The record says “this bundle had this digest at this time” and “the grade is N”,", 12, GREY, "middle", 600))
    b.append(T(W / 2, y + 100, "not “this can be rebuilt”.", 12, GREY, "middle", 600))
    return svg(int(y + 116), "".join(b), t)


# ---------------------------------------------------------------- figure 5: what Tier 3's records show about time

def fig05():
    t = "What Tier 3's records show about time, and what they do not"
    b = [ttl(t)]
    b.append(R(20, 44, W - 40, 166, PALE, LGREY, 1.0, 12))
    b.append(T(36, 68, "Today's record (version 0.3)", 14, NAVY, "start", 700))
    b.append(arrow(60, 120, W - 50, 120, LGREY, 2.0))
    b.append(T(W - 50, 140, "time", 11, GREY, "end", 400))
    b.append(R(150, 96, 170, 48, WHITE, NAVY, 1.4, 8) + T(235, 125, "Run the job", 13, NAVY, "middle", 700))
    b.append(R(430, 92, 260, 56, WHITE, NAVY, 1.8, 8)
             + ML(560, 115, "Submit and sign\n(the target is first signed here)", 12.5, NAVY, 700))
    b.append(T(W / 2, 176, "Whether the target came before the run cannot be told from the record", 12, ORANGE, "middle", 600))
    b.append(T(W / 2, 194, "(for a target the paper declared, the paper's date shows the order)", 12, ORANGE, "middle", 600))
    y = 230
    b.append(R(20, y, W - 40, 262, TINT, NAVY, 1.4, 12))
    b.append(T(36, y + 24, "Design v0.1 (built at commit 290ccc4; in no application, and not deployed)", 13.5, NAVY, "start", 700))
    b.append(R(60, y + 44, W - 120, 40, WHITE, ORANGE, 1.4, 8, "6 4"))
    b.append(T(W / 2, y + 69, "Building the environment and running the job — when, appears in neither record", 12.5, ORANGE, "middle", 700))
    b.append(arrow(40, y + 132, W - 40, y + 132, LGREY, 2.0))
    b.append(T(W - 40, y + 152, "time", 11, GREY, "end", 400))
    b.append(R(66, y + 100, 300, 62, WHITE, NAVY, 1.8, 8)
             + ML(216, y + 122, "T_d  declaration recorded\n(binds targets, comparator, tolerance)", 12.5, NAVY, 700))
    b.append(R(454, y + 100, 300, 62, WHITE, NAVY, 1.8, 8)
             + ML(604, y + 122, "T_a  attestation recorded\n(the attempts the executor lists, and m of n matched)", 12.5, NAVY, 700))
    b.append(T(W / 2, y + 192, "Shows: T_d comes before T_a — and the executor's own statements.", 13, NAVY, "middle", 700))
    b.append(T(W / 2, y + 216, "Does not show: when it was built, or when it was run.", 12, ORANGE, "middle", 600))
    b.append(T(W / 2, y + 236, "The declaration fixes the target before the attestation, but not before the run.", 12, ORANGE, "middle", 600))
    return svg(y + 278, "".join(b), t)


# ---------------------------------------------------------------- figure 6: the record keeper's key

def fig06():
    t = "When a third party checks a Tier-2.5 record — today, and after the key is published"
    b = [T(W / 2, 26, t, 15, NAVY, "middle", 700)]
    rows = [
        ("Recompute the bundle's fingerprint", "checked", "checked"),
        ("Re-derive the grades and counts (same rule version)", "checked", "checked"),
        ("The submitter's signature (key obtained separately)", "checked", "checked"),
        ("The record keeper's signature", "the keeper's own word", "checked"),
        ("The list of what was not checked", "listed as sentences", "listed as sentences"),
    ]
    xa, xb = 530, 700
    b.append(T(xa, 56, "Today", 14, ORANGE, "middle", 700))
    b.append(ML(xa, 72, "(the keeper's public key\nis not published)", 10.5, GREY, 400, 1.3))
    b.append(T(xb, 56, "After the key is published", 14, NAVY, "middle", 700))
    b.append(ML(xb, 72, "(as decided: the same key\nin three places)", 10.5, GREY, 400, 1.3))
    y = 104
    for i, (what, a, c) in enumerate(rows):
        hi = (i == 3)
        b.append(R(24, y, W - 48, 42, OTINT if hi else (PALE if i % 2 == 0 else WHITE), ORANGE if hi else PALE, 1.4 if hi else 0, 8))
        b.append(T(40, y + 26, what, 13, NAVY, "start", 700 if hi else 500))
        for x, s in ((xa, a), (xb, c)):
            col = NAVY if s == "checked" else (ORANGE if s == "the keeper's own word" else GREY)
            p, _ = pill(x, y + 21, s, 12, col)
            b.append(p)
        y += 46
    b.append(T(W / 2, y + 20, "Only the row of the record keeper's signature differs. The three places: a fixed address, a public archive and git;", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, y + 37, "copies that differ would show.", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, y + 60, "A limit that stays after publishing: no party independent of the record keeper holds a commitment to the whole ledger.", 11, ORANGE, "middle", 600))
    b.append(T(W / 2, y + 77, "A revocation stays the record keeper's own word, even with the key.", 11, ORANGE, "middle", 600))
    return svg(int(y + 92), "".join(b), t)


# ---------------------------------------------------------------- figure 7: the self-check at two checker commits

def fig07():
    t = "The self-check at two commits of the checker (a self-reported demonstration on the fictional subject)"
    b = [T(W / 2, 26, t, 14, NAVY, "middle", 700)]
    steps = ["① Write down and freeze\nthe expected results", "② Stamp their fingerprint\ninto Bitcoin", "③ Count only runs started\nafter the stamp was complete"]
    b.append(T(W / 2, 50, "For each commit (549accc and 8091516), before running that checker on the subject", 11.5, GREY, "middle", 600))
    sw_, gap = 250, 14
    for i, s in enumerate(steps):
        x = 20 + i * (sw_ + gap)
        b.append(R(x, 60, sw_, 50, TINT, NAVY, 1.4, 10))
        b.append(ML(x + sw_ / 2, 81, s, 12.5, NAVY, 700))
        if i < 2:
            b.append(arrow(x + sw_ + 1, 83, x + sw_ + gap - 1, 83, NAVY, 2.0))
    who = [("Checker installed from the repository", "(the author's macOS)"),
           ("Checker rebuilt from the same source", "(Codex: a fresh Linux box, the official Ruby 3.4.10;\ngem versions named in the instructions)")]
    for k, (w_, sub) in enumerate(who):
        y = 132 + k * 88
        b.append(R(24, y, 312, 66, WHITE, NAVY, 1.6, 10))
        b.append(T(180, y + 26, w_, 13, NAVY, "middle", 700))
        b.append(ML(180, y + 44, sub, 10.5, GREY, 400))
        b.append(arrow(338, y + 33, 404, y + 33))
        b.append(R(408, y + 6, 130, 54, PALE, NAVY, 1.2, 8) + ML(473, y + 28, "Verdict table\n19 rows", 12.5, NAVY, 600))
        b.append(arrow(540, y + 33, 600, 202 + (k * 2 - 1) * 12))
    b.append(R(604, 162, 196, 80, NAVY, NAVY, 0, 10) + ML(702, 190, "19 of 19 matched\nat both commits", 13.5, WHITE, 700))
    b.append(T(702, 262, "row by row, comparison", 10.5, GREY))
    b.append(T(702, 277, "bodies compared", 10.5, GREY))
    notes = [
        ("The rebuild is independent in builder, operating system and Ruby distribution — not of the author (the author wrote the instructions).", NAVY, 600),
        ("It shows only this input and these fields. One author, one model family. A defect in the source goes into both checkers.", GREY, 600),
        ("The stamp shows that the expectations existed by a certain time. That the counted runs started after it relies on the author's run records.", GREY, 400),
    ]
    yy = 322
    for s, c, wt in notes:
        txt, h = TL(W / 2, yy, s, 11.5, c, "middle", wt, 760, 1.35)
        b.append(txt)
        yy += h + 4
    return svg(int(yy + 8), "".join(b), t)


# ---------------------------------------------------------------- figure 8: where the reference release was written

def fig08():
    t = "Where in the text the reference release (release 3) was written"
    b = [ttl(t)]
    rows = [
        ("Abstract", True, "“SynthRef release 3”", "●", "●", "○"),
        ("Introduction", False, "“SynthRef release 3”", "●", "●", "○"),
        ("Methods body (3 places)", True, "“SynthRef release 3”", "●", "○", "○"),
        ("Results", False, "“SynthRef release 3”", "●", "●", "○"),
        ("Data and code availability", True, "“SynthRef release 3”", "●", "●", "○"),
        ("File names cited (2 places)", True, "synthetic_SynthRef_r3.…", "●", "●", "○"),
        ("Methods phrase (1 place)", True, "“with the same release”", "●", "●", "○"),
    ]
    xs = [580, 665, 750]
    for x, h, sub in zip(xs, ("V0", "V1", "V1b"), ("control", "removed from\nMethods body", "removed from\nwhole text")):
        b.append(T(x, 56, h, 15, NAVY, "middle", 800))
        b.append(ML(x, 72, sub, 10, GREY, 400, 1.25))
    b.append(T(258, 80, "told to read", 10, CYAN, "middle", 600))
    y = 92
    for i, (place, told, what, *marks) in enumerate(rows):
        b.append(R(24, y, W - 48, 36, PALE if i % 2 == 0 else WHITE, PALE, 0, 6))
        b.append(T(40, y + 23, place, 13, NAVY, "start", 600))
        if told:
            b.append(T(258, y + 24, "◆", 14, CYAN, "middle", 700))
        b.append(T(300, y + 23, what, 12, GREY, "start", 400, mono=what.startswith("synthetic")))
        for x, m in zip(xs, marks):
            b.append(T(x, y + 25, m, 18, NAVY if m == "●" else ORANGE, "middle", 700))
        y += 38
    b.append(T(40, y + 22, "● the release can be read", 11.5, GREY, "start", 600))
    b.append(T(250, y + 22, "○ the release was removed", 11.5, GREY, "start", 600))
    b.append(T(40, y + 40, "◆ in a section Tier 1's instructions have the reader read (abstract, Methods, data and code availability)", 11.5, GREY, "start", 600))
    box = [
        ("V1: the release stayed in 6 other places, some of them in sections the reader is told to read → no reading of V1 tests detection", NAVY, 600, 11.5),
        ("V1b: the release is nowhere → a form that can test whether what is not written is noticed. The result is in section 5.3", NAVY, 600, 11.5),
        ("Unchanged even in V1b: the tools' versions, the version marker of the transcript identifiers (SYNT0001.1), and the statement that the reference is in the repository and can be regenerated", GREY, 400, 11),
    ]
    bh = sum(lines_h(s, sz, W - 96, wt, 1.35) for s, _, wt, sz in box) + 8 * len(box) + 14
    b.append(R(24, y + 54, W - 48, bh, OTINT, ORANGE, 1.2, 10))
    yy = y + 76
    for s, c, wt, sz in box:
        txt, h = TL(40, yy, s, sz, c, "start", wt, W - 96, 1.35)
        b.append(txt)
        yy += h + 8
    return svg(int(y + 54 + bh + 14), "".join(b), t)


# ---------------------------------------------------------------- figure 9: what Tier 1 can do and may miss

def fig09():
    t = "What Tier 1 can do, and what it may miss"
    b = [ttl(t)]
    cols = [
        ("What it can do", NAVY, TINT, [
            ("Pick up, step by step, what is written",
             "E.g. on the fictional papers V0 and V1, all 72 reads by the three Claude models counted 6 steps and judged every one RI"),
            ("Show, across many papers, where the path breaks",
             "E.g. by the estimate of one reader of 1,000 bioRxiv preprints, 5.7% of the 1,301 works the two periods cover declared their environment well enough for the code check (60 of the 1,000 read); versions were the axis that most often held a step back"),
        ]),
        ("What it may miss", ORANGE, OTINT, [
            ("What is written nowhere",
             "E.g. V1b, with the release removed, was read 3 times, and none of the 3 reports said that the release is not stated"),
            ("Whether what is written is true, or runs",
             "E.g. if the text says there is a lockfile, Tier 2 looks at whether it is really there, and Tier 3 at whether it runs"),
            ("Different readers pick up different things",
             "E.g. when 17 readers read this paper's own text, the step count ranged from 4 to 25"),
        ]),
    ]
    cw, top, inner = 380, 46, 348

    def height(items):
        h = 58
        for head, ex in items:
            h += len(wrap(head, 13, inner, 700)) * 13 * 1.4 + 4
            h += len(wrap(ex, 11.5, inner)) * 11.5 * 1.4 + 14
        return h - 6

    H = max(height(c[3]) for c in cols)
    for i, (name, color, tint, items) in enumerate(cols):
        x = 20 + i * (cw + 20)
        b.append(R(x, top, cw, H, tint, color, 1.6, 12))
        b.append(T(x + 16, top + 28, name, 15, color, "start", 800))
        y = top + 58
        for head, ex in items:
            txt, th = TL(x + 16, y, head, 13, NAVY, "start", 700, inner)
            b.append(txt)
            y += th + 4
            txt, th = TL(x + 16, y, ex, 11.5, GREY, "start", 400, inner)
            b.append(txt)
            y += th + 14
    b.append(T(W / 2, top + H + 26, "Every number is from a self-reported demonstration or is one reader's estimate.", 12, GREY, "middle", 600))
    return svg(int(top + H + 42), "".join(b), t)


# ---------------------------------------------------------------- figure 10: 60 of 1,000, and the reader

def fig10():
    t = "60 of the 1,000 bioRxiv papers; the same 200 papers by two readers"
    b = [ttl(t)]
    cell, g, cols = 8, 1.2, 50
    x0, y0 = 22, 46
    for k in range(1000):
        r, c = divmod(k, cols)
        b.append(f'<rect x="{x0 + c * (cell + g):.1f}" y="{y0 + r * (cell + g):.1f}" width="{cell}" height="{cell}" rx="1.5" '
                 f'fill="{ORANGE if k < 60 else "#d5dbe3"}"/>')
    lw = cols * (cell + g)
    cx = x0 + lw / 2
    yb = y0 + 20 * (cell + g) + 24
    b.append(T(cx, yb, "60 of the 1,000 bioRxiv papers declared their environment", 13, ORANGE, "middle", 700))
    b.append(T(cx, yb + 19, "strongly enough to go on to the code check", 13, ORANGE, "middle", 700))
    b.append(T(cx, yb + 42, "(43 of 628 in Q4 = 6.8%; 17 of 372 in Q3 = 4.6%)", 11.5, NAVY, "middle", 400))
    b.append(T(cx, yb + 62, "Estimate for the 1,301 works the two strata cover: 5.7%", 12.5, NAVY, "middle", 700))
    b.append(T(cx, yb + 80, "(strata shares weighted by stratum size; not 60 ÷ 1,000)", 11, NAVY, "middle", 400))
    b.append(T(cx, yb + 98, "(95% interval 5.1–6.5%; only the spread from drawing Q3)", 11, NAVY, "middle", 400))
    b.append(T(cx, yb + 118, "Reader: claude-opus-5-5, effort xhigh; unsigned drafts", 11, GREY, "middle", 400))
    rx = 486
    b.append(T(rx, 62, "Read as ready for the code check", 13, NAVY, "start", 700))
    b.append(T(rx, 80, "(the same 200 papers)", 12, NAVY, "start", 400))
    scale = 260 / 200 * 1.6
    for i, (lab, model, n, col) in enumerate((("July reader", "claude-opus-4-6", 29, GREY), ("This reader", "claude-opus-5-5", 11, NAVY))):
        y = 112 + i * 92
        b.append(T(rx, y, lab, 13, col, "start", 700))
        b.append(T(rx + 92, y, model, 11.5, GREY, "start", 400, mono=True))
        b.append(R(rx, y + 12, n * scale, 30, col, col, 0, 5))
        b.append(T(rx + n * scale + 10, y + 33, f"{n} of 200 ({n / 2:.1f}%)", 13.5, col, "start", 700))
    b.append(T(rx, 306, "The two readers differ not only in model but in", 11.5, NAVY, "start", 400))
    b.append(T(rx, 324, "set-up, so the change cannot be put down to the", 11.5, NAVY, "start", 400))
    b.append(T(rx, 342, "model alone. With no right answer to compare", 11.5, NAVY, "start", 400))
    b.append(T(rx, 360, "with, neither reading is called correct.", 11.5, NAVY, "start", 400))
    return svg(int(yb + 134), "".join(b), t)


# ---------------------------------------------------------------- figure 11: the lock and the re-run

def fig11():
    t = "The version the lockfile pointed to, the versions the runs loaded — and the re-run"
    b = [T(W / 2, 26, t, 15, NAVY, "middle", 700)]
    b.append(R(20, 42, W - 40, 128, PALE, LGREY, 1.0, 12))
    b.append(T(36, 66, "Until 2026-11-09", 14, ORANGE, "start", 700))
    b.append(R(40, 82, 240, 72, WHITE, ORANGE, 1.8, 10))
    b.append(ML(160, 108, "The version Gemfile.lock named\nkairos-chain 3.87.1", 13, NAVY, 700))
    b.append(T(310, 124, "≠", 28, ORANGE, "middle", 800))
    b.append(R(340, 82, 440, 72, WHITE, NAVY, 1.4, 10))
    b.append(T(560, 104, "The versions the recorded runs loaded", 13, NAVY, "middle", 700))
    xs = [400, 500, 600, 700]
    for x, v in zip(xs, ("3.88.0", "3.92.0", "3.95.0", "3.100.0")):
        p, _ = pill(x, 132, v, 12, CYAN, WHITE, 10, 700, True)
        b.append(p)
    b.append(arrow(W / 2, 172, W / 2, 192, NAVY, 2.0))
    b.append(T(W / 2 + 12, 187, "replaced (commit 38a6f2d)", 11, GREY, "start", 600))
    y = 196
    rows = [
        ("The 10 results, under this lock (no network)", "9 as recorded",
         "In 1 (the 290ccc4 test suites), 1 of the Tier-2.5 package's 394 tests failed; the cause is the machine's /bin/sh", NAVY),
        ("The same 10, under kairos-chain 3.100.0", "8 of 10",
         "The one that issues Tier-2.5 records stops too (a change from 3.97.0 on)", GREY),
        ("The 2 that need the fictional subject's container", "both as recorded",
         "The original image was not kept; it was rebuilt from the subject's own declarations", NAVY),
        ("Results produced by a language model", "not re-run",
         "Their counts can be checked from the records, but a new run need not give the same counts", ORANGE),
    ]
    rh = 52
    b.append(R(20, y, W - 40, 42 + len(rows) * (rh + 4) + 8, TINT, NAVY, 1.4, 12))
    b.append(T(36, y + 24, "From 2026-11-09: a lock that names kairos-chain 3.95.0 and gives each of the 20 gems a fingerprint", 13, NAVY, "start", 700))
    yy = y + 42
    for i, (what, res, note, col) in enumerate(rows):
        b.append(R(36, yy, W - 72, rh, WHITE if i % 2 == 0 else PALE, PALE, 0, 8))
        b.append(T(50, yy + 20, what, 12.5, NAVY, "start", 700))
        p, w = pill(W - 60 - (tw(res, 12, 700) + 20) / 2, yy + 18, res, 12, col)
        b.append(p)
        b.append(T(50, yy + 40, note, 11, GREY, "start", 400))
        yy += rh + 4
    yb = yy + 30
    b.append(T(W / 2, yb, "A re-run by scripts against the records, not Tier 3 (not everything was compared byte for byte,", 11.5, GREY, "middle", 600))
    b.append(T(W / 2, yb + 17, "and the targets were not fingerprinted beforehand).", 11.5, GREY, "middle", 600))
    return svg(int(yb + 32), "".join(b), t)


# ---------------------------------------------------------------- figure 12: the six pre-posting reads

def fig12():
    t = "Six pre-posting reads and what changed between them (self-reported demonstration; not registered)"
    b = [T(W / 2, 26, t, 13.5, NAVY, "middle", 700)]
    reads = [
        ("Read 1", "11-06", "pre-restructure draft", "14", "RI 7 · NI 7", "RI 7 · NI 7"),
        ("Read 2", "11-09", "restructured text", "13", "RI 7 · NI 6", "RI 6 · NI 7"),
        ("Read 3", "11-09", "", "13", "RI 10 · NI 2 · X 1", "RI 10 · NI 2 · X 1"),
        ("Read 4", "11-09", "", "15", "RI 12 · NI 3", "R★ 1 · RI 11 · NI 3"),
        ("Read 5", "11-10", "version 1.0 text", "11", "RI 8 · NI 3", "R★ 1 · RI 7 · NI 3"),
        ("Read 6", "11-20", "version 1.1 text", "12", "RI 8 · NI 4", "R★ 2 · RI 6 · NI 4"),
    ]
    bw, gap = 118, 14
    x0 = (W - (6 * bw + 5 * gap)) / 2
    yb, bh = 78, 150
    gx = [x0 + (i + 1) * (bw + gap) - gap / 2 for i in range(5)]
    for xx, lab, col, anc in ((gx[1], "stopping line set before read 3", NAVY, "middle"),
                              (gx[3], "line widened after read 4", ORANGE, "middle"),
                              (x0 + 6 * bw + 5 * gap + 6, "widened again after read 6", ORANGE, "end")):
        b.append(line(xx, 66, xx, yb + bh + 4, col, 1.6, "5 4"))
        b.append(T(xx + (8 if anc == "end" else 0), 58, lab, 11.5, col, anc, 700))
    for i, (n, d, sub, steps, s1, s2) in enumerate(reads):
        x = x0 + i * (bw + gap)
        last = (i == 5)
        fg = WHITE if last else NAVY
        b.append(R(x, yb, bw, bh, NAVY if last else WHITE, NAVY, 1.6, 10))
        b.append(T(x + bw / 2, yb + 22, n, 14, fg, "middle", 800))
        b.append(T(x + bw / 2, yb + 40, d, 11, WHITE if last else GREY, "middle", 600))
        if sub:
            b.append(T(x + bw / 2, yb + 56, sub, 9.5, WHITE if last else GREY, "middle", 400))
        b.append(T(x + 9, yb + 80, steps + " steps", 12, fg, "start", 700))
        b.append(T(x + 9, yb + 100, "stage 1", 10, WHITE if last else GREY, "start", 600))
        b.append(T(x + 9, yb + 114, s1, 9.5, fg, "start", 600))
        b.append(T(x + 9, yb + 130, "stage 2", 10, WHITE if last else GREY, "start", 600))
        b.append(T(x + 9, yb + 144, s2, 9.5, fg, "start", 600))
        if i < 5:
            b.append(arrow(x + bw + 1, yb + 20, x + bw + gap - 1, yb + 20, NAVY, 1.8))
    status = {2: ("line not met", ORANGE), 3: ("widened line\nmet", NAVY), 4: ("met", NAVY),
              5: ("not met at the time;\nmet when widened again", NAVY)}
    for i, (s_, c) in status.items():
        b.append(ML(x0 + i * (bw + gap) + bw / 2, yb + bh + 18, s_, 10.5 if i < 5 else 9.5, c, 700, 1.3))
    ty = yb + bh + 52
    changes = [
        ("1 → 2", "text only", "restructured; the V1b\ncount added", GREY),
        ("2 → 3", "repository and text", "records and scripts\ncommitted (App. B.8)", ORANGE),
        ("3 → 4", "repository and text", "lock replaced;\nthe re-run added", ORANGE),
        ("4 → 5", "text only", "corrections made", GREY),
        ("5 → 6", "text and repository", "text became v1.1;\nrepository moved on", CYAN),
    ]
    lw = 124
    for i, (k, what, det, col) in enumerate(changes):
        cx = gx[i]
        b.append(R(cx - lw / 2, ty, lw, 86, OTINT if col == ORANGE else (TINT if col == CYAN else PALE), col, 1.2, 8))
        b.append(T(cx, ty + 16, k, 11.5, col if col != GREY else NAVY, "middle", 800))
        b.append(T(cx, ty + 32, what, 10.5, col if col != GREY else NAVY, "middle", 700))
        b.append(ML(cx, ty + 52, det, 10, NAVY, 400, 1.35))
    by = ty + 102
    b.append(line(gx[1] - lw / 2, by, gx[2] + lw / 2, by, ORANGE, 1.6))
    b.append(line(gx[1] - lw / 2, by - 6, gx[1] - lw / 2, by, ORANGE, 1.6))
    b.append(line(gx[2] + lw / 2, by - 6, gx[2] + lw / 2, by, ORANGE, 1.6))
    b.append(T((gx[1] + gx[2]) / 2, by + 18, "the author fixed what the reports said was missing", 11.5, ORANGE, "middle", 700))
    b.append(T(W / 2, by + 48, "Stopping line: every step at least RI, except the survey statistics and the reading of the 28 repositories,", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 65, "whose data are withheld under the consent rule.", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 86, "After read 4, the Tier-3 step on the published pipeline was also accepted at NI (the line widened).", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 106, "After read 6, the steps of the new medRxiv reading were accepted for the same reason (widened again).", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 128, "Reader in all six: claude-opus-5-5 (xhigh, no tools); package genomicschain_tier1 0.2.4. Step numbers cannot be compared between reads.", 10.5, GREY, "middle", 400))
    b.append(T(W / 2, by + 145, "Of the two R★ at stage 2 in read 6, one has 1 point on the data axis and is not R★ under the rubric.", 10.5, GREY, "middle", 400))
    return svg(int(by + 160), "".join(b), t)


# ---------------------------------------------------------------- figure 13: the zkVM receipts proved again under 3.1.0

def fig13():
    t = "The zkVM receipts, made again with version 3.1.0 instead of 3.0.6"
    b = [ttl(t)]
    lx, ly, lw_, lh = 20, 48, 300, 250
    b.append(R(lx, ly, lw_, lh, PALE, GREY, 1.6, 12))
    b.append(T(lx + lw_ / 2, ly + 26, "Receipts made with 3.0.6", 14.5, NAVY, "middle", 800))
    b.append(T(lx + lw_ / 2, ly + 46, "measurements of Supplementary S1 §§1–11", 11, GREY, "middle", 600))
    b.append(T(lx + 18, ly + 80, "15 receipts", 13, NAVY, "start", 700))
    b.append(ML(lx + 18, ly + 100, "eight steps of a yeast RNA-seq analysis,\nkallisto's results and others", 11, GREY, 400, 1.4, "start"))
    b.append(R(lx + 12, ly + 140, lw_ - 24, 50, OTINT, ORANGE, 1.4, 8))
    b.append(T(lx + 24, ly + 160, "2026-11-11: “critical” security advisory", 11, ORANGE, "start", 700))
    b.append(T(lx + 24, ly + 179, "every receipt format is affected", 11, NAVY, "start", 400))
    b.append(T(lx + 18, ly + 214, "→ not relied on as proofs in the paper", 11.5, ORANGE, "start", 700))
    b.append(T(lx + 18, ly + 234, "(kept as records of measurement)", 11, GREY, "start", 400))
    b.append(arrow(lx + lw_ + 6, ly + 120, 492, ly + 120, NAVY, 2.4))
    b.append(ML((lx + lw_ + 492) / 2, ly + 70, "same source,\nsame inputs,\nproved again", 12, NAVY, 700, 1.35))
    b.append(ML((lx + lw_ + 492) / 2, ly + 150, "predictions and\nscoring registered\nfirst (block 120)", 10.5, GREY, 400, 1.35))
    rx, rw = 496, 304
    b.append(R(rx, ly, rw, lh, TINT, NAVY, 1.8, 12))
    b.append(T(rx + rw / 2, ly + 26, "Receipts made again with 3.1.0", 14.5, NAVY, "middle", 800))
    b.append(T(rx + rw / 2, ly + 46, "2026-11-21 to 23, one Apple M5 Pro", 11, GREY, "middle", 600))
    rows = [("writes the same values as 3.0.6", 15), ("verifies under 3.1.0", 15),
            ("honest runs are accepted", 22), ("same verdicts on tampering as before", 23)]
    for i, (lab, n) in enumerate(rows):
        y = ly + 74 + i * 34
        b.append(T(rx + 16, y + 4, lab, 11.5, NAVY, "start", 600))
        b.append(R(rx + 16, y + 10, rw - 110, 8, NAVY, NAVY, 0, 3))
        b.append(T(rx + rw - 16, y + 18, f"{n} / {n}", 12.5, NAVY, "end", 800))
    p_, _ = pill(rx + rw / 2, ly + lh - 26, "all 75 registered rows passed", 12.5, NAVY)
    b.append(p_)
    vy = ly + lh + 22
    b.append(T(30, vy + 4, "The verifier the record keeper uses", 12.5, NAVY, "start", 800))
    steps = [("commits 8091516 and 290ccc4", "pinned to 3.0.6; under the advisory,\nnot to be put into production", ORANGE, OTINT),
             ("2026-11-23", "moved to 3.1.0 on a branch\nnot yet published", NAVY, PALE),
             ("records from the 3.1.0 verifier", "none yet", ORANGE, OTINT)]
    sw_, sg = 240, 20
    sx0 = (W - (3 * sw_ + 2 * sg)) / 2
    for i, (h, d, col, fill) in enumerate(steps):
        x = sx0 + i * (sw_ + sg)
        b.append(R(x, vy + 16, sw_, 64, fill, col, 1.3, 8))
        b.append(T(x + sw_ / 2, vy + 34, h, 11.5, col, "middle", 700))
        b.append(ML(x + sw_ / 2, vy + 52, d, 10.5, NAVY, 400, 1.35))
        if i < 2:
            b.append(arrow(x + sw_ + 2, vy + 48, x + sw_ + sg - 2, vy + 48, NAVY, 1.6))
    fy = vy + 104
    b.append(T(W / 2, fy, "The time (22.8 h for eight proofs, against 44.5 h under 3.0.6) is put down to no one cause: the machine, the version and more changed together.", 10.5, GREY, "middle", 400))
    b.append(T(W / 2, fy + 18, "Of the results run without a proof, the checker judging, the attack on them, the synthetic bound table and the cost breakdowns were not run again.", 10.5, GREY, "middle", 400))
    return svg(int(fy + 32), "".join(b), t)


# ---------------------------------------------------------------- figure 14: medRxiv beside bioRxiv (Table 8)

BIO, MED = B.BIO, B.MED


def fig14():
    t = "The medRxiv reading set beside the bioRxiv reading (the paper's percentages, Table 8)"
    b = [T(W / 2, 26, t, 15, NAVY, "middle", 700)]
    ly = 50
    b.append(R(150, ly - 9, 14, 10, BIO, BIO, 0, 2) + T(170, ly, "bioRxiv (two strata combined)", 12, NAVY, "start", 600))
    b.append(R(430, ly - 9, 14, 10, MED, MED, 0, 2) + T(450, ly, "medRxiv 2025 (1,000 papers)", 12, NAVY, "start", 600))
    rows = [("No pinning stated", 6.9, 15.7),
            ("Floating versions", 15.8, 24.6),
            ("Exact tool versions named,\nenvironment not closed", 71.6, 56.6),
            ("Dated release snapshot", 0.1, 0.1),
            ("Lockfile or conda environment claimed", 4.4, 2.8),
            ("Container claimed", 1.2, 0.2),
            ("Eligible for the code check\n(the three rows above)", 5.7, 3.1),
            ("Purely computational papers", 18.8, 46.1),
            ("Papers with no step at RI", 8.3, 8.0)]
    ax0, scale = 300, 5.6
    top, rh = 74, 38
    bottom = top + rh * len(rows)
    for v in (0, 20, 40, 60, 80):
        x = ax0 + v * scale
        b.append(line(x, top - 4, x, bottom, "#e3e8ef", 1.0))
        b.append(T(x, bottom + 16, f"{v}%", 10.5, GREY, "middle", 400))
    for i, (lab, bio, med) in enumerate(rows):
        y = top + i * rh
        bold = 800 if i == 6 else 600
        lines_ = lab.split("\n")
        for j, ln in enumerate(lines_):
            b.append(T(ax0 - 12, y + 15 + (j - (len(lines_) - 1) / 2) * 14, ln, 11.5, NAVY, "end", bold))
        for k, (v, col) in enumerate(((bio, BIO), (med, MED))):
            yy = y + 5 + k * 13
            w_ = max(v * scale, 1.5)
            if i == 6 and k == 1:
                xb = 6.8 * scale
                b.append(R(ax0, yy, xb, 11, WHITE, MED, 1.2, 2, "3 2"))
                b.append(R(ax0, yy, w_, 11, col, col, 0, 2))
                b.append(T(ax0 + xb + 6, yy + 10, f"{v}% (6.8% if the 22 excluded and the 16 not assessable were all eligible)", 10.5, NAVY, "start", 600))
                continue
            b.append(R(ax0, yy, w_, 11, col, col, 0, 2))
            b.append(T(ax0 + w_ + 6, yy + 10, f"{v}%", 10.5, NAVY, "start", 600))
    by = bottom + 34
    b.append(R(30, by, W - 60, 70, OTINT, ORANGE, 1.4, 10))
    b.append(T(W / 2, by + 22, "Both: claude-opus-5-5, effort xhigh, rubric 0.2.5. The set-up differs (computer, date, Claude Code version,", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 40, "added instructions and more). No bridging comparison was made, so the two are only set side by side.", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 58, "They are never pooled, and a difference is not read as a difference between the papers.", 11.5, ORANGE, "middle", 700))
    b.append(T(W / 2, by + 90, "medRxiv's 95% intervals and the per-step counts are in the paper's table. The intervals include only the sampling spread.", 10.5, GREY, "middle", 400))
    return svg(int(by + 104), "".join(b), t)


# ---------------------------------------------------------------- figure 15: two texts, two dates (Table 9 and Table 9a)

def fig15():
    t = "Two texts, two dates: the range of step counts (stage 1)"
    b = [ttl(t)]
    panels = [
        ("Text before restructuring (as of 2026-10-16)", "the 17 registered set-ups × 3 = 51 reads (2026-10-18)",
         (17, 25), (4, 15), (4, 25),
         ["NI range: 0–19", "set-ups with all 3 counts equal: 0 of 17", "valid reports: 51 of 51",
          "read as ready for the code check: 50 of 51"],
         "the 4 set-ups added later (E-1), 9–17 steps, are not shown"),
        ("Version 1.1 text (frozen 2026-11-24)", "the same 21 set-ups × 3 = 63 reads (2026-11-25, 26)",
         (14, 20), (9, 15), (9, 20),
         ["NI range: 0–7", "set-ups with all 3 counts equal: 1 of 21", "valid reports: 63 of 63",
          "read as ready for the code check: 62 of 63"],
         "twice as long; newer commands (e.g. Claude Code 2.1.332)"),
    ]
    pw, pg = 380, 20
    for i, (head, sub, codex, other, allr, stats, note) in enumerate(panels):
        x = 20 + i * (pw + pg)
        b.append(R(x, 44, pw, 330, PALE if i == 0 else TINT, NAVY, 1.4, 12))
        b.append(T(x + pw / 2, 68, head, 12.5, NAVY, "middle", 800))
        b.append(T(x + pw / 2, 87, sub, 11, GREY, "middle", 600))
        ax0, axw = x + 104, pw - 170
        sc = axw / 26
        for v in (0, 5, 10, 15, 20, 25):
            xx = ax0 + v * sc
            b.append(line(xx, 104, xx, 196, "#dfe5ed", 1.0))
            b.append(T(xx, 212, str(v), 10, GREY, "middle", 400))
        b.append(T(ax0 + axw / 2, 228, "number of steps", 10.5, GREY, "middle", 600))
        for j, (lab, (lo, hi), col) in enumerate((("all", allr, GREY), ("gpt-6-astra", codex, MED), ("other readers", other, BIO))):
            y = 118 + j * 28
            b.append(T(ax0 - 10, y + 10, lab, 11.5, NAVY, "end", 700))
            b.append(R(ax0 + lo * sc, y, (hi - lo) * sc, 14, col, col, 0, 4))
            b.append(T(ax0 + hi * sc + 6, y + 11, f"{lo}–{hi}", 11, NAVY, "start", 700))
        for k, st in enumerate(stats):
            b.append(T(x + 18, 256 + k * 20, "· " + st, 11.5, NAVY, "start", 600))
        b.append(T(x + 18, 356, note, 10.5, GREY, "start", 400))
    b.append(R(30, 390, W - 60, 52, OTINT, ORANGE, 1.4, 10))
    b.append(T(W / 2, 411, "Two observations: the text, its length, the date and the command versions all differ.", 12, NAVY, "middle", 700))
    b.append(T(W / 2, 430, "The difference is put down neither to the text nor to the readers.", 12, ORANGE, "middle", 700))
    return svg(458, "".join(b), t)


FIGS = [("fig01_argument", fig01), ("fig02_target", fig02), ("fig03_path", fig03), ("fig04_388", fig04),
        ("fig05_tier3_time", fig05), ("fig06_key", fig06), ("fig07_selfcheck", fig07), ("fig08_v1_v1b", fig08),
        ("fig09_tier1_can_miss", fig09), ("fig10_reader", fig10),
        ("fig11_lock_rerun", fig11), ("fig12_preposting", fig12),
        ("fig13_zk_reproof", fig13), ("fig14_medrxiv_biorxiv", fig14), ("fig15_e2_two_texts", fig15)]


def make_figures():
    os.makedirs(FIGDIR, exist_ok=True)
    for name, fn in FIGS:
        with open(os.path.join(FIGDIR, name + ".svg"), "w") as f:
            f.write(fn())
    print(f"wrote {len(FIGS)} figures to figures_en/")


# ---------------------------------------------------------------- HTML

CSS = B.CSS.replace('font-feature-settings:"palt"', "").replace("line-height:1.85", "line-height:1.7")


def inline_svg(name):
    with open(os.path.join(FIGDIR, name)) as f:
        s = f.read()
    return re.sub(r'\swidth="\d+" height="\d+"', "", s, count=1)


def build_html():
    md = open(os.path.join(HERE, "plain_en.md")).read()
    fields, body = B.front_matter(md)
    out = subprocess.run(["pandoc", "-f", "markdown-implicit_figures", "-t", "html5", "--wrap=none"],
                         input=body, capture_output=True, text=True, check=True).stdout

    def figure(m):
        return f'<figure class="diagram">{inline_svg(m.group(1))}<figcaption>{m.group(2)}</figcaption></figure>'

    out, n = re.subn(r'<p><img src="figures_en/([^"]+\.svg)"[^>]*/?></p>\s*<p><em>(.*?)</em></p>', figure, out, flags=re.S)
    expected = len(re.findall(r"^!\[", body, re.M))
    if n != expected:
        sys.exit(f"{n} figures inlined, {expected} in the markdown")
    out, nav = B.add_toc(out)
    out = out.replace('href="#toc">目次へ</a>', 'href="#toc">Contents</a>')
    nav = nav.replace('<p class="toc-h">目次</p>', '<p class="toc-h">Contents</p>')
    i = out.find("</h1>")
    j = out.find("</p>", i) + len("</p>") if i >= 0 else 0
    out = out[:j] + "\n" + nav + out[j:]
    meta = (f'<div class="docmeta"><b>Plain-language companion</b> · {html.escape(fields.get("date", ""))}<br>'
            f'Paper text followed (version 1.1): <code>{html.escape(os.path.basename(fields["file"]))}</code> of {html.escape(fields["synced_text_date"])}, '
            f'SHA-256 <code>{fields["synced_to_sha256"]}</code><br>'
            f'Status: {html.escape(fields.get("status", ""))}<br>'
            f'Review and check: {html.escape(fields.get("review", ""))}<br>'
            f'If this companion and the paper disagree, the paper wins.</div>')
    title = html.escape(fields.get("title", ""))
    doc = (f'<!DOCTYPE html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n'
           f'<meta name="viewport" content="width=device-width, initial-scale=1">\n<title>{title}</title>\n'
           f'<style>{CSS}</style>\n</head>\n<body>\n<article>\n{meta}\n{out}\n</article>\n</body>\n</html>\n')
    path = os.path.join(HERE, "plain_en.html")
    with open(path, "w") as f:
        f.write(doc)
    print(f"plain_en.html: {len(doc.encode())} bytes, {n} figures inlined")


if __name__ == "__main__":
    make_figures()
    build_html()

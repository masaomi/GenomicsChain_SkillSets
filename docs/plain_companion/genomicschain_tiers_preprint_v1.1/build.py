#!/usr/bin/env python3
"""Build the Japanese plain-language companion (synced to version 1.1 of the paper, text 871f9c0f…, 2026-11-28).

    python3 build.py            # writes figures/*.svg (15), then plain_ja.html from plain_ja.md

Figures are static SVG generated here (primitives adapted from the L1 knowledge
`paper_plain_language_companion`, scripts/make_figures_template.py). The HTML is self-contained:
the markdown body is converted with pandoc, and every figure paragraph `![...](figures/NAME.svg)`
followed by an italic caption paragraph becomes a <figure> with the SVG inlined
(pattern of the same L1's build_html.py and of KairosChain_2026 docs/drafts/_rebuild_hiraban_html.py).

Requires python3 (standard library) and pandoc. Reads and writes only inside this folder.
"""
import html
import os
import re
import subprocess
import sys
from html import escape

HERE = os.path.dirname(os.path.abspath(__file__))
FIGDIR = os.path.join(HERE, "figures")

NAVY, CYAN, ORANGE, GREY, LGREY = "#003c68", "#0099cc", "#ea6b13", "#545e69", "#9aa5b1"
TINT, OTINT, PALE, WHITE, RUST = "#e8f4fa", "#fdf0e7", "#f4f6f8", "#ffffff", "#c0571a"
FONT = ("-apple-system, BlinkMacSystemFont, 'Hiragino Sans', 'Hiragino Kaku Gothic ProN', "
        "'Noto Sans JP', 'Noto Sans CJK JP', 'Yu Gothic', 'Segoe UI', Roboto, Arial, sans-serif")
MONO = "ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"
W = 820


# ---------------------------------------------------------------- primitives (from the L1 template)

def _wide(ch):
    return ord(ch) > 0x2E7F


def tw(s, size, weight=400, mono=False):
    if mono:
        return len(s) * size * 0.61
    narrow = 0.58 if weight >= 600 else 0.54
    return sum(size if _wide(c) else size * narrow for c in s)


def _tokens(para):
    return re.findall(r"[A-Za-z0-9_\-./:@%=<>,'’()\[\]+#*×÷≥≤′]+|\s+|.", para)


def wrap(s, size, maxw, weight=400):
    out = []
    for para in s.split("\n"):
        if any(_wide(c) for c in para):
            line = ""
            for tok in _tokens(para):
                if tw(line + tok, size, weight) > maxw and line.strip():
                    if tok in "、。）」』，．・":
                        line += tok
                        continue
                    cut = max(line.rfind(c) for c in "、。・ ")
                    if cut >= len(line) - 8 and cut > 0:
                        out.append(line[:cut + 1].rstrip())
                        line = line[cut + 1:].lstrip() + tok
                    else:
                        out.append(line.rstrip())
                        line = tok.lstrip()
                else:
                    line += tok
            out.append(line)
        else:
            line = ""
            for word in para.split(" "):
                cand = (line + " " + word).strip()
                if tw(cand, size, weight) > maxw and line:
                    out.append(line)
                    line = word
                else:
                    line = cand
            out.append(line)
    return out


def T(x, y, s, size=14, color=NAVY, anchor="middle", weight=400, mono=False):
    fam = f' font-family="{MONO}"' if mono else ""
    return (f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" fill="{color}" text-anchor="{anchor}" '
            f'font-weight="{weight}"{fam}>{escape(s)}</text>')


def TL(x, y, s, size=14, color=NAVY, anchor="middle", weight=400, maxw=200, lh=1.4):
    lines = wrap(s, size, maxw, weight)
    return "".join(T(x, y + i * size * lh, ln, size, color, anchor, weight) for i, ln in enumerate(lines)), len(lines) * size * lh


def ML(x, y, s, size, color=NAVY, weight=400, lh=1.35, anchor="middle"):
    return "".join(T(x, y + i * size * lh, ln, size, color, anchor, weight) for i, ln in enumerate(s.split("\n")))


def R(x, y, w, h, fill=WHITE, stroke=NAVY, sw=1.6, rx=10, dash=None):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return (f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{rx}" fill="{fill}" '
            f'stroke="{stroke}" stroke-width="{sw}"{d}/>')


def pill(cx, cy, s, size=12, fill=NAVY, color=WHITE, pad=10, weight=700, mono=False):
    w = tw(s, size, weight, mono) + 2 * pad
    h = size + 10
    return R(cx - w / 2, cy - h / 2, w, h, fill, fill, 0, h / 2) + T(cx, cy + size * 0.36, s, size, color, "middle", weight, mono), w


def arrow(x1, y1, x2, y2, color=NAVY, sw=2.0, dash=None):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return (f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{color}" stroke-width="{sw}"{d} '
            f'marker-end="url(#ah{color[1:]})"/>')


def line(x1, y1, x2, y2, color=LGREY, sw=1.2, dash=None):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{color}" stroke-width="{sw}"{d}/>'


def svg(h, body, title):
    markers = "".join(
        f'<marker id="ah{c[1:]}" markerWidth="10" markerHeight="10" refX="8" refY="3.5" orient="auto">'
        f'<path d="M0,0 L9,3.5 L0,7 Z" fill="{c}"/></marker>' for c in (NAVY, ORANGE, GREY, CYAN, LGREY))
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {h}" width="{W}" height="{h}" '
            f'font-family="{FONT}" role="img" aria-label="{escape(title)}">'
            f'<title>{escape(title)}</title><defs>{markers}</defs>'
            f'<rect x="0" y="0" width="{W}" height="{h}" fill="{WHITE}"/>{body}</svg>')


def ttl(s, y=26):
    return T(W / 2, y, s, 16, NAVY, "middle", 700)


GRADE = {"immutable": NAVY, "versioned": CYAN, "ranged": "#5b8db8", "floating": ORANGE,
         "local_path": RUST, "absent": GREY}


# ---------------------------------------------------------------- figure 1: the argument on one page

def fig01():
    t = "この論文の議論を一枚で"
    b = [ttl(t)]

    def block(y, h, tag, text, col=NAVY, fill=TINT, size=13.5, weight=600):
        out = R(30, y, W - 60, h, fill, col, 1.6, 10)
        p, pw = pill(30 + 18 + 36, y + h / 2, tag, 12.5, col)
        out += p
        txt, th = TL(150, y + h / 2 - (len(wrap(text, size, W - 210, weight)) - 1) * size * 0.7 + size * 0.36,
                     text, size, NAVY, "start", weight, W - 210)
        return out + txt

    b.append(block(44, 52, "問題", "論文の自己申告だけでは、計算が論文の言うとおりに再現するかを、読み手は確かめられない"))
    b.append(arrow(W / 2, 98, W / 2, 112))
    b.append(block(116, 62, "主張", "Tier に分けた機械的な記録なら、どこまで再現できるか、どこで道が切れるかを、第三者が再導出できる形で示せる"))
    b.append(arrow(W / 2, 180, W / 2, 194))
    b.append(block(198, 44, "道具", "四つの Tier（1・2・2.5・3）と、署名つきの記録"))
    cols = [
        ("適用 1　架空の論文", "欠陥を仕込んで作った",
         "○ 決定的な部分は再導出できた\n（点検器の二つのコミットで\n19 個中 19 個）",
         "× Tier 1 が仕込んだ欠陥を\n見つけることは示せていない"),
        ("適用 2　実際の論文", "bioRxiv と medRxiv の 1,000 本ずつ など",
         "○ 最初の「宣言」が\nめったに持ちこたえない（一つの\n読み手の推定、bioRxiv で 5.7%）",
         "× 数字が読み手で変わる\n（同じ 200 本で 14.5% と 5.5%）"),
        ("適用 3　この論文自身", "論文の文章と、道具自身の計算",
         "○ 自分の文章にも適用できた\n（51 回の読みすべてが有効。\n投稿前に同じ読み手で 6 回）",
         "× 同じ文章で 4〜25 工程。\n投稿前の結果は、その読み手に\n合わせて直した後のもの"),
    ]
    cw, gap, y0 = 246, 11, 272
    for i, (head, sub, ok, ng) in enumerate(cols):
        x = 30 + i * (cw + gap)
        b.append(arrow(W / 2, 244, x + cw / 2, y0 - 4, LGREY, 1.6))
        b.append(R(x, y0, cw, 182, WHITE, NAVY, 1.6, 10))
        b.append(T(x + cw / 2, y0 + 24, head, 14, NAVY, "middle", 700))
        b.append(T(x + cw / 2, y0 + 44, sub, 11.5, GREY, "middle", 400))
        txt, h1 = TL(x + 14, y0 + 72, ok, 12.5, NAVY, "start", 600, cw - 28)
        b.append(txt)
        txt, _ = TL(x + 14, y0 + 72 + h1 + 14, ng, 12.5, ORANGE, "start", 600, cw - 28)
        b.append(txt)
        b.append(arrow(x + cw / 2, y0 + 184, W / 2, 476, LGREY, 1.6))
    b.append(block(480, 52, "わかったこと", "道具は動き、何を報告するかが見えた。ただし三つとも自己申告の実演で、独立した判定ではない", NAVY, TINT, 13))
    b.append(arrow(W / 2, 534, W / 2, 548))
    b.append(block(552, 74, "言わないこと", "どの論文も「再現できる」とは呼ばない。記録係の署名は今は記録係自身の申告どまり。\n公開サービスは Tier 1 と、サイトからつながっていない入口一つの Tier 2 だけ。\nTier 2.5 は本番で動かしていない",
                   ORANGE, OTINT, 12.5))
    b.append(T(W / 2, 650, "○ 示せたこと　　× 示せなかったこと", 12, GREY, "middle", 600))
    return svg(664, "".join(b), t)


# ---------------------------------------------------------------- figure 2: target declared before the run

def fig02():
    t = "同じ食い違いを、目標を先に宣言した場合としなかった場合で比べる（説明のための例）"
    b = [T(W / 2, 26, t, 15, NAVY, "middle", 700)]
    for k, side in enumerate(("走らせる前に、何も宣言していない", "走らせる前に、目標を宣言して日付を付けた")):
        x0 = 20 + k * 400
        col = ORANGE if k == 0 else NAVY
        b.append(R(x0, 44, 380, 250, PALE if k == 0 else TINT, col, 1.8, 12))
        b.append(T(x0 + 190, 70, side, 14, col, "middle", 700))
        if k == 0:
            b.append(R(x0 + 18, 92, 120, 58, WHITE, NAVY, 1.4, 8) + ML(x0 + 78, 116, "表 T\n（論文の表）", 12, NAVY, 600))
            b.append(R(x0 + 242, 92, 120, 58, WHITE, NAVY, 1.4, 8) + ML(x0 + 302, 116, "表 T′\n（走らせ直した結果）", 12, NAVY, 600))
            b.append(T(x0 + 190, 132, "≠", 34, ORANGE, "middle", 800))
            b.append(T(x0 + 302, 168, "読み手が走らせ直す", 11, GREY))
            txt, _ = TL(x0 + 190, 202, "論文の誤り？ 自分の計算機？ 許される違い？", 13, GREY, "middle", 600, 340)
            b.append(txt)
            p, _ = pill(x0 + 190, 264, "決められない", 14, ORANGE)
            b.append(p)
        else:
            b.append(R(x0 + 14, 92, 170, 58, WHITE, NAVY, 1.8, 8) + ML(x0 + 99, 116, "目標：表 T の指紋\n完全一致で比べる・日付つき", 11.5, NAVY, 700))
            b.append(R(x0 + 252, 92, 112, 58, WHITE, NAVY, 1.4, 8) + ML(x0 + 308, 116, "T′ の\n指紋", 12, NAVY, 600))
            b.append(T(x0 + 218, 130, "＝？", 26, NAVY, "middle", 800))
            b.append(T(x0 + 308, 168, "読み手が走らせ直す", 11, GREY))
            txt, _ = TL(x0 + 190, 214, "一致か不一致か ── 誰がやっても同じ答え", 13.5, NAVY, "middle", 700, 340)
            b.append(txt)
            b.append(T(x0 + 190, 262, "（なぜ違うのかは、これでは決まらない）", 12, GREY, "middle", 400))
    b.append(T(W / 2, 318, "変えたのは一か所だけ。目標を、走らせる前に書いて日付を付けた。", 13, GREY, "middle", 600))
    return svg(332, "".join(b), t)


# ---------------------------------------------------------------- figure 3: the path and the four tiers

def fig03():
    t = "論文から結果までの道と、四つの Tier"
    b = [ttl(t)]
    cols = [
        ("論文の文章", "Tier 1", "走らせ直すのに要るものを、文章が宣言しているか", "誰でも（論文があれば）",
         "走らせない", [("公開サービスあり（無料）", NAVY), ("人の署名はまだ強制しない", GREY)]),
        ("コードの宣言", "Tier 2", "コードは何を、どれだけ固く固定しているか", "誰でも（リポジトリがあれば）",
         "走らせない", [("作ってある", NAVY), ("公開サービスは入口一つ", NAVY), ("読める書式は五つ", GREY)]),
        ("済んだ実行の記録", "Tier 2.5", "その実行は、何をどれだけ固く記録したか", "解析を走らせた本人",
         "走らせない（走らせたのは本人）", [("作ってある", NAVY), ("本番では動かしていない", ORANGE)]),
        ("新しい実行", "Tier 3", "走るか。前もって宣言した目標と一致するか", "入力データを手に入れられる人",
         "走らせる", [("作ってある", NAVY), ("比べ方は完全一致だけ", GREY), ("本番で署名した記録なし", ORANGE)]),
    ]
    cw, gap = 186, 18
    x0 = (W - (4 * cw + 3 * gap)) / 2
    # the path
    b.append(T(x0 - 2, 62, "論文", 12, GREY, "start", 700))
    b.append(arrow(x0, 70, W - x0 - 4, 70, LGREY, 2.2))
    b.append(T(W - x0, 62, "結果", 12, GREY, "end", 700))
    for i, (place, tier, q, who, run, st) in enumerate(cols):
        x = x0 + i * (cw + gap)
        cx = x + cw / 2
        b.append(R(x, 84, cw, 44, NAVY, NAVY, 0, 10) + T(cx, 111, place, 14, WHITE, "middle", 700))
        if i < 3:
            b.append(arrow(x + cw + 2, 106, x + cw + gap - 2, 106, NAVY, 2.0))
        b.append(R(x, 136, cw, 318, PALE, LGREY, 1.0, 10))
        p, _ = pill(cx, 158, tier, 13, CYAN)
        b.append(p)
        txt, _ = TL(cx, 190, q, 12.5, NAVY, "middle", 700, cw - 22)
        b.append(txt)
        b.append(T(x + 12, 262, "使う人", 11, GREY, "start", 700))
        txt, _ = TL(x + 12, 280, who, 12, NAVY, "start", 400, cw - 24)
        b.append(txt)
        b.append(T(x + 12, 322, "コードを", 11, GREY, "start", 700))
        txt, _ = TL(x + 12, 340, run, 12, ORANGE if run == "走らせる" else NAVY, "start", 600, cw - 24)
        b.append(txt)
        b.append(T(x + 12, 378, "状態", 11, GREY, "start", 700))
        for j, (s, c) in enumerate(st):
            b.append(T(x + 12, 396 + j * 18, "・" + s, 11.5, c, "start", 600 if c != GREY else 400))
    b.append(T(W / 2, 478, "二つ目の問い（論文の言うとおりに走るか）は、この四つの場所のどこでも失敗しうる。", 12.5, NAVY, "middle", 600))
    b.append(T(W / 2, 498, "点検が失敗したとき、四つの記録を合わせると、どこで切れたかが分かる。", 12.5, NAVY, "middle", 600))
    b.append(T(W / 2, 520, "記録がすべてそろっても、論文が再現できる、結果が正しい、ということにはならない。", 12, ORANGE, "middle", 600))
    return svg(536, "".join(b), t)


# ---------------------------------------------------------------- figure 4: (223 + 553) ÷ 2 = 388

def fig04():
    t = "同じ計算を、指紋を集めて記録した場合と、集めなかった場合（論文の例）"
    b = [ttl(t)]
    b.append(R(150, 42, 520, 34, TINT, CYAN, 1.4, 17))
    b.append(T(410, 64, "一つ目の段：223 + 553 = 776　→　二つ目の段：776 ÷ 2 = 388", 14, NAVY, "middle", 700))
    xa, xb, xr = 350, 500, 0
    b.append(T(xa, 104, "指紋をすべて集めた", 13.5, NAVY, "middle", 700))
    b.append(T(xb, 104, "指紋を集めなかった", 13.5, ORANGE, "middle", 700))
    b.append(T((xa + xb) / 2, 88, "変えたのはここだけ →", 11, ORANGE, "middle", 600))
    rows = [
        ("ワークフロー（スクリプト）", "immutable", "floating", "スクリプトの指紋もコミットもない"),
        ("実行の土台", "immutable", "versioned", "版の名前はまだある"),
        ("環境（使った道具）", "immutable", "versioned", "版の名前はまだある"),
        ("入力", "immutable", "local_path", "計画が相対的な場所で名指すだけ"),
    ]
    y = 118
    for i, (name, ga, gb, why) in enumerate(rows):
        if i % 2 == 0:
            b.append(R(24, y, W - 48, 44, PALE, PALE, 0, 8))
        b.append(T(40, y + 27, name, 13, NAVY, "start", 600))
        p, _ = pill(xa, y + 22, ga, 12, GRADE[ga], WHITE, 12, 700, True)
        b.append(p)
        p, w = pill(xb, y + 22, gb, 12, GRADE[gb], WHITE, 12, 700, True)
        b.append(p)
        b.append(T(xb + w / 2 + 8, y + 26, why, 11, GREY, "start", 400))
        y += 48
    b.append(R(24, y + 6, W - 48, 50, WHITE, NAVY, 1.8, 10))
    b.append(T(40, y + 37, "全体 ＝ いちばん弱い部分", 13.5, NAVY, "start", 800))
    p, _ = pill(xa, y + 31, "immutable", 12.5, NAVY, WHITE, 12, 700, True)
    b.append(p)
    p, _ = pill(xb, y + 31, "local_path", 12.5, RUST, WHITE, 12, 700, True)
    b.append(p)
    b.append(T(W / 2, y + 84, "同じ計画、同じ段。記録が言うのは「この時刻にこの指紋だった」と「等級は N」で、「作り直せる」ではない。", 12, GREY, "middle", 600))
    return svg(int(y + 100), "".join(b), t)


# ---------------------------------------------------------------- figure 5: what Tier 3's records show about time

def fig05():
    t = "Tier 3 の記録が示す時刻、示さない時刻"
    b = [ttl(t)]
    # lane 1: record 0.3
    b.append(R(20, 44, W - 40, 150, PALE, LGREY, 1.0, 12))
    b.append(T(36, 68, "今の記録（版 0.3）", 14, NAVY, "start", 700))
    b.append(arrow(60, 120, W - 50, 120, LGREY, 2.0))
    b.append(T(W - 50, 140, "時間", 11, GREY, "end", 400))
    b.append(R(150, 96, 170, 48, WHITE, NAVY, 1.4, 8) + T(235, 125, "ジョブを走らせる", 13, NAVY, "middle", 700))
    b.append(R(430, 92, 250, 56, WHITE, NAVY, 1.8, 8)
             + ML(555, 115, "提出して署名する\n（目標もここで初めて署名）", 12.5, NAVY, 700))
    b.append(T(W / 2, 176, "目標が実行より先だったかは、記録からは分からない（論文が宣言した目標なら、論文の日付が順番を示す）", 12, ORANGE, "middle", 600))
    # lane 2: design v0.1
    y = 214
    b.append(R(20, y, W - 40, 236, TINT, NAVY, 1.4, 12))
    b.append(T(36, y + 24, "設計 v0.1（コミット 290ccc4 で作った。どの適用にも入っておらず、本番でも動かしていない）", 13.5, NAVY, "start", 700))
    # dashed band: build and run, time unknown
    b.append(R(60, y + 44, W - 120, 40, WHITE, ORANGE, 1.4, 8, "6 4"))
    b.append(T(W / 2, y + 69, "環境の組み立てとジョブの実行 ── いつ行ったかは、どちらの記録にも出てこない", 12.5, ORANGE, "middle", 700))
    b.append(arrow(60, y + 132, W - 50, y + 132, LGREY, 2.0))
    b.append(T(W - 50, y + 152, "時間", 11, GREY, "end", 400))
    b.append(R(110, y + 100, 240, 62, WHITE, NAVY, 1.8, 8)
             + ML(230, y + 122, "T_d　宣言を記録\n（目標・比べ方・許容の幅を縛る）", 12.5, NAVY, 700))
    b.append(R(470, y + 100, 240, 62, WHITE, NAVY, 1.8, 8)
             + ML(590, y + 122, "T_a　試行報告を記録\n（実行する人が並べた試行と、m / n の一致）", 12.5, NAVY, 700))
    b.append(T(W / 2, y + 190, "示す：T_d は T_a より前。それと、実行する人の申告。", 13, NAVY, "middle", 700))
    b.append(T(W / 2, y + 214, "示さない：いつ組み立て、いつ走らせたか。宣言は目標を試行報告より前に固定するが、実行より前には固定しない。", 12, ORANGE, "middle", 600))
    return svg(y + 252, "".join(b), t)


# ---------------------------------------------------------------- figure 6: the record keeper's key

def fig06():
    t = "第三者が Tier 2.5 の記録を確かめるとき ── 今と、鍵を公表した後"
    b = [ttl(t)]
    rows = [
        ("記録ファイルの指紋を計算し直す", "確かめた", "確かめた"),
        ("等級と数を導き直す（規則の版が同じなら）", "確かめた", "確かめた"),
        ("提出した人の署名（鍵は別の経路で入手）", "確かめた", "確かめた"),
        ("記録係の署名", "記録係の申告", "確かめた"),
        ("「確かめていないこと」の一覧", "一項目ずつ文で並べる", "一項目ずつ文で並べる"),
    ]
    xa, xb = 530, 700
    b.append(T(xa, 62, "今", 14, ORANGE, "middle", 700))
    b.append(T(xa, 80, "（記録係の公開鍵は未公表）", 11, GREY, "middle", 400))
    b.append(T(xb, 62, "鍵を公表した後", 14, NAVY, "middle", 700))
    b.append(T(xb, 80, "（決めた配り方：三か所に同じ鍵）", 11, GREY, "middle", 400))
    y = 94
    for i, (what, a, c) in enumerate(rows):
        hi = (i == 3)
        b.append(R(24, y, W - 48, 42, OTINT if hi else (PALE if i % 2 == 0 else WHITE), ORANGE if hi else PALE, 1.4 if hi else 0, 8))
        b.append(T(40, y + 26, what, 13, NAVY, "start", 700 if hi else 500))
        for x, s in ((xa, a), (xb, c)):
            col = NAVY if s == "確かめた" else (ORANGE if s == "記録係の申告" else GREY)
            p, _ = pill(x, y + 21, s, 12, col)
            b.append(p)
        y += 46
    b.append(T(W / 2, y + 22, "違うのは記録係の署名の一行だけ。三か所＝決まった宛先・公開の保管庫・git。写しが食い違えば分かる。", 12, NAVY, "middle", 600))
    b.append(T(W / 2, y + 44, "鍵を公表しても残る限界：記録係から独立した者が、台帳全体への約束を持っていない。取り消しは、鍵があっても記録係の申告のまま。", 11.5, ORANGE, "middle", 600))
    return svg(int(y + 60), "".join(b), t)


# ---------------------------------------------------------------- figure 7: the self-check at two checker commits

def fig07():
    t = "点検器の二つのコミットで行った自己点検（架空の題材での、自己申告の実演）"
    b = [T(W / 2, 26, t, 15, NAVY, "middle", 700)]
    steps = ["① 期待する結果を\n書いて固定する", "② その指紋を\nBitcoin に刻む", "③ 刻み終わった後に\n始めた実行だけを数える"]
    b.append(T(W / 2, 50, "コミットごとに（549accc と 8091516）、その点検器を題材に走らせる前に", 11.5, GREY, "middle", 600))
    sw_, gap = 250, 14
    for i, s in enumerate(steps):
        x = 20 + i * (sw_ + gap)
        b.append(R(x, 60, sw_, 50, TINT, NAVY, 1.4, 10))
        b.append(ML(x + sw_ / 2, 81, s, 12.5, NAVY, 700))
        if i < 2:
            b.append(arrow(x + sw_ + 1, 83, x + sw_ + gap - 1, 83, NAVY, 2.0))
    who = [("リポジトリから入れた点検器", "（著者の macOS）"),
           ("同じソースから組み直した点検器", "（Codex。新しい Linux の箱、\n公式の Ruby 3.4.10。gem の版は指示で名指し）")]
    for k, (w_, sub) in enumerate(who):
        y = 132 + k * 88
        b.append(R(30, y, 300, 66, WHITE, NAVY, 1.6, 10))
        b.append(T(180, y + 26, w_, 13.5, NAVY, "middle", 700))
        b.append(ML(180, y + 44, sub, 10.5, GREY, 400))
        b.append(arrow(332, y + 33, 404, y + 33))
        b.append(R(408, y + 6, 130, 54, PALE, NAVY, 1.2, 8) + ML(473, y + 28, "判定表\n19 行", 12.5, NAVY, 600))
        b.append(arrow(540, y + 33, 600, 202 + (k * 2 - 1) * 12))
    b.append(R(604, 162, 196, 80, NAVY, NAVY, 0, 10) + ML(702, 190, "19 個中 19 個が一致\n二つのコミットの両方で", 13.5, WHITE, 700))
    b.append(T(702, 262, "行ごとに、比較本体を突き合わせる", 11, GREY))
    b.append(T(W / 2, 322, "組み直しが独立しているのは、作り手・OS・Ruby の配り方について。著者からは独立していない（指示は著者が書いた）。", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, 342, "示すのは、この入力とこの欄だけ。書き手は一人、モデルは一つの一族。ソースにある欠陥は、両方の点検器に入る。", 11.5, GREY, "middle", 600))
    b.append(T(W / 2, 362, "刻みが示すのは期待がある時点までに存在したこと。数えた実行がその後に始まったことは、著者の実行記録に頼る。", 11.5, GREY, "middle", 400))
    return svg(378, "".join(b), t)


# ---------------------------------------------------------------- figure 8: where the reference release was written

def fig08():
    t = "参照の版（release 3）は、文章のどこに書いてあったか"
    b = [ttl(t)]
    rows = [
        ("要旨", True, "「SynthRef release 3」", "●", "●", "○"),
        ("序論", False, "「SynthRef release 3」", "●", "●", "○"),
        ("方法の本文（3 か所）", True, "「SynthRef release 3」", "●", "○", "○"),
        ("結果", False, "「SynthRef release 3」", "●", "●", "○"),
        ("データとコードの公開の記述", True, "「SynthRef release 3」", "●", "●", "○"),
        ("方法が引くファイル名（2 か所）", True, "synthetic_SynthRef_r3.…", "●", "●", "○"),
        ("方法の中の言い回し（1 か所）", True, "「同じ版で配布」", "●", "●", "○"),
    ]
    xs = [580, 665, 750]
    for x, h, sub in zip(xs, ("V0", "V1", "V1b"), ("対照", "方法の本文\nから消した", "文書全体\nから消した")):
        b.append(T(x, 56, h, 15, NAVY, "middle", 800))
        b.append(ML(x, 72, sub, 10, GREY, 400, 1.25))
    b.append(T(258, 80, "読めと指示", 10, CYAN, "middle", 600))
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
    b.append(T(40, y + 24, "● 版が読み取れる　○ 版を消した　◆ Tier 1 の指示が読み手に読ませる節（要旨・方法・データとコードの公開）にある", 11.5, GREY, "start", 600))
    b.append(R(24, y + 38, W - 48, 78, OTINT, ORANGE, 1.2, 10))
    b.append(T(40, y + 62, "V1：版はほかの 6 か所に残り、そのいくつかは読めと指示する節にある → V1 のどの読みも、見つけるかを試していない", 11.5, NAVY, "start", 600))
    b.append(T(40, y + 84, "V1b：どこにも版がない → 書いていないものに気づくかを試せる形。結果は第 5.3 節", 11.5, NAVY, "start", 600))
    b.append(T(40, y + 104, "V1b でも変えなかったもの：道具の版、転写物の番号の版の印（SYNT0001.1）、「参照はリポジトリにあり作り直せる」という記述", 11, GREY, "start", 400))
    return svg(int(y + 132), "".join(b), t)


# ---------------------------------------------------------------- figure 9: what Tier 1 can do and may miss

def fig09():
    t = "Tier 1 にできること、見逃しうること"
    b = [ttl(t)]
    cols = [
        ("できること", NAVY, TINT, [
            ("書いてあることを、工程ごとに拾う",
             "例：架空の論文 V0・V1 では、Claude の三つのモデルの 72 回の読みが、どれも 6 つの工程を数え、すべて RI と判定した"),
            ("多くの論文で、道が切れる所を示す",
             "例：bioRxiv のプレプリント 1,000 本を読んだ一つの読み手の推定で、二つの期間が覆う 1,301 本のうち、コードの点検に進めるだけ環境を宣言していたのは 5.7%（読んだ 1,000 本では 60 本）。工程を抑える軸は、版がいちばん多かった"),
        ]),
        ("見逃しうること", ORANGE, OTINT, [
            ("どこにも書いていないもの",
             "例：版を消した V1b を 3 回読ませて、3 回とも「版が書いていない」と報告しなかった"),
            ("書いてあることが本当か、走るか",
             "例：ロックファイルがあると書いてあっても、実際にあるかは Tier 2、それで走るかは Tier 3 が見る"),
            ("読み手によって、拾うものが変わる",
             "例：この論文の文章を 17 の読み手が読むと、工程の数は 4〜25 に割れた"),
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
    b.append(T(W / 2, top + H + 26, "数字はどれも、自己申告の実演か、一つの読み手の推定。", 12, GREY, "middle", 600))
    return svg(int(top + H + 42), "".join(b), t)


# ---------------------------------------------------------------- figure 10: 60 of 1,000, and the reader

def fig10():
    t = "bioRxiv の 1,000 本のうち 60 本。同じ 200 本を、二つの読み手で"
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
    b.append(T(cx, yb, "bioRxiv の 1,000 本のうち 60 本が、コードの点検に", 13, ORANGE, "middle", 700))
    b.append(T(cx, yb + 19, "進めるだけ強く環境を宣言していた", 13, ORANGE, "middle", 700))
    b.append(T(cx, yb + 42, "（Q4 の 628 本中 43 本 = 6.8%、Q3 の 372 本中 17 本 = 4.6%）", 11.5, NAVY, "middle", 400))
    b.append(T(cx, yb + 62, "二つの層が覆う 1,301 本に対する推定 5.7%", 12.5, NAVY, "middle", 700))
    b.append(T(cx, yb + 80, "（層の割合を層の大きさで重みづけ。60 ÷ 1,000 ではない）", 11, NAVY, "middle", 400))
    b.append(T(cx, yb + 98, "（95% 区間 5.1〜6.5%。区間は Q3 を選ぶ揺れだけ）", 11, NAVY, "middle", 400))
    b.append(T(cx, yb + 118, "読み手：claude-opus-5-5、考える量 xhigh・署名のない下書き", 11, GREY, "middle", 400))
    # right: two readers on the same 200
    rx = 500
    b.append(T(rx, 62, "コードの点検に進めると読んだ数（同じ 200 本）", 13, NAVY, "start", 700))
    scale = 260 / 200 * 1.6
    for i, (lab, model, n, col) in enumerate((("7 月の読み手", "claude-opus-4-6", 29, GREY), ("今回の読み手", "claude-opus-5-5", 11, NAVY))):
        y = 96 + i * 96
        b.append(T(rx, y, lab, 13, col, "start", 700))
        b.append(T(rx + 92, y, model, 11.5, GREY, "start", 400, mono=True))
        b.append(R(rx, y + 12, n * scale, 30, col, col, 0, 5))
        b.append(T(rx + n * scale + 10, y + 33, f"200 本中 {n} 本（{n / 2:.1f}%）", 13.5, col, "start", 700))
    b.append(T(rx, 300, "二つの読み手はモデルだけでなく設定も違うので、", 11.5, NAVY, "start", 400))
    b.append(T(rx, 318, "変化をモデルだけのせいにはできない。", 11.5, NAVY, "start", 400))
    b.append(T(rx, 340, "正解がないので、どちらの読みも正しいとは言わない。", 11.5, NAVY, "start", 400))
    return svg(int(yb + 134), "".join(b), t)


# ---------------------------------------------------------------- figure 11: the lock and the re-run

def fig11():
    t = "ロックファイルが指していた版と、実行が読み込んだ版 ── そして走らせ直し"
    b = [T(W / 2, 26, t, 15, NAVY, "middle", 700)]
    # top lane: before 2026-11-09
    b.append(R(20, 42, W - 40, 128, PALE, LGREY, 1.0, 12))
    b.append(T(36, 66, "2026-11-09 まで", 14, ORANGE, "start", 700))
    b.append(R(40, 82, 240, 72, WHITE, ORANGE, 1.8, 10))
    b.append(ML(160, 108, "Gemfile.lock が指す版\nkairos-chain 3.87.1", 13, NAVY, 700))
    b.append(T(310, 124, "≠", 28, ORANGE, "middle", 800))
    b.append(R(340, 82, 440, 72, WHITE, NAVY, 1.4, 10))
    b.append(T(560, 104, "記録された実行が読み込んだ版", 13, NAVY, "middle", 700))
    xs = [400, 500, 600, 700]
    for x, v in zip(xs, ("3.88.0", "3.92.0", "3.95.0", "3.100.0")):
        p, _ = pill(x, 132, v, 12, CYAN, WHITE, 10, 700, True)
        b.append(p)
    # arrow down
    b.append(arrow(W / 2, 172, W / 2, 192, NAVY, 2.0))
    b.append(T(W / 2 + 12, 187, "取り替えた（コミット 38a6f2d）", 11, GREY, "start", 600))
    # bottom lane: after
    y = 196
    b.append(R(20, y, W - 40, 250, TINT, NAVY, 1.4, 12))
    b.append(T(36, y + 24, "2026-11-09 から：kairos-chain 3.95.0 を指し、20 の gem それぞれに指紋を付けたロック", 13.5, NAVY, "start", 700))
    rows = [
        ("10 の結果を、このロックで（ネットにつながずに）", "9 つは記録どおり", "1 つ（290ccc4 の試験一式）は、Tier 2.5 の部品の 394 の試験のうち 1 つが失敗。原因は機械の /bin/sh", NAVY),
        ("同じ 10 を、kairos-chain 3.100.0 で", "8 つ", "Tier 2.5 の記録を出す一つも止まる（3.97.0 からの変更）", GREY),
        ("2 つ（架空の題材のコンテナが要るもの）", "2 つとも記録どおり", "もとのイメージは残っておらず、題材自身の宣言から組み直した", NAVY),
        ("言語モデルが出した結果", "走らせ直していない", "記録から数は確かめられるが、新しく走らせても同じ数が出るとは限らない", ORANGE),
    ]
    yy = y + 42
    for i, (what, res, note, col) in enumerate(rows):
        b.append(R(36, yy, W - 72, 46, WHITE if i % 2 == 0 else PALE, PALE, 0, 8))
        b.append(T(50, yy + 20, what, 12.5, NAVY, "start", 700))
        p, w = pill(W - 60 - (tw(res, 12, 700) + 20) / 2, yy + 18, res, 12, col)
        b.append(p)
        if note:
            b.append(T(50, yy + 38, note, 11, GREY, "start", 400))
        yy += 50
    b.append(T(W / 2, y + 268, "スクリプトで記録と突き合わせた走らせ直しで、Tier 3 ではない（すべてをバイト単位で比べてはおらず、目標の指紋も先に取っていない）。", 11.5, GREY, "middle", 600))
    return svg(y + 284, "".join(b), t)


# ---------------------------------------------------------------- figure 12: the five pre-posting reads

def fig12():
    t = "投稿前の 6 回の読みと、その間に変えたもの（自己申告の実演。登録なし）"
    b = [T(W / 2, 26, t, 15, NAVY, "middle", 700)]
    reads = [
        ("1 回目", "11-06", "組み替え前の下書き", "14", "RI 7・NI 7", "RI 7・NI 7"),
        ("2 回目", "11-09", "組み替えた本文", "13", "RI 7・NI 6", "RI 6・NI 7"),
        ("3 回目", "11-09", "", "13", "RI 10・NI 2・X 1", "RI 10・NI 2・X 1"),
        ("4 回目", "11-09", "", "15", "RI 12・NI 3", "R★ 1・RI 11・NI 3"),
        ("5 回目", "11-10", "版 1.0 の本文", "11", "RI 8・NI 3", "R★ 1・RI 7・NI 3"),
        ("6 回目", "11-20", "版 1.1 の本文", "12", "RI 8・NI 4", "R★ 2・RI 6・NI 4"),
    ]
    bw, gap = 118, 14
    x0 = (W - (6 * bw + 5 * gap)) / 2
    yb, bh = 78, 150
    gx = [x0 + (i + 1) * (bw + gap) - gap / 2 for i in range(5)]
    # stop line markers
    for xx, lab, col, anc in ((gx[1], "3 回目の前に、止める線を決めた", NAVY, "middle"),
                              (gx[3], "4 回目の後に、線を広げた", ORANGE, "middle"),
                              (x0 + 6 * bw + 5 * gap + 6, "6 回目の後に、もう一度広げた", ORANGE, "end")):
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
        b.append(T(x + 9, yb + 80, "工程 " + steps, 12, fg, "start", 700))
        b.append(T(x + 9, yb + 100, "第 1 段階", 10, WHITE if last else GREY, "start", 600))
        b.append(T(x + 9, yb + 114, s1, 10.5, fg, "start", 600))
        b.append(T(x + 9, yb + 130, "第 2 段階", 10, WHITE if last else GREY, "start", 600))
        b.append(T(x + 9, yb + 144, s2, 10.5, fg, "start", 600))
        if i < 5:
            b.append(arrow(x + bw + 1, yb + 20, x + bw + gap - 1, yb + 20, NAVY, 1.8))
    status = {2: ("線を満たさない", ORANGE), 3: ("広げた線を\n満たす", NAVY), 4: ("満たす", NAVY),
              5: ("読んだ時の線は満たさない。\nもう一度広げた線を満たす", NAVY)}
    for i, (s_, c) in status.items():
        b.append(ML(x0 + i * (bw + gap) + bw / 2, yb + bh + 18, s_, 10.5 if i < 5 else 9.5, c, 700, 1.3))
    # what changed between reads
    ty = yb + bh + 52
    changes = [
        ("1 → 2", "本文だけ", "組み替え。V1b の\n数え方を足した", GREY),
        ("2 → 3", "リポジトリと本文", "記録とスクリプトを\nコミット。付録 B.8", ORANGE),
        ("3 → 4", "リポジトリと本文", "ロックを取り替え、\n走らせ直しを足した", ORANGE),
        ("4 → 5", "本文だけ", "直しを入れた", GREY),
        ("5 → 6", "本文とリポジトリ", "本文が版 1.1 に。\nリポジトリも進んだ", CYAN),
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
    b.append(T((gx[1] + gx[2]) / 2, by + 18, "報告が足りないと言ったものに、著者が答えて直した", 11.5, ORANGE, "middle", 700))
    b.append(T(W / 2, by + 48, "止める線：どの工程も RI 以上。ただし同意の規則でデータを伏せた、調査の統計と 28 のリポジトリの読みを除く。", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 68, "4 回目の後、公開されたパイプラインへの Tier 3 の工程も、NI のまま受け入れた（線を広げた）。", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 88, "6 回目の後、新しい medRxiv の読みの工程も、同じ理由で受け入れた（もう一度広げた）。", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 110, "読み手は 6 回とも claude-opus-5-5（xhigh、道具なし）、部品は genomicschain_tier1 0.2.4。工程の番号は回どうしで比べられない。", 10.5, GREY, "middle", 400))
    b.append(T(W / 2, by + 127, "6 回目の第 2 段階の R★ 2 のうち一つは、データの軸が 1 点で、採点の規則の上では R★ ではない。", 10.5, GREY, "middle", 400))
    return svg(int(by + 142), "".join(b), t)


# ---------------------------------------------------------------- figure 13: the zkVM receipts proved again under 3.1.0

def fig13():
    t = "zkVM の証明書を、版 3.0.6 から版 3.1.0 で作り直す"
    b = [ttl(t)]
    # left: the 3.0.6 receipts
    lx, ly, lw_, lh = 20, 48, 300, 250
    b.append(R(lx, ly, lw_, lh, PALE, GREY, 1.6, 12))
    b.append(T(lx + lw_ / 2, ly + 26, "版 3.0.6 で作った証明書", 14.5, NAVY, "middle", 800))
    b.append(T(lx + lw_ / 2, ly + 46, "補足資料 S1 の第 1〜11 節の測定", 11, GREY, "middle", 600))
    b.append(T(lx + 18, ly + 80, "15 の証明書", 13, NAVY, "start", 700))
    b.append(ML(lx + 18, ly + 100, "酵母の RNA-seq の解析の 8 つの工程、\nkallisto の結果など", 11, GREY, 400, 1.4, "start"))
    b.append(R(lx + 12, ly + 140, lw_ - 24, 50, OTINT, ORANGE, 1.4, 8))
    b.append(T(lx + 24, ly + 160, "2026-11-11：「重大」の安全上の勧告", 11.5, ORANGE, "start", 700))
    b.append(T(lx + 24, ly + 179, "どの形式の証明書も影響を受ける", 11, NAVY, "start", 400))
    b.append(T(lx + 18, ly + 214, "→ この論文は、証明としては頼らない", 12, ORANGE, "start", 700))
    b.append(T(lx + 18, ly + 234, "（測定の記録としては残す）", 11, GREY, "start", 400))
    # middle arrow
    b.append(arrow(lx + lw_ + 6, ly + 120, 492, ly + 120, NAVY, 2.4))
    b.append(ML((lx + lw_ + 492) / 2, ly + 70, "同じソース、\n同じ入力で\n証明し直す", 12, NAVY, 700, 1.35))
    b.append(ML((lx + lw_ + 492) / 2, ly + 150, "予想と採点を\n先に登録\n（ブロック 120）", 10.5, GREY, 400, 1.35))
    # right: the 3.1.0 receipts
    rx, rw = 496, 304
    b.append(R(rx, ly, rw, lh, TINT, NAVY, 1.8, 12))
    b.append(T(rx + rw / 2, ly + 26, "版 3.1.0 で作り直した証明書", 14.5, NAVY, "middle", 800))
    b.append(T(rx + rw / 2, ly + 46, "2026-11-21〜23、Apple M5 Pro 一台", 11, GREY, "middle", 600))
    rows = [("書き出す値が 3.0.6 と同じ", 15), ("3.1.0 で確かめられる", 15),
            ("正直な実行が受け入れられる", 22), ("改ざんへの判定が前と同じ", 23)]
    for i, (lab, n) in enumerate(rows):
        y = ly + 74 + i * 34
        b.append(T(rx + 16, y + 4, lab, 11.5, NAVY, "start", 600))
        b.append(R(rx + 16, y + 10, rw - 110, 8, NAVY, NAVY, 0, 3))
        b.append(T(rx + rw - 16, y + 18, f"{n} / {n}", 12.5, NAVY, "end", 800))
    p_, _ = pill(rx + rw / 2, ly + lh - 26, "登録した 75 の行が、すべて通った", 12.5, NAVY)
    b.append(p_)
    # bottom: the verifier the record keeper uses
    vy = ly + lh + 22
    b.append(T(30, vy + 4, "記録係が使う確かめの道具", 12.5, NAVY, "start", 800))
    steps = [("コミット 8091516・290ccc4", "3.0.6 に固定。勧告の対象で、\n本番に出してはいけない", ORANGE, OTINT),
             ("2026-11-23", "公開していないブランチの上で\n3.1.0 に移した", NAVY, PALE),
             ("3.1.0 の道具で出した記録", "まだない", ORANGE, OTINT)]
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
    b.append(T(W / 2, fy, "時間（8 つの証明で 22.8 時間、3.0.6 では 44.5 時間）の違いは、機械と版などが一緒に変わったので、どれのせいにもしない。", 10.5, GREY, "middle", 400))
    b.append(T(W / 2, fy + 18, "証明を作らずに走らせた結果のうち、点検プログラムの判定とそれへの攻撃、合成データの表、費用の内訳は、走らせ直していない。", 10.5, GREY, "middle", 400))
    return svg(int(fy + 32), "".join(b), t)


# ---------------------------------------------------------------- figure 14: medRxiv beside bioRxiv (Table 8)

BIO, MED = "#2a6fb0", "#ea6b13"   # validated categorical pair (dataviz validate_palette.js, light mode)


def fig14():
    t = "medRxiv の読みを、bioRxiv の読みの横に並べる（論文の割合、表 8 から）"
    b = [T(W / 2, 26, t, 15, NAVY, "middle", 700)]
    # legend
    ly = 50
    b.append(R(150, ly - 9, 14, 10, BIO, BIO, 0, 2) + T(170, ly, "bioRxiv（二つの層を合わせた値）", 12, NAVY, "start", 600))
    b.append(R(430, ly - 9, 14, 10, MED, MED, 0, 2) + T(450, ly, "medRxiv 2025（1,000 本）", 12, NAVY, "start", 600))
    rows = [("版の固定を何も書いていない", 6.9, 15.7),
            ("版が動く書き方", 15.8, 24.6),
            ("道具の正確な版は書いてあるが、\n環境は閉じていない", 71.6, 56.6),
            ("日付つきのリリースの写し", 0.1, 0.1),
            ("ロックファイルか conda の環境を主張", 4.4, 2.8),
            ("コンテナを主張", 1.2, 0.2),
            ("コードの点検に進める（上の三行）", 5.7, 3.1),
            ("計算だけの論文", 18.8, 46.1),
            ("どの工程も RI に届かない論文", 8.3, 8.0)]
    ax0, scale = 300, 5.6   # 0..80 % -> 448 px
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
                b.append(T(ax0 + xb + 6, yy + 10, f"{v}%（除いた 22 本と判定できなかった 16 本がすべて候補なら 6.8%）", 10.5, NAVY, "start", 600))
                continue
            b.append(R(ax0, yy, w_, 11, col, col, 0, 2))
            b.append(T(ax0 + w_ + 6, yy + 10, f"{v}%", 10.5, NAVY, "start", 600))
    by = bottom + 34
    b.append(R(30, by, W - 60, 70, OTINT, ORANGE, 1.4, 10))
    b.append(T(W / 2, by + 22, "どちらもモデルは claude-opus-5-5、考える量 xhigh、採点の規則 0.2.5。設定（計算機、日付、", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 40, "Claude Code の版、足した指示など）は違う。橋渡しの比較をしていないので、並べて書くだけ。", 11.5, NAVY, "middle", 600))
    b.append(T(W / 2, by + 58, "二つを合わせず、違いを論文の違いとは読まない。", 11.5, ORANGE, "middle", 700))
    b.append(T(W / 2, by + 90, "medRxiv の 95% 区間と、工程ごとの数は、本文の表にある。区間は抽出の揺れだけを含む。", 10.5, GREY, "middle", 400))
    return svg(int(by + 104), "".join(b), t)


# ---------------------------------------------------------------- figure 15: two texts, two dates (Table 9 and Table 9a)

def fig15():
    t = "二つの本文、二つの日付。工程の数の幅（第 1 段階）"
    b = [ttl(t)]
    panels = [
        ("組み替え前の本文（2026-10-16 の時点）", "登録した 17 の設定 × 3 回 = 51 回（2026-10-18）",
         (17, 25), (4, 15), (4, 25),
         ["NI の幅：0〜19", "3 回の数がそろった設定：17 中 0", "有効な報告：51 中 51",
          "コードの点検に進めると読んだ：51 中 50"],
         "後から足した 4 つの設定（E-1）は 9〜17 工程。ここには入れない"),
        ("版 1.1 の本文（2026-11-24 に凍結。約 2 倍の長さ）", "同じ 21 の設定 × 3 回 = 63 回（2026-11-25・26）",
         (14, 20), (9, 15), (9, 20),
         ["NI の幅：0〜7", "3 回の数がそろった設定：21 中 1", "有効な報告：63 中 63",
          "コードの点検に進めると読んだ：63 中 62"],
         "命令は新しい版（Claude Code 2.1.332 など）"),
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
        b.append(T(ax0 + axw / 2, 228, "工程の数", 10.5, GREY, "middle", 600))
        for j, (lab, (lo, hi), col) in enumerate((("全体", allr, GREY), ("gpt-6-astra", codex, MED), ("ほかの読み手", other, BIO))):
            y = 118 + j * 28
            b.append(T(ax0 - 10, y + 10, lab, 11.5, NAVY, "end", 700))
            b.append(R(ax0 + lo * sc, y, (hi - lo) * sc, 14, col, col, 0, 4))
            b.append(T(ax0 + hi * sc + 6, y + 11, f"{lo}〜{hi}", 11, NAVY, "start", 700))
        for k, st in enumerate(stats):
            b.append(T(x + 18, 256 + k * 20, "・" + st, 11.5, NAVY, "start", 600))
        b.append(T(x + 18, 356, note, 10.5, GREY, "start", 400))
    b.append(R(30, 390, W - 60, 52, OTINT, ORANGE, 1.4, 10))
    b.append(T(W / 2, 411, "本文も、その長さも、日付も、命令の版も違う、二つの観察。", 12, NAVY, "middle", 700))
    b.append(T(W / 2, 430, "違いを、本文のせいにも、読み手のせいにもしない。", 12, ORANGE, "middle", 700))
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
    print(f"wrote {len(FIGS)} figures to figures/")


# ---------------------------------------------------------------- HTML

CSS = """
:root{--ink:#1b2230;--navy:#003c68;--muted:#5c6675;--line:#e0e5ee;--bg:#f6f8fb;--box:#fff;
--accent:#0099cc;--accentbg:#eef6fb;--orange:#ea6b13;--quotebg:#fbf4e9}
*{box-sizing:border-box}
html{-webkit-text-size-adjust:100%}
body{font-family:-apple-system,BlinkMacSystemFont,"Hiragino Sans","Hiragino Kaku Gothic ProN","Noto Sans JP",
"Noto Sans CJK JP","Yu Gothic","Segoe UI",Roboto,Helvetica,Arial,sans-serif;color:var(--ink);background:var(--bg);
margin:0;line-height:1.85;font-size:16.5px;font-feature-settings:"palt"}
article{max-width:860px;margin:0 auto;padding:44px 24px 96px}
h1{font-size:1.6rem;line-height:1.4;margin:6px 0 12px;color:var(--navy)}
h2{font-size:1.28rem;margin:56px 0 16px;padding-bottom:8px;border-bottom:2px solid var(--line);color:var(--navy)}
h3{font-size:1.08rem;margin:34px 0 10px;color:var(--navy)}
p{margin:14px 0}
ul,ol{margin:14px 0;padding-left:1.6em}
li{margin:7px 0}
nav.toc{background:var(--box);border:1px solid var(--line);border-radius:10px;padding:14px 20px 12px;margin:20px 0 26px;font-size:.95rem;line-height:1.6}
nav.toc .toc-h{margin:0 0 6px;font-weight:700;color:var(--navy)}
nav.toc ul{list-style:none;margin:0;padding-left:0}
nav.toc ul ul{padding-left:1.3em;margin:2px 0 6px}
nav.toc li{margin:3px 0}
nav.toc a{color:var(--navy);text-decoration:none}
nav.toc a:hover{text-decoration:underline}
nav.toc ul ul a{color:var(--muted)}
h2 a.totop{float:right;font-size:.78rem;font-weight:400;color:var(--muted);text-decoration:none;margin-top:6px}
h2 a.totop:hover{text-decoration:underline}
h2,h3,#ronten{scroll-margin-top:12px}
@media print{h2 a.totop{display:none}}
a{color:var(--accent);word-break:break-all}
code{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;font-size:.86em;background:#eef1f5;
padding:1px 5px;border-radius:4px;word-break:break-all}
blockquote{margin:22px 0;padding:12px 20px;background:var(--quotebg);border-left:4px solid #d6a15a;
border-radius:0 8px 8px 0;color:#4a3a22;font-size:.97rem}
blockquote p{margin:8px 0}
table{border-collapse:collapse;width:100%;margin:18px 0;font-size:.92rem;background:var(--box)}
th,td{border:1px solid var(--line);padding:8px 10px;vertical-align:top;text-align:left}
th{background:#eef2f7;color:var(--navy)}
hr{border:0;border-top:1px solid var(--line);margin:36px 0}
.docmeta{color:var(--muted);font-size:.86rem;line-height:1.7;background:var(--accentbg);border:1px solid var(--line);
border-radius:10px;padding:12px 18px;margin:0 0 26px}
.docmeta b{color:var(--navy)}
figure.diagram{margin:28px 0;background:var(--box);border:1px solid var(--line);border-radius:14px;padding:16px 16px 10px}
figure.diagram svg{width:100%;height:auto;display:block}
figure.diagram figcaption{color:var(--muted);font-size:.88rem;margin-top:10px;line-height:1.7}
@media print{body{background:#fff}figure.diagram{break-inside:avoid}}
"""


def front_matter(md):
    m = re.match(r"^---\n(.*?)\n---\n", md, re.S)
    if not m:
        sys.exit("no front matter")
    fm, body = m.group(1), md[m.end():]
    fields = {}
    key = None
    for ln in fm.splitlines():
        mm = re.match(r"^([A-Za-z_]+):\s*(.*)$", ln)
        if mm:
            key, val = mm.group(1), mm.group(2).strip()
            fields[key] = val.strip('"') if val not in (">", "|") else ""
        elif key and ln.startswith("  ") and not re.match(r"^\s+[A-Za-z_]+:\s", ln):
            fields[key] = (fields[key] + " " + ln.strip()).strip()
    for k in ("synced_to_sha256", "synced_text_date", "file"):
        mm = re.search(rf"^\s+{k}:\s*(.+)$", fm, re.M)
        fields[k] = mm.group(1).strip().strip('"') if mm else ""
    return fields, body


def inline_svg(name):
    with open(os.path.join(FIGDIR, name)) as f:
        s = f.read()
    return re.sub(r'\swidth="\d+" height="\d+"', "", s, count=1)


def add_toc(out):
    """Give every h2/h3 an id of our own, add a link back to the contents on each h2, and return
    (html, nav). The contents list is generated at build time, so it cannot fall out of step with the text."""
    items, n = [], [0]

    def head(m):
        n[0] += 1
        level, inner = m.group(1), m.group(3)
        hid = f"sec-{n[0]}"
        items.append((level, hid, re.sub(r"<[^>]+>", "", inner)))
        back = ' <a class="totop" href="#toc">目次へ</a>' if level == "2" else ""
        return f'<h{level} id="{hid}">{inner}{back}</h{level}>'

    out = re.sub(r"<h([23])([^>]*)>(.*?)</h\1>", head, out, flags=re.S)
    key = "<p><strong>この論文の論点（先に五行で）</strong></p>"
    lead = ""
    if key in out:
        out = out.replace(key, key.replace("<p>", '<p id="ronten">'), 1)
        lead = '<li><a href="#ronten">この論文の論点（先に五行で）</a></li>'
    rows, open_sub = [lead], False
    for level, hid, text in items:
        if level == "2":
            if open_sub:
                rows.append("</ul></li>")
                open_sub = False
            rows.append(f'<li><a href="#{hid}">{text}</a>')
            rows.append('<ul>')
            open_sub = True
        else:
            rows.append(f'<li><a href="#{hid}">{text}</a></li>')
    if open_sub:
        rows.append("</ul></li>")
    nav = '<nav id="toc" class="toc"><p class="toc-h">目次</p><ul>' + "".join(rows) + "</ul></nav>"
    nav = nav.replace("<ul></ul>", "")
    return out, nav


def build_html():
    md = open(os.path.join(HERE, "plain_ja.md")).read()
    fields, body = front_matter(md)
    out = subprocess.run(["pandoc", "-f", "markdown-implicit_figures", "-t", "html5", "--wrap=none"],
                         input=body, capture_output=True, text=True, check=True).stdout

    def figure(m):
        return f'<figure class="diagram">{inline_svg(m.group(1))}<figcaption>{m.group(2)}</figcaption></figure>'

    out, n = re.subn(r'<p><img src="figures/([^"]+\.svg)"[^>]*/?></p>\s*<p><em>(.*?)</em></p>', figure, out, flags=re.S)
    expected = len(re.findall(r"^!\[", body, re.M))
    if n != expected:
        sys.exit(f"{n} figures inlined, {expected} in the markdown")
    out, nav = add_toc(out)
    i = out.find("</h1>")
    j = out.find("</p>", i) + len("</p>") if i >= 0 else 0
    out = out[:j] + "\n" + nav + out[j:]
    meta = (f'<div class="docmeta"><b>平易版</b> · {html.escape(fields.get("date", ""))}<br>'
            f'合わせた論文の本文（版 1.1）：{html.escape(fields["synced_text_date"])} の <code>{html.escape(os.path.basename(fields["file"]))}</code>、'
            f'SHA-256 <code>{fields["synced_to_sha256"]}</code><br>'
            f'状態：{html.escape(fields.get("status", ""))}<br>'
            f'検討と確認：{html.escape(fields.get("review", ""))}<br>'
            f'この平易版と論文が食い違うときは、論文が優先します。</div>')
    title = html.escape(fields.get("title", ""))
    doc = (f'<!DOCTYPE html>\n<html lang="ja">\n<head>\n<meta charset="utf-8">\n'
           f'<meta name="viewport" content="width=device-width, initial-scale=1">\n<title>{title}</title>\n'
           f'<style>{CSS}</style>\n</head>\n<body>\n<article>\n{meta}\n{out}\n</article>\n</body>\n</html>\n')
    path = os.path.join(HERE, "plain_ja.html")
    with open(path, "w") as f:
        f.write(doc)
    print(f"plain_ja.html: {len(doc.encode())} bytes, {n} figures inlined")


if __name__ == "__main__":
    make_figures()
    build_html()

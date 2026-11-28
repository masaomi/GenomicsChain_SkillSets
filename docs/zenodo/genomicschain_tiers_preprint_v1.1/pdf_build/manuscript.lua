-- manuscript.lua — pandoc Lua filter for the GenomicsChain preprint PDF build.
--
-- Invariants:
--   * Never adds, removes or rewrites words of the source. Every change is
--     typographic: where a block sits, how wide a column is, where a line may
--     break, which font size a table uses.
--   * Headings keep the numbers written in the Markdown; LaTeX adds none
--     (the template sets secnumdepth to -\maxdimen).
--   * Everything is derived from the Markdown so that a rebuild after an edit
--     needs no change here.
--
-- Passes, in order:
--   1. tables  — column widths from cell text, font size, landscape for wide
--                tables (a "**Table N. ...**" paragraph directly before a
--                landscape table moves onto the landscape page with it).
--   2. inlines — code spans with break points, code blocks as breakable
--                Verbatim, SVG figures to the PDFs built beside the .tex,
--                "doi:10.x" text made a link (text unchanged), and the
--                "--flag" spellings that pandoc's smart typography turned
--                into en dashes put back.
--   3. document — title, running head, PDF metadata, heading levels, the
--                title block, the page break after the abstract.

local stringify = pandoc.utils.stringify

------------------------------------------------------------------------
-- Layout constants (characters per line of the text block, measured for
-- Libertinus Serif at the template's geometry; used only to apportion
-- table columns, so an approximation is enough).
------------------------------------------------------------------------
local CHARS = {
  normal    = 92,   -- 11 pt, portrait
  small     = 102,  -- 10 pt, portrait
  footnote_portrait = 114,  -- 9 pt, portrait
  footnote  = 160,  -- 9 pt, landscape
}
local CODE_WEIGHT = 1.25   -- a monospace character is wider than a serif one
local PAD_CHARS = 2.2      -- 2 * \tabcolsep, in characters
local LANDSCAPE_MIN_COLS = 6
local LANDSCAPE_ROW_TEXT = 2.5  -- landscape only if an average row holds 2.5 lines of text
local SHORT_COL = 12       -- a column whose longest cell is this short never wraps
local HEAD_WEIGHT = 1.12   -- header cells are bold
local LONG_WORD = 14       -- plain words longer than this get break points
local WORD_BREAK_CLASS = "[_/=%.]"

------------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------------
local function latex_escape(s)
  local map = {
    ['\\'] = '\\textbackslash{}', ['{'] = '\\{', ['}'] = '\\}',
    ['$'] = '\\$', ['&'] = '\\&', ['#'] = '\\#', ['%'] = '\\%',
    ['_'] = '\\_', ['^'] = '\\textasciicircum{}', ['~'] = '\\textasciitilde{}',
    ['<'] = '\\textless{}', ['>'] = '\\textgreater{}',
    ['"'] = '\\textquotedbl{}', ["'"] = '\\textquotesingle{}',
    ['`'] = '\\textasciigrave{}', ['|'] = '\\textbar{}',
  }
  return (s:gsub('[\\{}$&#%%_%^~<>"\'`|]', map))
end

-- Characters after which a code span may break at almost no cost.
local BREAK_AFTER = {
  ['/'] = true, ['.'] = true, ['_'] = true, ['-'] = true, [':'] = true,
  [','] = true, [';'] = true, ['='] = true, ['|'] = true, ['&'] = true,
  [')'] = true, [']'] = true, ['}'] = true, ['+'] = true, ['>'] = true,
  ['@'] = true, ['\u{2026}'] = true,
}

-- \texttt with break points: \cbr after punctuation, \cbw inside long
-- alphanumeric runs (hashes, identifiers). Both are penalties, not hyphens,
-- so a broken identifier never gains a character.
local function code_latex(text)
  local out = {}
  local run = 0
  local prev_dash = false
  for _, cp in utf8.codes(text) do
    local ch = utf8.char(cp)
    local alnum = ch:match('^[%w]$') ~= nil
    if alnum then
      if run >= 6 then out[#out + 1] = '\\cbw{}' end
      run = run + 1
    else
      run = 0
    end
    if ch == '-' and prev_dash then out[#out + 1] = '{}' end
    out[#out + 1] = latex_escape(ch)
    prev_dash = (ch == '-')
    if BREAK_AFTER[ch] then out[#out + 1] = '\\cbr{}' end
  end
  local plain = latex_escape(text):gsub('%-%-', '-{}-')
  return '\\texorpdfstring{\\texttt{' .. table.concat(out) .. '}}{' .. plain .. '}'
end

-- Weighted length of a list of blocks or inlines, and its longest word that
-- cannot break (plain words only: code spans and URLs get break points).
local function breakable_word(t)
  -- URLs (xurl breaks them anywhere) and DOIs (break points added below)
  return t:match('^%(?https?://') or t:match('^doi:10%.')
end

local function measure(content)
  local len, longest = 0, 0
  pandoc.Div(content):walk({
    Str = function(s)
      local n = utf8.len(s.text) or #s.text
      len = len + n
      if not breakable_word(s.text) then
        local piece = n
        if n > LONG_WORD then
          piece = 0
          for p in s.text:gmatch("[^_/=%.]*[_/=%.]?") do
            local m = utf8.len(p) or #p
            if m > piece then piece = m end
          end
        end
        if piece > longest then longest = piece end
      end
    end,
    Space = function() len = len + 1 end,
    SoftBreak = function() len = len + 1 end,
    Code = function(c) len = len + (utf8.len(c.text) or #c.text) * CODE_WEIGHT end,
  })
  return len, longest
end

local function is_table_caption(block)
  return block and block.t == 'Para' and block.content[1]
    and block.content[1].t == 'Strong'
    and stringify(block.content[1]):match('^Table%s') ~= nil
end

------------------------------------------------------------------------
-- Pass 1: tables
------------------------------------------------------------------------
local function layout_table(tbl)
  local ncols = #tbl.colspecs
  local maxlen, total, minword, nrows = {}, {}, {}, 0
  for j = 1, ncols do maxlen[j], total[j], minword[j] = 0, 0, 0 end

  local function scan_rows(rows, is_head)
    for _, row in ipairs(rows) do
      if not is_head then nrows = nrows + 1 end
      local j = 1
      for _, cell in ipairs(row.cells) do
        if j > ncols then break end
        local len, longest = measure(cell.contents)
        if is_head then longest = longest * HEAD_WEIGHT end
        if not is_head then
          if len > maxlen[j] then maxlen[j] = len end
          total[j] = total[j] + len
        end
        if longest > minword[j] then minword[j] = longest end
        j = j + (cell.col_span or 1)
      end
    end
  end
  scan_rows(tbl.head.rows, true)
  for _, body in ipairs(tbl.bodies) do scan_rows(body.body, false) end
  if nrows == 0 then nrows = 1 end

  local natural = 0
  for j = 1, ncols do natural = natural + math.max(maxlen[j], minword[j]) + PAD_CHARS end

  -- Size and orientation, smallest change first:
  --   fits at body size            -> as it is (natural column widths)
  --   fits at 10 pt                -> 10 pt, natural widths
  --   6+ columns and a lot of text -> landscape, 9 pt, apportioned widths
  --   6+ columns otherwise         -> portrait, 9 pt, apportioned widths
  --   otherwise                    -> portrait, 10 pt, apportioned widths
  -- Apportioned widths always sum to the line, so a table cannot overflow
  -- except through a word longer than its column.
  local row_text = 0
  for j = 1, ncols do row_text = row_text + total[j] / nrows end
  local layout = { size = nil, landscape = false }
  if natural <= CHARS.normal then return layout end
  if natural <= CHARS.small then layout.size = 'small'; return layout end
  local many = ncols >= LANDSCAPE_MIN_COLS
  layout.landscape = many and row_text > LANDSCAPE_ROW_TEXT * CHARS.small
  layout.size = many and 'footnotesize' or 'small'
  local line = layout.landscape and CHARS.footnote
    or (many and CHARS.footnote_portrait or CHARS.small)
  local avail = line - PAD_CHARS * ncols

  -- Each column gets a share of the line in proportion to the square root
  -- of its average cell length (which evens out row heights), but never less than its
  -- longest unbreakable word (or, for a column of short cells, its longest
  -- cell, so that it never wraps), and never more than its longest cell.
  local lo, hi, desire, width, fixed = {}, {}, {}, {}, {}
  for j = 1, ncols do
    local avg = total[j] / nrows
    lo[j] = math.max(minword[j] + 0.6, (maxlen[j] <= SHORT_COL) and (maxlen[j] + 0.6) or 0, 3)
    hi[j] = math.max(maxlen[j] + 0.6, lo[j])
    desire[j] = math.sqrt(math.max(avg, 1))
  end
  local again = true
  while again do
    again = false
    local left, dsum = avail, 0
    for j = 1, ncols do
      if fixed[j] then left = left - width[j] else dsum = dsum + desire[j] end
    end
    -- fix the columns that hit their floor first, then those that hit
    -- their ceiling; one kind per round keeps the shares consistent
    for _, kind in ipairs({ 'lo', 'hi' }) do
      for j = 1, ncols do
        if not fixed[j] then
          local share = left * desire[j] / dsum
          if kind == 'lo' and share < lo[j] then
            width[j], fixed[j], again = lo[j], true, true
          elseif kind == 'hi' and share > hi[j] then
            width[j], fixed[j], again = hi[j], true, true
          else
            width[j] = share
          end
        end
      end
      if again then break end
    end
  end
  local sum = 0
  for j = 1, ncols do sum = sum + width[j] end
  for j = 1, ncols do
    tbl.colspecs[j] = { tbl.colspecs[j][1], width[j] / sum }
  end
  return layout
end

local function is_table_note(block)
  return block and block.t == "Para" and block.content[1]
    and block.content[1].t == "Emph"
end

-- caption: the "**Table N. ...**" paragraph before the table, if any;
-- note: an italic paragraph right after a landscape table (its note), kept
-- on the landscape page with it. Landscape pages carry no line numbers: the
-- page footer stays at the portrait bottom, which there is the left margin.
local function wrap_table(tbl, caption, note, layout)
  local out = pandoc.List()
  if layout.landscape then out:insert(pandoc.RawBlock("latex", "\\begin{landscape}\\nolinenumbers")) end
  if caption then
    -- The caption paragraph becomes the longtable caption (label hidden:
    -- the text already says "Table N."), so it cannot be left at the foot
    -- of a page with its table on the next one. Its words are unchanged.
    tbl.caption = { long = pandoc.Blocks({ pandoc.Plain(caption.content) }) }
  end
  out:insert(pandoc.RawBlock("latex", "\\begingroup\\tablebody" ..
    (layout.size and ("\\" .. layout.size) or "")))
  out:insert(tbl)
  out:insert(pandoc.RawBlock("latex", "\\endgroup"))
  if note then out:insert(note) end
  if layout.landscape then out:insert(pandoc.RawBlock("latex", "\\end{landscape}\\linenumbers")) end
  return out
end

local tables_pass = {
  Blocks = function(blocks)
    local out = pandoc.List()
    local i = 1
    while i <= #blocks do
      local b = blocks[i]
      if b.t == "Table" then
        local layout = layout_table(b)
        local caption, note = nil, nil
        if is_table_caption(out[#out]) then caption = out:remove() end
        if layout.landscape and is_table_note(blocks[i + 1]) then
          note = blocks[i + 1]
          i = i + 1
        end
        out:extend(wrap_table(b, caption, note, layout))
      else
        out:insert(b)
      end
      i = i + 1
    end
    return out
  end,
}

------------------------------------------------------------------------
-- Pass 2: inlines, code blocks, figures
------------------------------------------------------------------------

-- Words written "--word" in the source outside code (command-line flags in
-- prose). pandoc's smart typography turns "--" into an en dash; these are
-- put back. Only words that the source spells with "--" are touched.
local function source_double_dash_words()
  local words = {}
  for _, path in ipairs(PANDOC_STATE.input_files or {}) do
    local f = io.open(path, 'r')
    if f then
      local text = f:read('a'); f:close()
      text = text:gsub('\n```.-\n```', '\n'):gsub('`[^`\n]*`', '')
      for w in text:gmatch('%-%-([%a][%w_%-]*)') do words[w] = true end
    end
  end
  return words
end
local DD_WORDS = source_double_dash_words()

local function fix_str(s)
  -- en dash directly before a word the source spelled with "--"
  local pre, word, post = s.text:match('^(.-)\u{2013}([%a][%w_%-]*)(.*)$')
  if word and DD_WORDS[word] and (pre == '' or pre:match('[%(%[]$')) then
    s.text = pre .. '--' .. word .. post
  end
  -- doi:10.xxx -> link to https://doi.org/10.xxx, visible text unchanged,
  -- with break points after "/", "." and "-" so a long DOI cannot overflow
  local doi, trail = s.text:match('^doi:(10%.%S-)([%.,;%)]*)$')
  if doi then
    local parts = pandoc.List()
    for piece in ('doi:' .. doi):gmatch('[^/%.%-]*[/%.%-]?') do
      if piece ~= '' then
        if #parts > 0 then parts:insert(pandoc.RawInline('latex', '\\cbr{}')) end
        parts:insert(pandoc.Str(piece))
      end
    end
    local link = pandoc.Link(parts, 'https://doi.org/' .. doi)
    if trail ~= '' then return { link, pandoc.Str(trail) } end
    return link
  end
  -- long plain words with "_", "/", "=" or "." inside (identifiers and
  -- host/path names written without backticks): break points after them
  if (utf8.len(s.text) or #s.text) > LONG_WORD and not breakable_word(s.text)
     and s.text:find(WORD_BREAK_CLASS .. ".") then
    local parts = pandoc.List()
    local buf = {}
    local n = utf8.len(s.text)
    local k = 0
    for _, cp in utf8.codes(s.text) do
      local ch = utf8.char(cp)
      k = k + 1
      buf[#buf + 1] = ch
      if k < n and ch:match("^" .. WORD_BREAK_CLASS .. "$") then
        parts:insert(pandoc.Str(table.concat(buf)))
        parts:insert(pandoc.RawInline('latex', '\\cbr{}'))
        buf = {}
      end
    end
    if #buf > 0 then parts:insert(pandoc.Str(table.concat(buf))) end
    return parts
  end
  return s
end

local inlines_pass = {
  Str = fix_str,
  Code = function(c) return pandoc.RawInline('latex', code_latex(c.text)) end,
  CodeBlock = function(cb)
    return pandoc.RawBlock('latex', '\\begin{CodeBlock}\n' .. cb.text .. '\n\\end{CodeBlock}')
  end,
  Image = function(img)
    if img.src:match('%.svg$') then
      img.src = img.src:gsub('%.svg$', '.pdf')
    end
    img.attributes.width = '100%'
    return img
  end,
}


------------------------------------------------------------------------
-- Pass 0: metadata, read from the title block before anything is changed
--   title     the first level-1 heading
--   author    the first segment of the byline ("Name · ORCID … · …");
--             a supplement without a byline gets the main paper's author
--             from build_pdf.rb (metadata fallback-author)
--   subject   the first paragraph after the title (its first sentence if long)
--   keywords  the paragraph that begins "**Keywords:**"
-- PDF strings are passed as raw text so that "—" stays one character.
------------------------------------------------------------------------
local function first_sentence(s)
  if (utf8.len(s) or #s) <= 240 then return s end
  local cut = s:find('%. ')
  if cut then return s:sub(1, cut) end
  return s
end

local function short_title(t)
  local q = t:find('?', 1, true)
  local c = t:find(':', 1, true)
  if q and (not c or q < c) then return t:sub(1, q) end
  if c then return t:sub(1, c - 1) end
  return t
end

local function pdf_string(s)
  return pandoc.MetaInlines({ pandoc.RawInline('latex', latex_escape(s)) })
end

local meta_pass = {
  Pandoc = function(doc)
    local title, author, subject, keywords
    local after_title = false
    for _, b in ipairs(doc.blocks) do
      if b.t == 'Header' then
        if b.level == 1 and not title then
          title = b.content
          after_title = true
        elseif stringify(b.content):match('^%d+%.') then
          break  -- the title block and abstract are over
        end
      elseif b.t == 'Para' and title then
        local s = stringify(b)
        if after_title then subject = first_sentence(s); after_title = false end
        if not author and s:find('\u{00B7}', 1, true) then
          author = s:match('^%s*(.-)%s*\u{00B7}')
        end
        if b.content[1] and b.content[1].t == 'Strong'
           and stringify(b.content[1]):match('^Keywords') then
          keywords = s:gsub('^Keywords:%s*', ''):gsub('%.%s*$', '')
        end
      end
    end
    local m = doc.meta
    if not author and m['fallback-author'] then author = stringify(m['fallback-author']) end
    local plain_title = title and stringify(title) or ''
    if title then m.title = pandoc.MetaInlines(title) end
    m.pdftitle = pdf_string(plain_title)
    m.pdfauthor = pdf_string(author or '')
    m.pdfsubject = pdf_string(subject or '')
    m.pdfkeywords = pdf_string(keywords or '')
    if not m.shorttitle then m.shorttitle = pandoc.MetaString(short_title(plain_title)) end
    return doc
  end,
}

------------------------------------------------------------------------
-- Pass 3: structure — title out of the body, heading levels, title block,
-- page break after the abstract, no break points inside headings
------------------------------------------------------------------------
local function strip_breaks(inlines)
  return inlines:walk({
    RawInline = function(r) if r.text == '\\cbr{}' then return {} end end,
  })
end

local structure_pass = {
  Pandoc = function(doc)
    local blocks = doc.blocks
    local out = pandoc.List()
    local title_seen, numbered_seen, in_titleblock = false, false, false
    local function close_titleblock()
      if in_titleblock then
        out:insert(pandoc.RawBlock('latex', '\\end{titleblock}'))
        in_titleblock = false
      end
    end

    for i, b in ipairs(blocks) do
      if b.t == 'Header' and b.level == 1 then
        close_titleblock()
        if not title_seen then
          title_seen = true  -- printed by the template from metadata
          out:insert(pandoc.RawBlock('latex', '\\begin{titleblock}'))
        else
          -- a second title (Supplementary S1 carries the note's own title)
          local content = strip_breaks(b.content)
          local tex = pandoc.write(pandoc.Pandoc({ pandoc.Plain(content) }), 'latex')
          out:insert(pandoc.RawBlock('latex', '\\begin{titleblock}\\secondtitle{' ..
            tex .. '}{' .. latex_escape(stringify(content)) .. '}'))
        end
        in_titleblock = true
      elseif b.t == 'Header' then
        close_titleblock()
        b.level = b.level - 1
        b.content = strip_breaks(b.content)
        if stringify(b.content):match('^%d+%.') then numbered_seen = true end
        out:insert(b)
      elseif b.t == 'HorizontalRule' then
        close_titleblock()
        local nxt = blocks[i + 1]
        if not numbered_seen and nxt and nxt.t == 'Header'
           and stringify(nxt.content):match('^%d+%.') then
          out:insert(pandoc.RawBlock('latex', '\\clearpage'))  -- main text on a new page
        else
          out:insert(b)
        end
      else
        out:insert(b)
      end
    end
    close_titleblock()
    doc.blocks = out
    return doc
  end,
}

return { meta_pass, tables_pass, inlines_pass, structure_pass }

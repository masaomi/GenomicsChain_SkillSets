#!/usr/bin/env ruby
# frozen_string_literal: true

# build_pdf.rb — build the preprint and its three supplements as PDFs.
#
#   ruby build_pdf.rb            # all four documents
#   ruby build_pdf.rb preprint   # one document (name without .md)
#
# Pipeline: SVG -> PDF (rsvg-convert), Markdown -> LaTeX (pandoc, with
# manuscript.lua and manuscript.latex from this folder), LaTeX -> PDF
# (xelatex, run until cross-references settle). The PDFs and build_info.json
# are written beside this script; intermediate files go to build/.
#
# The Markdown is read, never written. The SHA-256 of every input, the tool
# versions and the font files are recorded in build_info.json.
#
# Reproducibility: SOURCE_DATE_EPOCH (and FORCE_SOURCE_DATE=1) are set for
# every tool, so the PDFs carry a fixed date. If SOURCE_DATE_EPOCH is not set
# in the environment, the input file's modification time is used.

require 'digest'
require 'fileutils'
require 'json'
require 'open3'
require 'time'

HERE   = File.expand_path(__dir__)
SRC    = File.expand_path('..', HERE)
BUILD  = File.join(HERE, 'build')
FIGOUT = File.join(BUILD, 'figures')

DOCUMENTS = %w[preprint supplementary_S1_zkvm supplementary_S2_survey supplementary_S3_medrxiv].freeze
MAIN_DOCUMENT = 'preprint'

FILTER   = File.join(HERE, 'manuscript.lua')
TEMPLATE = File.join(HERE, 'manuscript.latex')

# pandoc's Markdown with the extensions that could reinterpret this text
# switched off: no citation syntax (@@ZENODO_DOI@@), no raw HTML or TeX, no
# $-math, no ^/~ super/subscript, no YAML blocks; bare URLs become links.
PANDOC_FROM = %w[
  markdown +autolink_bare_uris -citations -raw_html -raw_tex
  -tex_math_dollars -superscript -subscript -yaml_metadata_block
].join

FONT_FILES = %w[
  LibertinusSerif-Regular.otf LibertinusSerif-Bold.otf LibertinusSerif-Italic.otf
  LibertinusSerif-BoldItalic.otf LibertinusSans-Regular.otf LibertinusSans-Bold.otf
  LibertinusSans-Italic.otf DejaVuSansMono.ttf DejaVuSansMono-Bold.ttf
  DejaVuSansMono-Oblique.ttf DejaVuSansMono-BoldOblique.ttf
  texgyreheros-regular.otf texgyreheros-bold.otf DejaVuSans.ttf
].freeze

def tool(name, *fallbacks)
  env = ENV["#{name.upcase.tr('-', '_')}_BIN"]
  return env if env && File.executable?(env)

  ENV.fetch('PATH', '').split(File::PATH_SEPARATOR).each do |dir|
    path = File.join(dir, name)
    return path if File.executable?(path)
  end
  fallbacks.find { |f| File.executable?(f) } || abort("build_pdf: #{name} not found")
end

PANDOC  = tool('pandoc', '/opt/homebrew/bin/pandoc', '/usr/local/bin/pandoc')
XELATEX = tool('xelatex', '/Library/TeX/texbin/xelatex')
RSVG    = tool('rsvg-convert', '/opt/homebrew/bin/rsvg-convert')
KPSE    = tool('kpsewhich', '/Library/TeX/texbin/kpsewhich')

def sha256(path) = Digest::SHA256.file(path).hexdigest

def run!(cmd, chdir: HERE, env: {})
  out, status = Open3.capture2e(env, *cmd, chdir: chdir)
  return out if status.success?

  warn out.lines.last(40).join
  abort "build_pdf: failed: #{cmd.join(' ')}"
end

def first_line(cmd) = Open3.capture2e(*cmd).first.lines.first.to_s.strip

def epoch_for(path)
  (ENV['SOURCE_DATE_EPOCH'] || File.mtime(path).to_i).to_s
end

def date_env(epoch) = { 'SOURCE_DATE_EPOCH' => epoch, 'FORCE_SOURCE_DATE' => '1' }

# The author named in the main paper's byline ("Name · ORCID … · …"), used
# only as PDF metadata for a supplement whose own title block names none.
def main_author
  text = File.read(File.join(SRC, "#{MAIN_DOCUMENT}.md"))
  head = text.split(/^## /, 2).first
  line = head.lines.find { |l| l.include?(' · ') } or return nil
  line.split(' · ').first.gsub(/[*_]/, '').strip
end

# The SVGs ask for "Helvetica, Arial, sans-serif" and "Menlo, monospace".
# Left to the system, rsvg-convert takes whatever the machine has (on macOS:
# Helvetica, Arial, Hiragino Sans for missing glyphs, partly as Type 3 fonts).
# A private fontconfig file that sees only TeX Live's TeX Gyre Heros and
# DejaVu fonts makes the figure PDFs the same on any machine with TeX Live.
def figure_font_env
  dirs = %w[texgyreheros-regular.otf DejaVuSans.ttf].map do |f|
    path = Open3.capture2(KPSE, f).first.strip
    abort "build_pdf: TeX Live font #{f} not found" if path.empty?
    File.dirname(path)
  end
  conf = File.join(BUILD, 'fonts.conf')
  sans = '<prefer><family>TeX Gyre Heros</family><family>DejaVu Sans</family></prefer>'
  mono = '<prefer><family>DejaVu Sans Mono</family></prefer>'
  File.write(conf, <<~XML)
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <!-- written by build_pdf.rb: figure text uses TeX Live fonts only -->
    <fontconfig>
    #{dirs.uniq.map { |d| "  <dir>#{d}</dir>" }.join("\n")}
      <cachedir>#{File.join(BUILD, 'fontconfig-cache')}</cachedir>
    #{%w[Helvetica Arial sans-serif].map { |f| "  <alias binding=\"strong\"><family>#{f}</family>#{sans}</alias>" }.join("\n")}
    #{%w[Menlo monospace].map { |f| "  <alias binding=\"strong\"><family>#{f}</family>#{mono}</alias>" }.join("\n")}
    </fontconfig>
  XML
  { 'FONTCONFIG_FILE' => conf, 'PANGOCAIRO_BACKEND' => 'fc' }
end

def convert_figures
  FileUtils.mkdir_p(FIGOUT)
  font_env = figure_font_env
  Dir[File.join(SRC, 'figures', '*.svg')].sort.map do |svg|
    pdf = File.join(FIGOUT, File.basename(svg, '.svg') + '.pdf')
    run!([RSVG, '-f', 'pdf', '-o', pdf, svg], env: date_env(epoch_for(svg)).merge(font_env))
    { 'svg' => "figures/#{File.basename(svg)}", 'svg_sha256' => sha256(svg),
      'pdf' => "build/figures/#{File.basename(pdf)}", 'pdf_sha256' => sha256(pdf) }
  end
end

def check_figure_references(md_path)
  File.read(md_path).scan(/!\[[^\]]*\]\(([^)\s]+)\)/).flatten.each do |ref|
    next if File.exist?(File.join(SRC, ref))

    abort "build_pdf: #{File.basename(md_path)} references a missing figure: #{ref}"
  end
end

def log_findings(log)
  missing = log.scan(/^Missing character: There is no (.+?) in font (.+?)!$/).uniq
  overfull = log.scan(/^Overfull \\hbox \(([\d.]+)pt too wide\)[^\n]*lines? (\d+)/)
               .map { |pt, line| [pt.to_f, line.to_i] }
  {
    'pages' => log[/Output written on .*?\((\d+) pages?/m, 1].to_i,
    'missing_characters' => missing.map { |c, f| "#{c} in #{f}" },
    'overfull_hboxes' => overfull.size,
    'overfull_hboxes_over_2pt' => overfull.count { |pt, _| pt > 2.0 },
    'max_overfull_pt' => overfull.map(&:first).max || 0.0,
  }
end

def build_document(name, fallback_author)
  md = File.join(SRC, "#{name}.md")
  abort "build_pdf: missing input #{md}" unless File.exist?(md)
  check_figure_references(md)
  epoch = epoch_for(md)
  tex = File.join(BUILD, "#{name}.tex")

  cmd = [PANDOC, md, '--from', PANDOC_FROM, '--to', 'latex', '--standalone',
         '--template', TEMPLATE, '--lua-filter', FILTER, '--wrap=preserve',
         '--output', tex]
  cmd += ['--metadata', "fallback-author=#{fallback_author}"] if fallback_author
  run!(cmd, env: date_env(epoch))

  log = ''
  4.times do |pass|
    run!([XELATEX, '-interaction=nonstopmode', '-halt-on-error', '-file-line-error',
          "#{name}.tex"], chdir: BUILD, env: date_env(epoch))
    log = File.read(File.join(BUILD, "#{name}.log"), encoding: 'UTF-8', invalid: :replace)
    break if pass.positive? && log !~ /Rerun to get|Label\(s\) may have changed|undefined references/
  end

  pdf = File.join(HERE, "#{name}.pdf")
  FileUtils.cp(File.join(BUILD, "#{name}.pdf"), pdf)
  {
    'name' => name,
    'input' => "#{name}.md",
    'input_sha256' => sha256(md),
    'input_bytes' => File.size(md),
    'source_date_epoch' => epoch.to_i,
    'output' => "#{name}.pdf",
    'output_sha256' => sha256(pdf),
    'output_bytes' => File.size(pdf),
  }.merge(log_findings(log))
end

def tool_versions
  {
    'ruby' => RUBY_DESCRIPTION,
    'pandoc' => first_line([PANDOC, '--version']),
    'xelatex' => first_line([XELATEX, '--version']),
    'rsvg-convert' => first_line([RSVG, '--version']),
  }
end

def font_files
  FONT_FILES.to_h do |f|
    path = Open3.capture2(KPSE, f).first.strip
    [f, path.empty? ? 'NOT FOUND' : sha256(path)]
  end
end

# ---- main -------------------------------------------------------------------
wanted = ARGV.empty? ? DOCUMENTS : ARGV.map { |a| File.basename(a, '.md') }
unknown = wanted - DOCUMENTS
abort "build_pdf: unknown document(s): #{unknown.join(', ')}" unless unknown.empty?

FileUtils.mkdir_p(BUILD)
figures = convert_figures
author = main_author

info_path = File.join(HERE, 'build_info.json')
previous = File.exist?(info_path) ? JSON.parse(File.read(info_path)) : {}
documents = (previous['documents'] || []).to_h { |d| [d['name'], d] }

wanted.each do |name|
  $stdout.puts "building #{name} ..."
  fallback = name == MAIN_DOCUMENT ? nil : author
  documents[name] = build_document(name, fallback).merge('built_at_utc' => Time.now.utc.iso8601)
  d = documents[name]
  $stdout.puts format('  %-28s %4d pages  missing glyphs: %d  overfull boxes: %d (>2pt: %d, max %.1fpt)',
                      d['output'], d['pages'], d['missing_characters'].size,
                      d['overfull_hboxes'], d['overfull_hboxes_over_2pt'], d['max_overfull_pt'])
end

info = {
  'built_at_utc' => Time.now.utc.iso8601,
  'command' => "ruby #{File.basename(__FILE__)}#{ARGV.empty? ? '' : ' ' + ARGV.join(' ')}",
  'pandoc_from' => PANDOC_FROM,
  'documents' => DOCUMENTS.filter_map { |n| documents[n] },
  'figures' => figures,
  'pipeline_files' => [File.basename(__FILE__), File.basename(FILTER), File.basename(TEMPLATE)]
                        .to_h { |f| [f, sha256(File.join(HERE, f))] },
  'tools' => tool_versions,
  'font_files_sha256' => font_files,
}
File.write(info_path, JSON.pretty_generate(info) + "\n")
$stdout.puts "wrote #{info_path}"

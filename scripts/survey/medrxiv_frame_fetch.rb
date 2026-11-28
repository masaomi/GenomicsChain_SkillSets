# Build the medRxiv survey frame — fetch and summarise only, NO draw.
# Same construction as frame_fetch.rb (bioRxiv Q3): page the window over all categories,
# keep one category, de-dup by DOI keeping the highest version in the window, drop
# withdrawn works. The seed and the draw are registered on chain only after this summary
# exists, so the frame hash is fixed before anyone knows which papers a seed would pick.
#
#   FROM=2025-01-01 TO=2025-12-31 CACHE_DIR=survey_medrxiv_2025/pagecache \
#     ruby medrxiv_frame_fetch.rb survey_medrxiv_2025/frame_summary.json survey_medrxiv_2025/frame_eligible.json
require 'json'
require 'digest'
require 'fileutils'

SERVER = 'medrxiv'
CATEGORY = 'genetic and genomic medicine'
FROM = ENV.fetch('FROM'); TO = ENV.fetch('TO'); CACHE = ENV.fetch('CACHE_DIR')
out = ARGV[0] or abort 'usage: ruby medrxiv_frame_fetch.rb OUT_SUMMARY.json OUT_ELIGIBLE.json'
out_eligible = ARGV[1] or abort 'usage: ruby medrxiv_frame_fetch.rb OUT_SUMMARY.json OUT_ELIGIBLE.json'
FileUtils.mkdir_p(CACHE)

def fetch_page(cursor)
  cached = File.join(CACHE, "page_#{cursor}.json")
  return JSON.parse(File.read(cached)) if File.exist?(cached)
  url = "https://api.biorxiv.org/details/#{SERVER}/#{FROM}/#{TO}/#{cursor}"
  40.times do |i|
    raw = `curl -s --max-time 60 "#{url}"`
    begin
      j = JSON.parse(raw)
      if j['messages']&.first
        File.write(cached, JSON.generate(j))
        return j
      end
    rescue JSON::ParserError
    end
    sleep [0.5 * (i + 1), 3.0].min
  end
  nil
end

def category_frame(records)
  by_doi = {}
  records.select { |r| r['category'].to_s.strip.downcase == CATEGORY }.each do |r|
    by_doi[r['doi'].to_s] = r if by_doi[r['doi'].to_s].nil? || r['version'].to_i > by_doi[r['doi'].to_s]['version'].to_i
  end
  by_doi.values.sort_by { |r| [r['date'].to_s, r['doi'].to_s] }
end

all = []; cursor = 0; total = nil; started = Time.now
loop do
  j = fetch_page(cursor) or abort "ABORT: page #{cursor} failed after retries (#{cursor}/#{total || '?'}); re-run resumes from cache"
  total ||= j['messages'].first['total'].to_i
  got = j['collection'] || []
  all.concat(got); cursor += got.size
  warn "#{cursor}/#{total} records (#{((Time.now - started) / 60).round(1)} min)" if (cursor / 100) % 20 == 0
  break if got.empty? || cursor >= total
  sleep 0.3
end
abort "ABORT: incomplete (#{cursor}/#{total})" if cursor < total

frame = category_frame(all)
withdrawn = ->(r) { r['type'].to_s == 'withdrawn' || r['title'].to_s.start_with?('WITHDRAWN') }
wd = frame.select { |r| withdrawn.call(r) }
eligible = frame.reject { |r| withdrawn.call(r) }

summary = {
  'source' => "bioRxiv API details/#{SERVER}", 'category' => CATEGORY, 'window' => { 'from' => FROM, 'to' => TO },
  'records_fetched' => all.size, 'api_total' => total, 'fetch_minutes' => ((Time.now - started) / 60).round(1),
  'frame_size_deduped' => frame.size,
  'frame_doi_sha256' => Digest::SHA256.hexdigest(frame.map { |r| r['doi'] }.sort.join(',')),
  'excluded_withdrawn' => wd.size,
  'eligible' => eligible.size,
  'eligible_doi_sha256' => Digest::SHA256.hexdigest(eligible.map { |r| r['doi'] }.sort.join(',')),
  'jatsxml_missing' => eligible.count { |r| r['jatsxml'].to_s.empty? },
}
File.write(out_eligible, JSON.pretty_generate(eligible) + "\n")
File.write(out, JSON.pretty_generate(summary) + "\n")
puts JSON.generate(summary)

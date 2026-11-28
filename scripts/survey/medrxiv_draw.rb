# Draw for the medRxiv 2025 stratum (sampling pre-registration medRxiv 2025 v1.0).
#
# Rebuilds the frame from the cached API pages exactly as medrxiv_frame_fetch.rb did, refuses unless
# the frame and eligible-list hashes equal the registered ones, orders eligible works by [date, doi],
# shuffles with the registered seed, and writes the whole order plus the launch items (positions
# 1..N_LAUNCH). Counting rule: the reported set is the first 1000 valid positions in draw order.
#
#   SEED=<registered> N_LAUNCH=1020 ruby medrxiv_draw.rb
require 'json'
require 'digest'

ROOT = File.dirname(File.expand_path(__FILE__))
MX = File.join(ROOT, 'survey_medrxiv_2025')
CATEGORY = 'genetic and genomic medicine'
FRAME_HASH = 'eedc23a6fdf814ae766454f10834ee87f84b9db38dbfe90b7f268d5b71b9b494'
ELIGIBLE_HASH = 'eedc23a6fdf814ae766454f10834ee87f84b9db38dbfe90b7f268d5b71b9b494'
SEED = Integer(ENV.fetch('SEED')); N_LAUNCH = Integer(ENV.fetch('N_LAUNCH'))

def frame_of(pages)
  by_doi = {}
  pages.flat_map { |f| JSON.parse(File.read(f))['collection'] || [] }
       .select { |r| r['category'].to_s.strip.downcase == CATEGORY }.each do |r|
    by_doi[r['doi'].to_s] = r if by_doi[r['doi'].to_s].nil? || r['version'].to_i > by_doi[r['doi'].to_s]['version'].to_i
  end
  by_doi.values.sort_by { |r| [r['date'].to_s, r['doi'].to_s] }
end
hash_of = ->(rs) { Digest::SHA256.hexdigest(rs.map { |r| r['doi'] }.sort.join(',')) }

frame = frame_of(Dir.glob(File.join(MX, 'pagecache', 'page_*.json')))
abort "frame hash mismatch: #{hash_of.(frame)}" unless hash_of.(frame) == FRAME_HASH
withdrawn = ->(r) { r['type'].to_s == 'withdrawn' || r['title'].to_s.start_with?('WITHDRAWN') }
eligible = frame.reject { |r| withdrawn.call(r) }
abort "eligible hash mismatch: #{hash_of.(eligible)}" unless hash_of.(eligible) == ELIGIBLE_HASH

order = eligible.shuffle(random: Random.new(SEED)).each_with_index.map do |r, i|
  landing = "https://www.medrxiv.org/content/#{r['doi']}v#{r['version']}"
  { 'canonical_id' => r['doi'].to_s, 'doi' => r['doi'], 'kind' => 'doi', 'title' => r['title'], 'date' => r['date'],
    'version' => r['version'], 'category' => r['category'], 'jatsxml' => r['jatsxml'],
    'landing_url' => landing, 'institution' => r['author_corresponding_institution'],
    'idx' => i + 1, 'safe_id' => r['doi'].to_s.tr('/', '_') }
end
File.write(File.join(MX, 'medrxiv_order.json'), JSON.pretty_generate(order) + "\n")
File.write(File.join(MX, 'medrxiv_items_launch.json'), JSON.pretty_generate(order.first(N_LAUNCH)) + "\n")
puts JSON.generate('eligible' => eligible.size, 'seed' => SEED, 'n_launch' => N_LAUNCH,
                   'order_sha256' => Digest::SHA256.file(File.join(MX, 'medrxiv_order.json')).hexdigest,
                   'launch_sha256' => Digest::SHA256.file(File.join(MX, 'medrxiv_items_launch.json')).hexdigest)

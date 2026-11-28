# frozen_string_literal: true

# Extension E-2, harness check step 2 (not data): does each call path take a prompt at least as
# long as P11's without cutting it? A non-study probe -- numbered lines of common English words,
# a random marker on the first line and another on the last -- is sent through the registered
# call path (ReaderStudy.run_cli: same argv, fresh empty working directory, fresh home), and the
# reply is checked for both markers and the last line number. P11 is never sent. Nothing here
# is analysed and nothing is written under reads/.
#
#   ruby scripts/tier1_reader_study/ext_v1_1_text_20261121/length_probe_ext2.rb <config-id> [bytes]
#
# Writes log/tier1_reader_study_ext_v1_1_text/length_check/<config-id>/<time>/ (probe.txt,
# stdout, stderr, record.json) and appends one line to length_check/runs.jsonl.
require_relative 'ext2'
require 'securerandom'

S = ReaderStudy
X = ReaderStudyExt2
cfg = S.config(ARGV[0] || abort('usage: length_probe_ext2.rb <config-id> [bytes]'))
target = Integer(ARGV[1] || 480_000)

WORDS = %w[river stone garden window market table letter winter summer morning evening forest
           mountain valley island harbor bridge tower castle village city road field meadow
           orchard kitchen library station office school museum theater church farm barn
           candle lantern mirror basket bottle blanket pillow ladder hammer needle thread
           button pocket jacket collar sleeve shoe boot glove scarf hat umbrella carpet
           paper pencil chalk paint brush canvas frame picture music song voice whisper
           thunder rain snow cloud wind storm sunshine shadow light color silver golden
           copper iron wooden glass quiet gentle bright narrow wide simple careful patient
           early late slow quick heavy light warm cold green blue yellow purple orange brown
           walks carries opens closes builds writes reads paints sings watches follows
           gathers counts measures folds turns lifts places holds finds keeps leaves sends].freeze

head = "HEAD-#{SecureRandom.hex(6)}"
tail = "TAIL-#{SecureRandom.hex(6)}"
ask = <<~ASK
  This is a test of input length. It is not a task about the content below.
  The numbered lines below begin with a line holding a marker of the form HEAD-<12 hex digits>
  and end with a line holding a marker of the form TAIL-<12 hex digits>.
  Reply with exactly these three lines and nothing else (write MISSING for a marker you cannot see):
  HEAD=<the marker on the first numbered line>
  TAIL=<the marker on the last numbered line>
  LAST=<the number of the last numbered line>
ASK
rng = Random.new(20_261_124)
lines = []
body = 0
n = 0
budget = target - (ask.bytesize * 2) - 200
while body < budget
  n += 1
  line = format("L%06d %s %08x %s %d.%d%% %s", n, Array.new(5) { WORDS[rng.rand(WORDS.size)] }.join(" "), rng.rand(2**32), Array.new(4) { WORDS[rng.rand(WORDS.size)] }.join(" "), rng.rand(100), rng.rand(10), WORDS[rng.rand(WORDS.size)])
  lines << line
  body += line.bytesize + 1
end
lines[0] = "#{lines[0]} #{head}"
lines[-1] = "#{lines[-1]} #{tail}"
prompt = "#{ask}\n#{lines.join("\n")}\n\n#{ask}"

dir = File.join(X::OUT, 'length_check', cfg[:id], S.now.tr(':', ''))
FileUtils.mkdir_p(dir)
File.binwrite(File.join(dir, 'probe.txt'), prompt)
cli = S.run_cli(cfg, prompt)
File.binwrite(File.join(dir, 'stdout'), cli[:stdout])
File.binwrite(File.join(dir, 'stderr'), cli[:stderr])
parsed = S.parse(cfg, cli[:stdout])
reply = parsed[:text].to_s
got = { 'head' => reply[/HEAD=(\S+)/, 1], 'tail' => reply[/TAIL=(\S+)/, 1], 'last' => reply[/LAST=L?0*(\d+)/, 1] }
verdict = got['head'] == head && got['tail'] == tail && got['last'] == n.to_s ? 'taken_whole' : 'not_confirmed'
record = {
  'extension' => X::EXT_ID, 'step' => 'harness_check_2_length', 'configuration' => cfg.transform_keys(&:to_s),
  'probe_bytes' => prompt.bytesize, 'probe_sha256' => S.sha(prompt), 'lines' => n,
  'expected' => { 'head' => head, 'tail' => tail, 'last' => n.to_s }, 'returned' => got,
  'verdict' => verdict, 'reply' => reply[0, 2000],
  'argv' => cli[:argv], 'env' => cli[:env], 'exit' => cli[:exit], 'seconds' => cli[:seconds],
  'timed_out' => cli[:timed_out], 'cli_report' => parsed.reject { |k, _| k == :text }.transform_keys(&:to_s),
  'at' => S.now
}
File.write(File.join(dir, 'record.json'), JSON.pretty_generate(record) + "\n")
File.open(File.join(X::OUT, 'length_check', 'runs.jsonl'), 'a') do |f|
  f.puts(JSON.generate(record.slice('configuration', 'probe_bytes', 'probe_sha256', 'verdict', 'returned',
                                    'exit', 'seconds', 'at')))
end
puts "#{cfg[:id]}: #{verdict} (probe #{prompt.bytesize} B, #{n} lines, exit #{cli[:exit]}, #{cli[:seconds]} s) " \
     "returned #{got.inspect} usage #{parsed[:usage].inspect[0, 240]}"

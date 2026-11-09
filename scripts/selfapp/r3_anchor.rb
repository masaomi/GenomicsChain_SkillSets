# frozen_string_literal: true

# Round 3 ledger anchors (selfapp/round3/expected_r3.json anchors). The round-3
# scripts write one line to this instance's KairosChain ledger
# (.kairos/storage/blockchain.json, hash-chained, append-only) at the freeze,
# before every live launch and before the judge, through a fresh
# `kairos-chain --data-dir .kairos` stdio server calling chain_record — the
# same route scripts/selfapp/s4c_launch.rb uses for tools. A record deleted
# from log/selfapp/r3 then leaves its anchor in the ledger, and a second
# attempt leaves a second anchor.

require 'json'
require 'open3'
require 'timeout'

module R3Anchor
  TYPE = 'selfapp_r3_anchor'
  module_function

  def ledger(data_dir)
    File.join(data_dir, 'storage', 'blockchain.json')
  end

  # Every round-3 anchor in the ledger, in block order: [{'block' => i, ...anchor}].
  def all(data_dir = '.kairos')
    path = ledger(data_dir)
    return [] unless File.exist?(path)

    JSON.parse(File.read(path)).flat_map do |b|
      Array(b['data']).filter_map do |d|
        h = (JSON.parse(d) rescue nil)
        h.merge('block' => b['index'], 'block_timestamp' => b['timestamp']) if h.is_a?(Hash) && h['type'] == TYPE
      end
    end
  end

  # One tools/call on a fresh `kairos-chain --data-dir DIR` stdio server; returns the response.
  def call_tool(name, arguments, data_dir: '.kairos', timeout: 120)
    reqs = [
      { 'jsonrpc' => '2.0', 'id' => 1, 'method' => 'initialize',
        'params' => { 'protocolVersion' => '2025-06-18', 'capabilities' => {}, 'clientInfo' => { 'name' => 'selfapp_r3_anchor', 'version' => '0.2.0' } } },
      { 'jsonrpc' => '2.0', 'method' => 'notifications/initialized' },
      { 'jsonrpc' => '2.0', 'id' => 2, 'method' => 'tools/call', 'params' => { 'name' => name, 'arguments' => arguments } }
    ]
    Open3.popen3('kairos-chain', '--data-dir', data_dir) do |i, o, e, w|
      Thread.new { e.read }
      read = lambda do |id|
        Timeout.timeout(timeout) do
          loop do
            l = o.gets or raise "kairos-chain closed stdout before response #{id}"
            m = (JSON.parse(l) rescue nil)
            return m if m.is_a?(Hash) && m['id'] == id
          end
        end
      end
      i.puts(JSON.generate(reqs[0])); i.flush
      read.call(1)
      i.puts(JSON.generate(reqs[1])); i.puts(JSON.generate(reqs[2])); i.flush
      resp = read.call(2)
      i.close
      Process.kill('TERM', w.pid) unless w.join(10)
      resp
    end
  end

  def record(fields, data_dir: '.kairos', timeout: 120)
    line = JSON.generate({ 'type' => TYPE, 'round' => 3, 'layer' => 'L2',
                           'originating_layer' => 'round-3 script -> fresh kairos-chain stdio server -> chain_record' }.merge(fields))
    before = all(data_dir).size
    resp = call_tool('chain_record', { 'logs' => [line] }, data_dir: data_dir, timeout: timeout)
    raise "chain_record failed: #{JSON.generate(resp)[0, 300]}" if resp['error'] || resp.dig('result', 'isError')

    after = all(data_dir)
    raise 'anchor not found in the ledger after chain_record' unless after.size == before + 1 && after.last.slice(*JSON.parse(line).keys) == JSON.parse(line)

    after.last
  end

  # expected_r3.json registration: the ledger's hash chain, checked by the instance's own chain_verify (read-only).
  def verify(data_dir: '.kairos')
    resp = call_tool('chain_verify', {}, data_dir: data_dir)
    text = Array(resp.dig('result', 'content')).map { |c| c['text'].to_s }.join
    { 'ok' => text.start_with?('Blockchain Integrity Verified: OK'), 'text' => text[0, 200] }
  end
end

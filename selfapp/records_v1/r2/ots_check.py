import hashlib, json, sys, urllib.request, datetime
from opentimestamps.core.timestamp import DetachedTimestampFile
from opentimestamps.core.notary import BitcoinBlockHeaderAttestation, PendingAttestation
from opentimestamps.core.serialize import StreamDeserializationContext

ots_path, file_path = sys.argv[1], sys.argv[2]
with open(ots_path, 'rb') as f:
    dtf = DetachedTimestampFile.deserialize(StreamDeserializationContext(f))
digest = hashlib.sha256(open(file_path, 'rb').read()).digest()
assert dtf.file_digest == digest, 'proof is not for this file'

def get(url):
    with urllib.request.urlopen(url, timeout=30) as r:
        return r.read().decode()

def utc(t):
    return datetime.datetime.fromtimestamp(t, datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')

out = {'file_sha256': digest.hex(), 'attestations': [], 'pending': []}
for msg, att in sorted(dtf.timestamp.all_attestations(), key=lambda x: str(x[1])):
    if isinstance(att, PendingAttestation):
        out['pending'].append(att.uri)
        continue
    if not isinstance(att, BitcoinBlockHeaderAttestation):
        continue
    h = att.height
    root = msg[::-1].hex()
    entry = {'height': h, 'attested_merkle_root': root, 'sources': {}}
    for name, base in [('mempool.space', 'https://mempool.space/api'), ('blockstream.info', 'https://blockstream.info/api')]:
        bh = get(f'{base}/block-height/{h}').strip()
        b = json.loads(get(f'{base}/block/{bh}'))
        entry['sources'][name] = {'block_hash': bh, 'merkle_root': b['merkle_root'],
                                  'header_time_utc': utc(b['timestamp']), 'median_time_past_utc': utc(b['mediantime']),
                                  'matches': b['merkle_root'] == root}
    out['attestations'].append(entry)
out['checked_at_utc'] = datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
print(json.dumps(out, indent=2))

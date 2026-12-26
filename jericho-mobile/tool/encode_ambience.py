"""Encode les PCM de tool/ambience.py en MP3 (lameenc).

    python3 tool/encode_ambience.py /tmp/ambience assets/audio [préfixe, « ambience » par défaut]
"""
import sys
from pathlib import Path

import lameenc

src, dst = Path(sys.argv[1]), Path(sys.argv[2])
prefix = sys.argv[3] if len(sys.argv) > 3 else 'ambience'
dst.mkdir(parents=True, exist_ok=True)
for pcm in sorted(src.glob('*.pcm')):
    enc = lameenc.Encoder()
    enc.set_bit_rate(80)
    enc.set_in_sample_rate(32000)
    enc.set_channels(2)
    enc.set_quality(2)
    (dst / f'{prefix}_{pcm.stem}.mp3').write_bytes(enc.encode(pcm.read_bytes()) + enc.flush())
    print(pcm.stem, 'ok')

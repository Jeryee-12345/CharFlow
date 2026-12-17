#!/usr/bin/env python3
"""Double each public-domain 8x8 source row and reverse bits for MSB-left ROM."""
from pathlib import Path
import re
root = Path(__file__).resolve().parents[1]
rows = []
for line in (root / 'assets/font8x8_basic.h').read_text().splitlines():
    if not line.lstrip().startswith('{ 0x'):
        continue
    glyph = re.findall(r'0x([0-9a-fA-F]{2})', line.split('}')[0])
    assert len(glyph) == 8
    for b in glyph:
        value = int(f'{int(b, 16):08b}'[::-1], 2)
        rows.extend([value, value])
assert len(rows) == 2048
(root / 'assets/font8x16.hex').write_text(''.join(f'{b:02x}\n' for b in rows))

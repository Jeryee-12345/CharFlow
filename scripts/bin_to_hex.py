#!/usr/bin/env python3
"""Convert little-endian binary into fixed-depth readmemh words."""
import argparse
from pathlib import Path


def convert(data, width, depth):
    if width <= 0 or width % 8 or depth <= 0:
        raise ValueError('width must be a positive multiple of 8; depth must be positive')
    size = width // 8
    if len(data) > size * depth:
        raise ValueError('binary exceeds target RAM capacity')
    data = data.ljust(size * depth, b'\0')
    return ''.join(f'{int.from_bytes(data[i:i+size], "little"):0{size*2}x}\n'
                   for i in range(0, len(data), size))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('input', type=Path)
    p.add_argument('output', type=Path)
    p.add_argument('--width', type=int, default=32)
    p.add_argument('--depth', type=int, required=True)
    a = p.parse_args()
    try:
        result = convert(a.input.read_bytes(), a.width, a.depth)
    except ValueError as e:
        p.error(str(e))
    a.output.write_text(result, encoding='ascii')


if __name__ == '__main__':
    main()

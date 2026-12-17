#!/usr/bin/env python3
"""Send ASCII terminal test bytes; screen verification remains a board-side task."""
import argparse
from datetime import datetime, timezone
import json
from pathlib import Path
import time


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('port', help='e.g. /dev/ttyUSB0')
    p.add_argument('--baud', type=int, default=115200)
    p.add_argument('--text', default='CharFlow UART test\r\nABC\bD\r\n')
    p.add_argument('--row', type=int, help='coordinate y (row), 1..30')
    p.add_argument('--col', type=int, help='coordinate x (column), 1..80')
    p.add_argument('--log', type=Path)
    p.add_argument('--dry-run', action='store_true')
    a = p.parse_args()
    if a.baud <= 0:
        p.error('baud must be positive')
    if (a.row is None) != (a.col is None):
        p.error('--row and --col must be specified together')
    if a.row is not None and not (1 <= a.row <= 30 and 1 <= a.col <= 80):
        p.error('coordinate out of range')
    try:
        payload = a.text.encode('ascii')
    except UnicodeEncodeError:
        p.error('only ASCII is supported')
    prefix_length = 0
    if a.row is not None:
        prefix_length = len(f'\r\nPos\r\n({a.col},{a.row})\r\n'.encode('ascii'))
        payload = f'\r\nPos\r\n({a.col},{a.row})\r\n'.encode('ascii') + payload
    started = time.monotonic()
    if not a.dry_run:
        import serial
        port = serial.Serial(port=None, baudrate=a.baud, timeout=1, write_timeout=5,
                             xonxoff=False, rtscts=False, dsrdtr=False)
        port.dtr = False
        port.rts = False
        port.port = a.port
        port.open()
        with port:
            chunks = [payload[:prefix_length], payload[prefix_length:]] if prefix_length else [payload]
            for number, chunk in enumerate(chunks):
                if port.write(chunk) != len(chunk):
                    raise RuntimeError('incomplete serial write')
                port.flush()
                if prefix_length and number == 0:
                    # Allow firmware to clear up to 2400 cells before sending text.
                    time.sleep(0.15)
    result = dict(time_utc=datetime.now(timezone.utc).isoformat(), port=a.port,
                  baud=a.baud, bytes=len(payload), payload_hex=payload.hex(),
                  elapsed_seconds=time.monotonic()-started, dry_run=a.dry_run,
                  screen_verified=False)
    output = json.dumps(result, indent=2)
    print(output)
    if a.log:
        a.log.write_text(output+'\n')


if __name__ == '__main__':
    main()

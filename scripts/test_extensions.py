#!/usr/bin/env python3
"""Send one terminal extension test; HDMI observations must be recorded separately."""
import argparse
from datetime import datetime, timezone
import json
from pathlib import Path
import time


def at(row, col, text):
    return f'\033[{row};{col}H'.encode('ascii') + text


CASES = {
    'coordinate': {
        'chunks': [at(3, 1, b'[1] COORDINATE'), at(4, 10, b'COORD-A'),
                   at(6, 30, b'COORD-B'), at(5, 10, b'BOUND'),
                   b'\033[31;1H!', b'\033[1;81H?'],
        'expected': ['COORD-A: row 4 column 10', 'COORD-B: row 6 column 30',
                     'BOUND!?: row 5 column 10; out-of-range commands retain cursor'],
    },
    'wrap': {
        'chunks': [at(7, 1, b'ROW07 ------REFERENCE------'),
                   at(8, 1, b'ROW08 [2] AUTO WRAP'),
                   at(9, 1, b' '*80), at(10, 1, b' '*80),
                   at(11, 1, b'ROW11 --------------------'),
                   at(9, 1, b'ROW09'+b'-'*72), at(9, 36, b'CENTER09'),
                   at(10, 3, b'-'*75), at(10, 10, b'ROW10'),
                   at(10, 36, b'CENTER10'),
                   at(9, 78, b'ABCDE')],
        'expected': ['ROW07/ROW08/ROW09/ROW10/ROW11 label five consecutive rows',
                     'ABC: directly follows the ROW09/CENTER09 horizontal guide, columns 78..80',
                     'DE: immediately precedes the ROW10/CENTER10 guide, columns 1..2; no blank row between ABC and DE'],
    },
    'cr': {
        'chunks': [at(12, 1, b'[3] CARRIAGE RETURN'), at(13, 1, b'ABCDE\rXY')],
        'expected': ['XYCDE: row 13 column 1; CR returns to same-row start'],
    },
    'lf': {
        'chunks': [at(15, 1, b'[4] LF AND CRLF'), at(16, 1, b'ABC\nDEF\r\nGHI')],
        'expected': ['ABC: row 16 column 1', 'DEF: row 17 column 4 (LF retains column)',
                     'GHI: row 18 column 1 (CRLF resets column)'],
    },
    'backspace': {
        'chunks': [at(20, 1, b' '*80), at(21, 1, b' '*80), at(22, 1, b' '*80),
                   at(4, 1, b'[5] BACKSPACE / DEL'),
                   at(5, 1, b'ABCD\b\bX'), at(5, 10, b'BS08'),
                   at(6, 1, b'ABCD\x7f\x7fX'), at(6, 10, b'DEL7F')],
        'expected': ['ABX: row 5; fourth cell blank, BS08 label at column 10 (0x08)',
                     'ABX: row 6; fourth cell blank, DEL7F label at column 10 (0x7f)'],
    },
    'scroll': {
        'chunks': [at(26, 1, b'[6] SCROLL'), at(28, 1, b'SCROLL-A'),
                   at(29, 1, b'SCROLL-B'), at(30, 1, b'SCROLL-C'),
                   b'\r\n', b'SCROLL-D'],
        'expected': ['SCROLL-A/B/C/D: rows 27/28/29/30, column 1',
                     'Old row 1 disappears; old row 2 becomes row 1'],
    },
}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--port', required=True)
    p.add_argument('--case', required=True, choices=CASES)
    p.add_argument('--baud', type=int, default=115200)
    p.add_argument('--dry-run', action='store_true')
    p.add_argument('--log', type=Path, required=True)
    a = p.parse_args()
    if a.baud <= 0:
        p.error('baud must be positive')
    case = CASES[a.case]
    result = {'time_utc': datetime.now(timezone.utc).isoformat(), 'case': a.case,
              'port': a.port, 'baud': a.baud, 'dry_run': a.dry_run,
              'expected': case['expected'], 'chunks': [],
              'screen_observation': {'status': 'PENDING'}}
    try:
        if a.dry_run:
            result['chunks'] = [{'hex': c.hex(), 'bytes': len(c), 'sent': False}
                                for c in case['chunks']]
        else:
            import serial
            port = serial.Serial(port=None, baudrate=a.baud, timeout=1, write_timeout=5,
                                 xonxoff=False, rtscts=False, dsrdtr=False)
            # Configure control lines before opening; neither is needed by this receiver.
            port.dtr = False
            port.rts = False
            port.port = a.port
            port.open()
            result['control_lines'] = {'dtr': False, 'rts': False}
            with port:
                for chunk in case['chunks']:
                    written = port.write(chunk)
                    port.flush()
                    result['chunks'].append({'hex': chunk.hex(), 'bytes': written,
                                             'sent': written == len(chunk)})
                    if written != len(chunk):
                        raise RuntimeError('incomplete serial write')
                    # Separate bottom-row newline from following text during scrolling.
                    time.sleep(0.1)
            result['transmission_status'] = 'SENT'
    except Exception as e:
        result['transmission_status'] = 'ERROR'
        result['error'] = str(e)
        raise
    finally:
        a.log.write_text(json.dumps(result, ensure_ascii=False, indent=2)+'\n')
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()

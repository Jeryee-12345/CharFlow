#!/usr/bin/env python3
"""Send one visible-cursor check. HDMI confirmation is recorded separately."""
import argparse
from datetime import datetime, timezone
import json
from pathlib import Path

CASES = {
    'pos_clear': (b'\033[6;1HKEEP|REMOVE\033[7;1HLOWER-REMOVE\033[30;1HTAIL-REMOVE'
                  b'\033[3;1HPos\r\n(6,6)\r\n',
                  'Row 6 shows only KEEP| with cursor immediately after |; rows 7..30 are blank; names and Pos prompt above remain'),
    'pos_prompt': (b'\033[5;1HTARGET:\033[3;1HPos\r\n',
                   'Row 3 shows Pos; row 4 shows Please enter coordinates (x,y): and an editing cursor'),
    'pos_edit': (b'(10,4)\b\1775)',
                 'Row 4 prompt is followed by (10,5); cursor remains after closing parenthesis before Enter'),
    'pos_commit': (b'\r\n',
                   'Cursor moves to row 5 column 10, right of TARGET:, with no extra newline'),
    'input': (b'\033[3;1HABC\bD',
              'Row 3 shows ABD; blinking underline follows D at column 4'),
    'coordinate': (b'\033[5;1HTARGET:\033[3;1HPos\r\n(10,5)\r\n',
                   'Cursor moves without a following printable character to row 5 column 10, right of TARGET:'),
    'newline': (b'XY\b\r\n',
                'After coordinate stage, row 5 has X at column 10; cursor is at row 6 column 1'),
    'backspace_line_end': (b'\033[7;1HLINE-END\r\n\b',
                           'LINE-END remains on row 7; cursor returns after D at column 9, not column 80'),
    'backspace_delete': (b'\b',
                         'After backspace_line_end, final D is erased; LINE-EN remains and cursor is at column 8'),
}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--port', required=True)
    p.add_argument('--case', required=True, choices=CASES)
    p.add_argument('--log', type=Path, required=True)
    p.add_argument('--dry-run', action='store_true')
    a = p.parse_args()
    payload, expected = CASES[a.case]
    result = {'time_utc': datetime.now(timezone.utc).isoformat(), 'case': a.case,
              'port': a.port, 'baud': 115200, 'payload_hex': payload.hex(),
              'expected': expected, 'dry_run': a.dry_run,
              'screen_observation': {'status': 'PENDING'}}
    try:
        if not a.dry_run:
            import serial
            port = serial.Serial(port=None, baudrate=115200, timeout=1, write_timeout=5,
                                 xonxoff=False, rtscts=False, dsrdtr=False)
            port.dtr = False
            port.rts = False
            port.port = a.port
            port.open()
            with port:
                count = port.write(payload)
                port.flush()
                result['bytes_sent'] = count
                if count != len(payload):
                    raise RuntimeError('incomplete serial write')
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

"""Run the exact hardware-test byte streams against the C terminal implementation."""
import importlib.util
import os
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('extension_vectors', root / 'scripts/test_extensions.py')
vectors = importlib.util.module_from_spec(spec)
spec.loader.exec_module(vectors)

# Independent expected screen cells, not a second terminal implementation.
expected = {
    'coordinate': [(4, 10, 'COORD-A'), (6, 30, 'COORD-B'), (5, 10, 'BOUND!?'), (1, 1, ' ')],
    'wrap': [(7, 1, 'ROW07'), (8, 1, 'ROW08'), (9, 1, 'ROW09'),
             (10, 10, 'ROW10'), (11, 1, 'ROW11'),
             (9, 36, 'CENTER09'), (10, 36, 'CENTER10'),
             (9, 78, 'ABC'), (10, 1, 'DE-'), (9, 77, '-')],
    'cr': [(13, 1, 'XYCDE')],
    'lf': [(16, 1, 'ABC'), (17, 1, '   DEF'), (18, 1, 'GHI')],
    'backspace': [(4, 1, '[5] BACKSPACE / DEL'), (5, 1, 'ABX '), (6, 1, 'ABX '),
                  (5, 10, 'BS08'), (6, 10, 'DEL7F'), (20, 1, ' '), (21, 1, ' '), (22, 1, ' ')],
    'scroll': [(1, 1, 'SECOND-ROW'), (27, 1, 'SCROLL-A'), (28, 1, 'SCROLL-B'),
               (29, 1, 'SCROLL-C'), (30, 1, 'SCROLL-D ')],
}
source = ['#include "terminal.h"', '#include <assert.h>', '#include <stdio.h>',
          'static unsigned char screen[TERM_COLS*TERM_ROWS];',
          'void terminal_write_cell(unsigned i, uint8_t c) { assert(i<sizeof screen); screen[i]=c; }',
          'void terminal_update_cursor(unsigned c,unsigned r) { assert(c<80 && r<30); }',
          'int main(void) {']
for number, (name, case) in enumerate(vectors.CASES.items()):
    payload = b''.join(case['chunks'])
    if name == 'scroll':
        payload = b'\033[1;1HTOP-OLD\033[2;1HSECOND-ROW' + payload
    source += ['terminal_init();',
               f'const unsigned char data{number}[]={{'+','.join(str(b) for b in payload)+'};',
               f'for(unsigned i=0;i<sizeof data{number};++i) terminal_feed(data{number}[i]);']
    for row, col, text in expected[name]:
        for offset, char in enumerate(text):
            index = (row-1)*80 + col-1 + offset
            source.append(f'assert(screen[{index}]=={ord(char)});')
    source.append(f'puts("PASS: extension byte stream {name}");')
source += ['return 0;', '}']
with tempfile.TemporaryDirectory(prefix='charflow-extension-') as temp:
    path = Path(temp)
    (path / 'vectors.c').write_text('\n'.join(source)+'\n')
    subprocess.run([os.environ.get('CC', 'cc'), '-std=c99', '-Wall', '-Wextra', '-Werror',
                    '-I'+str(root / 'firmware/include'), str(root / 'firmware/src/terminal.c'),
                    str(path / 'vectors.c'), '-o', str(path / 'vectors')], check=True)
    subprocess.run([str(path / 'vectors')], check=True)

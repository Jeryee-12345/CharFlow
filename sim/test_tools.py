"""Independent conversion/asset checks; run from repository root."""
import importlib.util
from pathlib import Path
import unittest
spec = importlib.util.spec_from_file_location('bin_to_hex', 'scripts/bin_to_hex.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class ToolTests(unittest.TestCase):
    def test_little_endian_and_padding(self):
        self.assertEqual(module.convert(bytes([1, 2, 3, 4, 5]), 32, 3),
                         '04030201\n00000005\n00000000\n')

    def test_overflow_and_invalid_parameters(self):
        for args in [(b'abcde', 32, 1), (b'', 7, 1), (b'', 32, 0)]:
            with self.assertRaises(ValueError):
                module.convert(*args)

    def test_ascii_font(self):
        data = [int(line, 16) for line in Path('assets/font8x16.hex').read_text().splitlines()]
        self.assertEqual(len(data), 128*16)
        for char in range(32, 127):
            glyph = data[char*16:(char+1)*16]
            self.assertTrue(all(glyph[r] == glyph[r+1] for r in range(0, 16, 2)))
            self.assertEqual(any(glyph), char != 32)
        self.assertEqual(data[65*16:65*16+2], [0x30, 0x30])


if __name__ == '__main__':
    unittest.main()

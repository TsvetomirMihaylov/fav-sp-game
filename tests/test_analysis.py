"""Parser regressions run without distributing the original map."""
import struct
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
from analyze_map import Reader, jass_index, objects_v2, slk_rows
from extract_map import safe_path


class SlkTests(unittest.TestCase):
    def test_format_record_moves_cell_before_coordinate_free_value(self):
        rows = slk_rows('ID;PWXL\nC;Y1;X1;K"id"\nC;X2;K"name"\n'
                        'C;Y2;X1;K"B0RO"\nF;P30;FG0G;X2\nC;K"Listener"\nE')
        self.assertEqual(rows[0]['fields'], {'id': 'B0RO', 'name': 'Listener'})
        self.assertEqual(rows[0]['field_lines'], {'id': 4, 'name': 6})

    def test_error_cell_is_not_a_number(self):
        rows = slk_rows('C;Y1;X1;K"stockRegen"\nC;Y2;K#VALUE!')
        self.assertEqual(rows[0]['fields']['stockRegen'], {'sylk_error': '#VALUE!'})

    def test_source_strings_and_exponents(self):
        rows = slk_rows('C;Y1;X1;K"name"\nC;X2;K"amount"\n'
                        'C;Y2;X1;K"wall; "village""\nC;X2;K-1.25e2')
        self.assertEqual(rows[0]['fields'], {'name': 'wall; "village"', 'amount': -125.0})

    def test_real_duplicate_is_rejected(self):
        with self.assertRaisesRegex(ValueError, 'Duplicate SYLK cell'):
            slk_rows('C;Y1;X1;K"id"\nC;Y2;K1\nC;K2')


class ObjectTests(unittest.TestCase):
    @staticmethod
    def fixture():
        pack = lambda *n: struct.pack('<' + 'i' * len(n), *n)
        # v2, no original objects, one custom object, one leveled real field.
        return (pack(2, 0, 1) + b'AHbzA001' + pack(1) + b'Hbz1' +
                pack(1, 2, 1) + struct.pack('<f', 1.25) + b'A001')

    def test_custom_identity_level_and_exact_float(self):
        data = self.fixture()
        parsed = objects_v2(data, True)
        self.assertEqual(parsed['bytes_consumed'], len(data))
        record = parsed['custom'][0]
        self.assertEqual((record['base_id'], record['new_id']), ('AHbz', 'A001'))
        mod = record['modifications'][0]
        self.assertEqual((mod['level'], mod['column'], mod['value']), (2, 1, 1.25))
        self.assertEqual(mod['float32_le_hex'], '0000a03f')

    def test_truncation_trailing_bytes_and_bad_terminator_rejected(self):
        data = self.fixture()
        for invalid in (data[:-1], data + b'!', data[:-4] + b'NOPE'):
            with self.subTest(data=invalid), self.assertRaises(ValueError):
                objects_v2(invalid, True)

    def test_unterminated_string_rejected(self):
        with self.assertRaisesRegex(ValueError, 'Unterminated string'):
            Reader(b'abc').string()


class EvidenceTests(unittest.TestCase):
    def test_index_does_not_count_calls_in_strings_or_comments(self):
        index = jass_index('function A takes nothing returns nothing\n'
                           'call B("https://example.test/Fake()") // Ignored()\n'
                           'call TimerStart(t,1.,false,function C)\nendfunction')
        self.assertEqual(index['functions'][0]['calls'], ['B', 'TimerStart'])
        self.assertEqual(index['functions'][0]['callbacks'], ['C'])
        self.assertEqual(index['functions'][0]['end'], 4)

    def test_archive_path_rejects_traversal_and_symlink_escape(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / 'raw'
            root.mkdir()
            (root / 'escape').symlink_to(root.parent, target_is_directory=True)
            for name in ('../outside', '/absolute', 'C:\\outside', 'escape/file'):
                with self.subTest(name=name), self.assertRaises(ValueError):
                    safe_path(root, name)
            self.assertEqual(safe_path(root, 'Units\\UnitData.slk'), root / 'Units/UnitData.slk')


if __name__ == '__main__':
    unittest.main()

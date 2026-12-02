import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import reference_math


class SourceArithmeticTests(unittest.TestCase):
    def test_source_calculated_cases(self):
        fixture = json.loads((Path(__file__).parent / 'fixtures/source_math_v8e.json').read_text())
        for case in fixture['cases']:
            with self.subTest(function=case['fn'], inputs=case['input']):
                result = getattr(reference_math, case['fn'])(*case['input'])
                expected = case['expected']
                if isinstance(expected, list):
                    self.assertEqual(len(result), len(expected))
                    for actual, value in zip(result, expected):
                        self.assertAlmostEqual(actual, value, places=9)
                else:
                    self.assertAlmostEqual(result, expected, places=9)

    def test_talent_recalculation_replaces_previous_contribution(self):
        # H9O subtracts JXG before adding the new contribution. A second refresh
        # of an unchanged build must not accumulate the talent's AP again.
        total, previous = 100.0, 0.0
        for level in (20, 20, 21):
            current = reference_math.warrior_talent_attack_power(100, level, 3, True)
            total = total - previous + current
            previous = current
        self.assertAlmostEqual(total, 151.0)


if __name__ == '__main__':
    unittest.main()

import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
from recover_slice_units import RECTS, script_literals, select_row
from reference_math import (attribute_accumulator, automatic_substats,
                            normal_region_enemy_adjustments, substat_effective_level)

DATA = Path(__file__).resolve().parents[1] / 'data/source/v8e/slice_units.json'


class SliceSourceTests(unittest.TestCase):
    def test_literal_reader_rejects_missing_duplicate_and_expression(self):
        source = '\n'.join([
            'call S8O(A7D,true,$A,9,9,1,2,1,1,2,1)',
            'call S8O(A7D,false,1,2,2,0,0,0,0,0,0)',
            *[f'set {name}=Rect(-1.,2.,3.,4.)' for name in RECTS]])
        self.assertEqual(script_literals(source)['cwl']['base']['values'][0], 10)
        for invalid in (source.replace('set MKA=', 'set unknown='),
                        source + '\nset MKA=Rect(1,2,3,4)',
                        source.replace('$A,9,9', '10+1,9,9'),
                        source + '\ncall S8O(A7D,false,1,2,2,0,0,0,0,0,0)'):
            with self.subTest(invalid=invalid[-60:]), self.assertRaises(ValueError):
                script_literals(invalid)

    def test_missing_unit_is_not_substituted(self):
        source = 'ID;PWXL;N;E\nC;X1;Y1;K"id"\nC;X1;Y2;K"other"\nE\n'
        with self.assertRaises(ValueError):
            select_row(source, 'id', 'H003')

    def test_reviewed_records_preserve_absent_and_conflicting_fields(self):
        data = json.loads(DATA.read_text())
        warrior = data['units']['H003']['UnitBalance']['fields']
        spider = data['units']['n00C']['UnitBalance']['fields']
        self.assertEqual([warrior[k] for k in ('STR', 'AGI', 'INT', 'HP', 'manaN', 'mana0')],
                         [4, 2, 1, 175, 105, 750])
        for key in ('STRplus', 'AGIplus', 'INTplus', 'def'):
            self.assertNotIn(key, warrior)
        self.assertEqual([spider[k] for k in ('HP', 'level', 'def', 'defType')],
                         [75, 5, 13, 'large'])
        self.assertEqual(data['rectangles']['NAB']['bounds'], [21664, 3232, 21952, 3488])
        self.assertEqual(data['rectangles']['MKA']['bounds'], [22464, 2656, 22656, 2848])

    def test_growth_boundaries_and_new_hero_counts(self):
        data = json.loads(DATA.read_text())['cwl']
        base, growth = data['base']['values'], data['growth']['values']
        for level, effective, expected in (
                (1, 1, [11, 11, 11]), (2, 2, [12, 13, 13]),
                (50, 50, [60, 109, 109]), (51, 52, [62, 113, 113]),
                (70, 90, [100, 189, 189]), (71, 93, [103, 195, 195]),
                (80, 120, [130, 249, 249])):
            with self.subTest(level=level):
                self.assertEqual(substat_effective_level(level), effective)
                self.assertEqual(automatic_substats(level, base, growth),
                                 expected + [1, 2, 1, 1, 2, 1])

    def test_signed_attribute_thresholds(self):
        for value, whole, remainder in ((.998, 0, .998), (.999, 1, -.001),
                                         (1., 1, 0.), (-.999, 0, -.999),
                                         (-1., 0, -1.), (-1.002, -1, -.002)):
            with self.subTest(value=value):
                actual = attribute_accumulator(value)
                self.assertEqual(actual[0], whole)
                self.assertAlmostEqual(actual[1], remainder)

    def test_new_hero_substat_attribute_sequence(self):
        # Independently calculated SJO..SRO additions for [11,11,11,1,2,1,1,2,1].
        fractions = [0., 0., 0.]
        totals = [0, 0, 0]
        for additions in [(1.65, 0, 0), (1.65, 0, 0), (2.2, 0, 0),
                          (0, .15, 0), (0, .6, 0), (0, 0, .05),
                          (0, 0, .15), (.4, .4, .4), (.3, 0, .15)]:
            for axis, addition in enumerate(additions):
                whole, fractions[axis] = attribute_accumulator(fractions[axis] + addition)
                totals[axis] += whole
        self.assertEqual(totals, [6, 1, 0])
        for actual, expected in zip(fractions, [.2, .15, .75]):
            self.assertAlmostEqual(actual, expected)

    def test_spider_normal_scaling_keeps_bonus_separate_from_base_attack(self):
        for players, scaling, expected in (
                (1, 1, [127.2875, 2.702, 3.456]),
                (2, 2, [215.9375, 3.35, 4.8]),
                (1, 2, [201.1625, 3.242, 4.576])):
            with self.subTest(players=players, scaling=scaling):
                result = normal_region_enemy_adjustments(75, 5, players, scaling)
                for actual, value in zip(result, expected):
                    self.assertAlmostEqual(actual, value)


if __name__ == '__main__':
    unittest.main()

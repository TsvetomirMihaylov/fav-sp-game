import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
from recover_broodmother_rewards import number, recover


def sample_source():
    # Small independent table with hexadecimal IDs, Unicode text and fractional stats.
    prefix = ['constant integer F4=$C', 'set JE[0]="织网"', 'set JE[1]=""',
              'set OD[1]=4', 'function VIM takes nothing returns nothing',
              'local integer i=0', 'call VHM()', 'set i=1']
    entry = ['set B8[A8]=KUM(JE[0],JE[1],1,0,8,4,$E8,1110455624,1227895883)',
             'call K4M(B8[A8],F4,.25)', 'set BBL[(1)*(50)+i]=B8[A8]',
             'set RTG[B8[A8]]=1', 'set RUG[B8[A8]]=10',
             'set i=i+1', 'set A8=A8+1']
    return '\n'.join(prefix + entry * 4 + ['set i=1', 'endfunction'])


class RewardRecoveryTests(unittest.TestCase):
    def test_pool_slots_fractional_stats_and_unicode(self):
        data = recover(sample_source())
        self.assertEqual([x['pool_slot'] for x in data['items']], [1, 2, 3, 4])
        item = data['items'][0]
        self.assertEqual(item['name'], '织网')
        self.assertEqual(item['price'], 232)
        self.assertEqual(item['item_rawcode'], 'I04K')
        self.assertEqual(item['stats'], [{'stat_id': 12, 'value': .25, 'line': 10}])

    def test_unsupported_stat_expression_is_not_silently_skipped(self):
        with self.assertRaisesRegex(ValueError, 'Unsupported numeric'):
            recover(sample_source().replace('F4,.25', 'F4,Scale(.25)'))

    def test_missing_pool_entry_is_rejected(self):
        with self.assertRaisesRegex(ValueError, 'pool structure'):
            recover(sample_source().replace('set BBL[(1)*(50)+i]=B8[A8]', '', 1))

    def test_ambiguous_names_are_rejected(self):
        with self.assertRaisesRegex(ValueError, 'Ambiguous'):
            recover('set JE[0]="Different"\n' + sample_source())

    def test_numeric_reader_rejects_executable_expressions(self):
        with self.assertRaises(ValueError):
            number('__import__("os")', {})

    def test_checked_in_mandible_template(self):
        path = Path(__file__).resolve().parents[1] / 'data/source/v8e/broodmother_epics.json'
        data = json.loads(path.read_text())
        item = next(i for i in data['items'] if i['item_rawcode'] == 'I04L')
        # Independently reviewed VIM:28693-28698. Preserve separate stat IDs.
        self.assertEqual(item['required_level'], 8)
        self.assertEqual({s['stat_id']: s['value'] for s in item['stats']},
                         {19: 3.88, 4: 10, 0: 6, 6: 14})


if __name__ == '__main__':
    unittest.main()

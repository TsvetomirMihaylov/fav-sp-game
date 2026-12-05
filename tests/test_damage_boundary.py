import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
from damage_boundary import deferred_replay, native_dispatch, native_entry
from recover_native_damage import MISC_KEYS, misc_literals, script_records

DATA = Path(__file__).resolve().parents[1] / 'data/source/v8e/native_damage.json'


class NativeDamageEvidenceTests(unittest.TestCase):
    def test_misc_reader_rejects_missing_duplicate_and_expression(self):
        source = '[Misc]\n' + '\n'.join(f'{key}=1.00' for key in MISC_KEYS)
        self.assertEqual(len(misc_literals(source)), 15)
        self.assertEqual(misc_literals(source + '\n[Other]\nDefenseArmor=9')['DefenseArmor']['value'], 1)
        for invalid in (source.replace('DefenseArmor=1.00', ''),
                        source + '\nDefenseArmor=1.00',
                        source.replace('DefenseArmor=1.00', 'DefenseArmor=1+2')):
            with self.assertRaises(ValueError):
                misc_literals(invalid)

    def test_incomplete_script_is_rejected(self):
        with self.assertRaises(ValueError):
            script_records('function QHN takes nothing returns nothing\nendfunction\n')

    def test_reviewed_evidence_preserves_types_and_local_hook_order(self):
        data = json.loads(DATA.read_text())
        self.assertEqual(data['misc']['DefenseArmor']['value'], .01)
        for key in MISC_KEYS:
            if key.startswith('DamageBonus'):
                self.assertEqual(data['misc'][key]['value'], [1.] * 8)
        self.assertEqual(data['misc']['EtherealDamageBonus']['value'], [1.] * 7)
        self.assertEqual(data['functions']['QHN']['start'], 54360)
        hooks = data['hook_sites']
        # Manual review: P7U dispatches 335,336,337,338, not definition-line order.
        local = [h for name in ('P7U', 'QOU', 'QJU', 'QCU', 'QMU') for h in hooks[name]]
        self.assertEqual([(h['stage'], h['actions'][0]['name']) for h in local],
                         [('LU', 'AYQ'), ('LU', 'CHQ'), ('LU', 'B3Q'),
                          ('IU', 'A5Q'), ('LU', 'CDQ')])
        self.assertEqual([h['actions'][0]['name'] for h in hooks['M9O']],
                         ['MVO', 'MMO', 'MZO', 'M2O', 'M4O', 'M6O', 'M8O', 'L8O'])


class NativeDamageBoundaryTests(unittest.TestCase):
    def test_event_filter_precedes_native_interception(self):
        for damage in (-2, 0, .999):
            self.assertEqual(native_entry(damage, 0, 100, 100),
                             {'route': 'filtered', 'operations': []})
        self.assertEqual(native_entry(1, 1, 100, 100),
                         {'route': 'scripted_event', 'operations': []})
        self.assertEqual(native_entry(1, 0, 100, 100)['route'], 'deferred')

    def test_exact_max_is_immediate_but_overflow_is_deferred(self):
        self.assertEqual(native_entry(10, 0, 90, 100), {
            'route': 'immediate', 'operations': [
                ['cache_HS_GS', 100, 90], ['set_life', 100],
                ['dispatch_RBM', 10, 1, False, 1]]})
        self.assertEqual(native_entry(11, 0, 90, 100), {
            'route': 'deferred', 'operations': [
                ['cache_HS_GS', 100, 90], ['set_FS', True],
                ['request_max_life', 15100], ['set_life_to_current_max'],
                ['schedule_QFN', 0, 11]]})

    def test_protected_entry_uses_shared_snapshot_without_second_extension(self):
        self.assertEqual(native_entry(10, 0, 15090, 15100, True, 100, 100), {
            'route': 'deferred', 'operations': [
                ['set_life_to_current_max'], ['schedule_QFN', 0, 10]]})
        # FS does not itself force QGN; the shared snapshot decides the branch.
        self.assertEqual(native_entry(10, 0, 15090, 15100, True, 70, 100), {
            'route': 'immediate', 'operations': [
                ['set_life', 80], ['dispatch_RBM', 10, 1, False, 1]]})
        with self.assertRaises(ValueError):
            native_entry(10, 0, 100, 100, True)

    def test_deferred_replays_read_shared_state_at_callback_time(self):
        self.assertEqual(deferred_replay(True, 100, 10), [
            ['set_FS', False], ['set_life_to_current_max'],
            ['request_max_life_minus', 15000], ['set_life', 100],
            ['dispatch_RBM', 10, 1, False, 1]])
        # Another pending replay still restores GS even when FS was cleared.
        self.assertEqual(deferred_replay(False, 100, 20), [
            ['set_life', 100], ['dispatch_RBM', 20, 1, False, 1]])
        self.assertEqual(deferred_replay(False, 85, 20)[0], ['set_life', 85])

    def test_native_damage_type_selection(self):
        for category in range(1, 9):
            for armor in (False, True):
                with self.subTest(category=category, armor=armor):
                    expected = 'normal' if armor and category not in (1, 8) else 'universal'
                    result = native_dispatch(category, armor, 10.75, 10.75)
                    self.assertEqual(result['damage_type'], expected)
                    self.assertEqual(result['amount'], 10.75 if category == 8 else 10)

    def test_integer_gate_and_absorption(self):
        self.assertEqual(native_dispatch(5, True, 20, 15.9, 5),
                         {'gate': 10, 'amount': 10, 'damage_type': 'normal', 'pre_native_pt': 10})
        for value, gate in ((.999, 0), (1., 1), (-.999, 0), (-1.9, -1)):
            result = native_dispatch(1, False, value, value)
            self.assertEqual(result['gate'], gate)
            self.assertEqual(result['amount'], gate if gate >= 1 else None)
        self.assertIsNone(native_dispatch(5, True, 20, 20, full_absorb=True)['amount'])

    def test_category_eight_uses_pre_callback_amount_after_gate(self):
        # Partial absorb and final OU edits affect the gate, but not the dispatched BJN.
        for callback_damage, absorb in ((20.75, 5), (7.5, 0), (100, 99)):
            result = native_dispatch(8, True, 20.75, callback_damage, absorb)
            self.assertEqual(result['amount'], 20.75)
            self.assertEqual(result['pre_native_pt'], 20.75)
        self.assertIsNone(native_dispatch(8, True, 20.75, 20.75, 20)['amount'])
        self.assertIsNone(native_dispatch(8, True, 20.75, 20.75, full_absorb=True)['amount'])

    def test_two_pending_hits_do_not_capture_independent_life_snapshots(self):
        # Source-operation example, not an asserted Warcraft timer/HP trace.
        first = native_entry(20, 0, 100, 100)
        second = native_entry(30, 0, 15080, 15100, True, 100, 100)
        self.assertEqual(first['route'], 'deferred')
        self.assertEqual(second['route'], 'deferred')
        # An intervening non-attack S6N updates GS to an observed life of 85.
        replays = [deferred_replay(True, 85, 20), deferred_replay(False, 85, 30)]
        self.assertEqual([op for replay in replays for op in replay
                          if op[0] == 'set_life'], [['set_life', 85], ['set_life', 85]])
        self.assertEqual(sum(op[0] == 'request_max_life_minus'
                             for replay in replays for op in replay), 1)

    def test_stance_block_result_reaches_integer_boundary(self):
        # Independent arithmetic: 100 * .95 * .5 = 47.5; R2I -> 47.
        result = native_dispatch(1, False, 47.5, 47.5)
        self.assertEqual(result['amount'], 47)
        self.assertEqual(result['damage_type'], 'universal')


if __name__ == '__main__':
    unittest.main()

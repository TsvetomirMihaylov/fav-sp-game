"""Independent checks for planning inputs that could otherwise corrupt progression."""
import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
from recover_campaign_dependencies import functions, story_sequence, early_talents

DATA = Path(__file__).resolve().parents[1] / 'data/source/v8e/campaign_dependencies.json'


class CampaignDependenciesTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads(DATA.read_text())

    def test_story_challenge_is_not_boss_id_or_travel_order(self):
        rows = self.data['story_challenge']
        self.assertEqual([r['boss_id'] for r in rows],
                         [0, 1, 2, 3, 4, 6, 5, 7, 8, 9, 10, 11, 12, 13, 15, 16, 18])
        self.assertTrue(all(not r['ordinary_travel_gate'] for r in rows))
        self.assertEqual([r['from'] for r in self.data['progress_milestones']], list(range(19)))

    def test_selection_rejects_hidden_classes_and_groups_forms(self):
        rows = {r['name']: r for r in self.data['classes']}
        self.assertEqual(sum(r['selectable'] for r in rows.values()), 18)
        self.assertFalse(rows['Necromancer']['selectable'])
        self.assertFalse(rows['Fighter']['selectable'])
        self.assertEqual(rows['Druid']['forms'], ['H00O', 'H00P', 'H034'])
        self.assertEqual(rows['Chaotic Knight']['forms'], ['H045'])
        self.assertEqual(rows['Chronowarper']['forms'], ['H054'])
        self.assertEqual(rows['Warrior']['rawcode'], 'H003')

    def test_first_kill_cannot_use_quest_reward_or_later_skills(self):
        reward = self.data['proving_warrior_reward']
        self.assertEqual((reward['class_reward_index'], reward['template_index'], reward['name']),
                         (2, 5, 'Vormur Storm Shield'))
        talents = {r['slot']: r for r in self.data['warrior_early_talents']}
        self.assertEqual(set(talents), {0, 1, 2, 3, 4, 6, 7, 8, 17, 20})
        self.assertEqual(talents[17]['prerequisite_slot'], 8)
        self.assertEqual(talents[3]['prerequisite_slot'], 0)
        self.assertEqual(talents[6]['excluded_slots'], [8])
        self.assertEqual(talents[8]['excluded_slots'], [6])
        self.assertEqual(self.data['warrior_base_talent_points']['8'], 5)
        self.assertEqual(self.data['warrior_base_talent_points']['10'], 6)
        # Two distinct lawful five-point plans. Feasibility in combat is a later gate.
        for build in ({0: 1, 8: 1, 17: 2, 2: 1}, {0: 1, 6: 1, 3: 3}):
            self.assertEqual(sum(build.values()), 5)
            for slot, rank in build.items():
                row = talents[slot]
                self.assertLessEqual(row['required_level'], 8)
                self.assertLessEqual(rank, row['max_rank'])
                self.assertFalse(set(row['excluded_slots']) & set(build))
                prerequisite = row['prerequisite_slot']
                if prerequisite is not None:
                    self.assertEqual(build.get(prerequisite), talents[prerequisite]['max_rank'])

    def test_source_purchases_and_templates_do_not_omit_tower(self):
        supplies = {r['rawcode']: r for r in self.data['early_consumables']}
        self.assertEqual([supplies[r]['item_data']['goldcost'] for r in ('I03V', 'I03U', 'I05A')],
                         [15, 22, 60])
        self.assertEqual(supplies['I03V']['item_data']['cooldownID'],
                         supplies['I03U']['item_data']['cooldownID'])
        names = {r['name'] for r in self.data['encounter_templates']}
        self.assertTrue({'Parvin', 'Villard', 'Arkham', 'Arthas', 'Ripper', 'Crizzy', 'Krix', 'Razzick'} <= names)
        brood = next(r for r in self.data['encounter_templates']
                     if r['table'] == 'J7A' and r['template_id'] == 1)
        self.assertEqual((brood['reward_override']['xp'], brood['reward_override']['gold']), (60, 50))
        self.assertEqual([t['required_level'] for t in self.data['generated_armor']['tiers']], [1, 8, 16, 24])

    def test_parser_refuses_missing_or_ambiguous_challenge_identity(self):
        for body in ('call TXM(0,true)',
                     'local integer x=RYO(a,0)\nlocal integer y=RYO(b,1)\ncall TXM(0,true)'):
            with self.subTest(body=body), self.assertRaises(ValueError):
                story_sequence({'death': {'line': 1, 'body': body}}, {0: 'Broodmother', 1: 'Narith'})
        # A partial catalog must fail instead of silently appearing complete.
        with self.assertRaises(ValueError):
            story_sequence({'death': {'line': 1, 'body': 'RYO(a,0)\ncall TXM(0,true)'}}, {0: 'Broodmother'})

    def test_function_boundaries_preserve_lines(self):
        rows = functions('globals\nendglobals\nfunction foo takes nothing returns nothing\ncall foo()\nendfunction\n')
        self.assertEqual(rows['foo']['line'], 3)
        self.assertTrue(rows['foo']['body'].endswith('endfunction'))
        with self.assertRaises(ValueError):
            early_talents({'MPN': {'line': 1, 'body': ''}}, {})


if __name__ == '__main__':
    unittest.main()

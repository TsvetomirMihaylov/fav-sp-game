import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
from index_damage_hooks import inventory


class HookIndexTests(unittest.TestCase):
    def test_scratch_trigger_reuse_keeps_callbacks_separate(self):
        report = inventory('''function Init takes nothing returns nothing
set t=CreateTrigger()
call TriggerAddAction(t,function A)
call SUN(t)
set t=CreateTrigger()
call SYN(t)
call TriggerAddCondition(t,Condition(function B))
call TriggerAddAction(t,function C)
endfunction''')
        a, b = report['registrations']
        self.assertEqual((a['stage'], b['stage']), ('IU', 'OU'))
        self.assertEqual([x['name'] for x in a['actions']], ['A'])
        self.assertEqual([x['name'] for x in b['actions']], ['C'])
        self.assertEqual([x['name'] for x in b['conditions']], ['B'])

    def test_alias_assignment_is_not_silently_resolved(self):
        report = inventory('''function Init takes nothing returns nothing
set t=CreateTrigger()
call TriggerAddAction(t,function A)
set t=other
call SWN(t)
endfunction''')
        self.assertIsNone(report['registrations'][0]['creation_line'])
        self.assertEqual(report['registrations'][0]['actions'], [])

    def test_strings_comments_and_nonliteral_calls(self):
        report = inventory('''function Init takes nothing returns nothing
call Print("call SUN(fake) // text")
// call SYN(fake)
call SWN(triggers[i])
endfunction''')
        self.assertEqual(report['registrations'], [])
        self.assertEqual(len(report['unresolved_calls']), 1)

    def test_functions_do_not_share_scratch_bindings(self):
        report = inventory('''function First takes nothing returns nothing
set t=CreateTrigger()
call TriggerAddAction(t,function A)
endfunction
function Second takes nothing returns nothing
call SUN(t)
endfunction''')
        self.assertIsNone(report['registrations'][0]['creation_line'])
        self.assertEqual(report['registrations'][0]['actions'], [])

    def test_returned_action_handle_and_unknown_callback_are_preserved(self):
        report = inventory('''function Init takes nothing returns nothing
set t=CreateTrigger()
call SYN(t)
set handle=TriggerAddAction(t,function A)
call TriggerAddCondition(t,conditionExpression)
endfunction''')
        hook = report['registrations'][0]
        self.assertEqual([x['name'] for x in hook['actions']], ['A'])
        self.assertEqual(len(hook['unresolved_attachments']), 1)


if __name__ == '__main__':
    unittest.main()

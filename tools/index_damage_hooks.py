#!/usr/bin/env python3
"""Inventory lexical damage-hook registrations; does not execute or interpret JASS."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re

from analyze_map import jass_index

STAGES = {'SUN': 'IU', 'SWN': 'LU', 'SYN': 'OU'}


def code_only(line):
    # Mask strings first so their // sequences cannot start a code comment.
    return re.sub(r'"(?:\\.|[^"\\])*"', '""', line).split('//', 1)[0].strip()


def inventory(text):
    lines = text.splitlines()
    functions = jass_index(text)['functions']
    definitions = {f['name']: {'start': f['start'], 'end': f['end']} for f in functions}
    hooks, unresolved = [], []
    for function in functions:
        bindings = {}
        for number in range(function['start'] + 1, function['end']):
            code = code_only(lines[number - 1])
            # A fresh CreateTrigger splits reused scratch variables such as B9D.
            created = re.fullmatch(r'(?:set|local trigger) (\w+)\s*=\s*CreateTrigger\(\)', code)
            if created:
                bindings[created[1]] = {'trigger': created[1], 'creation_line': number,
                                       'conditions': [], 'actions': [], 'unresolved_attachments': []}
                continue
            registered = re.fullmatch(r'call (SUN|SWN|SYN)\((\w+)\)', code)
            attached = re.fullmatch(
                r'(?:call |set \w+=)TriggerAdd(Condition|Action)\((\w+),\s*(?:Condition\()?function (\w+)\)\)?', code)
            if registered:
                method, variable = registered.groups()
                binding = bindings.setdefault(variable, {
                    'trigger': variable, 'creation_line': None,
                    'conditions': [], 'actions': [], 'unresolved_attachments': []})
                hooks.append({'function': function['name'], 'registration_line': number,
                              'stage': STAGES[method], '_binding': binding})
            elif attached:
                kind, variable, callback = attached.groups()
                binding = bindings.setdefault(variable, {
                    'trigger': variable, 'creation_line': None,
                    'conditions': [], 'actions': [], 'unresolved_attachments': []})
                binding['conditions' if kind == 'Condition' else 'actions'].append({
                    'name': callback, 'attachment_line': number,
                    'definition': definitions.get(callback)})
            elif re.match(r'call (SUN|SWN|SYN)\(', code):
                unresolved.append({'function': function['name'], 'line': number, 'statement': code})
            elif match := re.match(r'(?:call |set \w+=)TriggerAdd(?:Condition|Action)\((\w+),', code):
                binding = bindings.setdefault(match[1], {
                    'trigger': match[1], 'creation_line': None,
                    'conditions': [], 'actions': [], 'unresolved_attachments': []})
                binding['unresolved_attachments'].append({'line': number, 'statement': code})
            else:
                assigned = re.match(r'set (\w+)\s*=', code)
                if assigned and assigned[1] in bindings:
                    # Do not silently carry a trigger identity across an alias assignment.
                    del bindings[assigned[1]]
        # Binding references intentionally survive a scratch-variable reassignment.
    for hook in hooks:
        binding = hook.pop('_binding')
        hook.update(binding)
    return {'scope': 'Lexical candidates only. Conditions/branches and loop execution are not evaluated; '
                     'a registration site is not a live trigger instance or global execution order. '
                     'Bindings are nearest textual assignments within one function, not control-flow analysis.',
            'stage_counts': dict(sorted(Counter(h['stage'] for h in hooks).items())),
            'registrations': hooks, 'unresolved_calls': unresolved}


def main(root):
    source = root / 'raw/war3map.j'
    data = source.read_bytes()
    manifest = json.loads((root / 'manifest.json').read_text())
    entry = next(e for e in manifest['entries'] if e['name'] == 'war3map.j')
    if hashlib.sha256(data).hexdigest() != entry['sha256'] or root.name != manifest['map_sha256']:
        raise ValueError('Source fingerprint mismatch')
    report = inventory(data.decode('utf-8-sig'))
    report.update(map_sha256=root.name, script_sha256=entry['sha256'])
    output = root / 'analysis/damage-hooks.json'
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(report, indent=2, ensure_ascii=False) + '\n')
    print(json.dumps({'output': str(output), 'stage_counts': report['stage_counts'],
                      'unresolved_calls': len(report['unresolved_calls']),
                      'missing_actions': sum(not h['actions'] for h in report['registrations'])}, indent=2))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('extraction', type=Path)
    main(parser.parse_args().extraction)

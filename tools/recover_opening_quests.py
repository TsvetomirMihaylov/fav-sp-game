#!/usr/bin/env python3
"""Recover the reviewed opening quest declarations and Gnoll Fighter source rows."""
import argparse
import hashlib
import json
from pathlib import Path
import re
from recover_slice_units import MAP_SHA256, SCRIPT_SHA256, TABLES, select_row

FUNCTIONS = ('BLO', 'DQO', 'DRO', 'GetLevelScale', 'BVO', 'BWO', 'BXO', 'B0O',
             'VBQ', 'VEQ', 'VHQ', 'VJQ', 'B2O', 'B5O', 'B7O', 'VLQ', 'VVQ')


def recover(extraction):
    manifest = json.loads((extraction / 'manifest.json').read_text())
    if manifest['map_sha256'] != MAP_SHA256:
        raise ValueError('Target map fingerprint mismatch')
    entries = {e['name'].replace('\\', '/'): e for e in manifest['entries']}
    hashes = {}

    def read(name):
        data = (extraction / 'raw' / name).read_bytes()
        digest = hashlib.sha256(data).hexdigest()
        if digest != entries[name]['sha256']:
            raise ValueError(f'Extracted source fingerprint mismatch: {name}')
        hashes[name] = digest
        return data.decode('utf-8-sig')

    script = read('war3map.j')
    if hashes['war3map.j'] != SCRIPT_SHA256:
        raise ValueError('Expected reviewed 8e script')
    functions = {}
    for name in FUNCTIONS:
        match = re.search(r'^function ' + name + r'\b.*?^endfunction', script, re.M | re.S)
        if not match:
            raise ValueError(f'Missing function {name}')
        functions[name] = {'line': script[:match.start()].count('\n') + 1,
                           'end_line': script[:match.end()].count('\n') + 1}
    quests = []
    for number, name, level, giver, callback, scale in (
        (1, 'Village Elder', 1, 'P4C', 'BVO', .4),
        (2, 'Vormur Temple', 2, 'R3C', 'BWO', .4),
        (3, 'Restoring the Portal', 2, 'QXC', 'BXO', 1),
        (6, 'First Class Mail', 2, 'RCC', 'B0O', 1),
        (8, 'Medicinal Purposes', 3, 'TFC', 'B2O', 1),
        (11, 'Eggtastic', 6, 'QHC', 'B5O', 1),
        (12, 'Proving Your Worth', 8, 'PZC', 'B7O', 1),
    ):
        declaration = f'set AW[i]=BLO(i,"{name}",{level},{giver},'
        matches = [(i, s) for i, s in enumerate(script.splitlines(), 1) if s.startswith(declaration)]
        if len(matches) != 1:
            raise ValueError(f'Missing or ambiguous declaration: {name}')
        quests.append({'source_id': number, 'name': name, 'level': level, 'giver': giver,
                       'accept_callback': callback, 'declaration_line': matches[0][0],
                       'base_xp': int(level * 2.5) + 35,
                       'base_gold': int((int(level * 19.25) + 41) / 2),
                       'claim_factor': scale})
    units = {}
    for table, key in TABLES.items():
        name = f'Units/{table}.slk'
        units[table] = {'source': name, **select_row(read(name), key, 'n005')}
    return {'map_sha256': MAP_SHA256, 'source_sha256': hashes,
            'status': 'Source declarations; standalone route geometry and quest UI are adaptations.',
            'quests': quests, 'functions': functions, 'gnoll_fighter': units}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('extraction', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    args.output.write_text(json.dumps(recover(args.extraction), indent=2) + '\n')
    print(f'Recovered opening quest and Gnoll Fighter evidence -> {args.output}')

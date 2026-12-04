#!/usr/bin/env python3
"""Select reviewed Warrior/Spider source records; does not compute final units."""
import argparse
import hashlib
import json
from pathlib import Path
import re

from analyze_map import slk_rows
from recover_broodmother_rewards import MAP_SHA256, number

SCRIPT_SHA256 = '3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920'
TABLES = {'UnitBalance': 'unitBalanceID', 'UnitWeapons': 'unitWeapID',
          'UnitData': 'unitID', 'UnitAbilities': 'unitAbilID'}
SUBSTATS = ['sStr', 'sCon', 'sEnd', 'sDex', 'sRef', 'sInt', 'sWis', 'sSpi', 'sDur']
RECTS = ['M9B', 'NCB', 'NDB', 'NEB', 'NFB', 'NGB', 'NHB', 'NIB', 'NJB', 'NAB', 'NBB',
         'MKA', 'MAA', 'MBA', 'MLA']


def select_row(text, key, rawcode):
    rows = [r for r in slk_rows(text) if r['fields'].get(key) == rawcode]
    if len(rows) != 1:
        raise ValueError(f'Expected one {rawcode} row for {key}, found {len(rows)}')
    return rows[0]


def script_literals(text):
    """Only literal S8O calls and selected Rect assignments, with original lines."""
    vectors, rects = {}, {}
    for line_no, line in enumerate(text.splitlines(), 1):
        if match := re.fullmatch(r'call S8O\(A7D,(true|false),(.+)\)', line):
            key = 'base' if match[1] == 'true' else 'growth'
            values = [number(v, {}) for v in match[2].split(',')]
            if key in vectors or len(values) != 9 or any(type(v) is not int for v in values):
                raise ValueError('Ambiguous or unsupported Warrior CWL vector')
            vectors[key] = {'values': values, 'line': line_no}
        if match := re.fullmatch(r'set (\w+)=Rect\((.+)\)', line):
            if match[1] not in RECTS:
                continue
            coords = [number(v, {}) for v in match[2].split(',')]
            if match[1] in rects or len(coords) != 4:
                raise ValueError('Ambiguous or malformed rectangle')
            rects[match[1]] = {'bounds': coords, 'line': line_no}
    if set(vectors) != {'base', 'growth'} or set(rects) != set(RECTS):
        raise ValueError('Missing reviewed source literals')
    return {'substat_order': SUBSTATS, 'cwl': vectors,
            'rectangles': {key: rects[key] for key in RECTS}}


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
        raise ValueError('Expected the reviewed 8e script')
    units = {rawcode: {} for rawcode in ('H003', 'n00C')}
    for table, key in TABLES.items():
        name = f'Units/{table}.slk'
        text = read(name)
        for rawcode in units:
            units[rawcode][table] = {'source': name, **select_row(text, key, rawcode)}
    return {'map_sha256': MAP_SHA256, 'source_sha256': hashes,
            'status': 'Literal source records, not final character stats or verified walkable geometry.',
            'units': units, **script_literals(script)}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('extraction', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    report = recover(args.extraction)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2) + '\n')
    print(f'Recovered two unit records, CWL vectors and {len(RECTS)} rectangles -> {args.output}')

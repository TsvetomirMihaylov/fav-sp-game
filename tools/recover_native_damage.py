#!/usr/bin/env python3
"""Preserve reviewed damage-boundary evidence; does not execute JASS or natives."""
import argparse
import hashlib
import json
from pathlib import Path
import re

from analyze_map import jass_index
from index_damage_hooks import inventory
from recover_broodmother_rewards import MAP_SHA256
from recover_slice_units import SCRIPT_SHA256

FUNCTIONS = ('L8M', 'QFN', 'QGN', 'QHN', 'SSN', 'S6N', 'TON', 'TPN', 'TQN',
             'TRN', 'WZN', 'LAO', 'M9O', 'CHP', 'IJP', 'B7U', 'HVU',
             'P7U', 'QOU', 'QJU', 'QCU', 'QMU')
HOOK_FUNCTIONS = ('M9O', 'P7U', 'QOU', 'QJU', 'QCU', 'QMU')
MISC_KEYS = ('DefenseArmor', 'AgiDefenseBase', 'AgiDefenseBonus',
             'StrHitPointBonus', 'StrAttackBonus', 'AgiAttackSpeedBonus',
             'IntManaBonus', 'DamageBonusSpells', 'DamageBonusSiege',
             'DamageBonusPierce', 'DamageBonusNormal', 'DamageBonusMagic',
             'DamageBonusHero', 'EtherealDamageBonus', 'DamageBonusChaos')


def misc_literals(text):
    """Read selected numeric literals only from [Misc]; reject missing/duplicates."""
    section, result = None, {}
    for line_no, line in enumerate(text.splitlines(), 1):
        line = line.strip()
        if line.startswith('[') and line.endswith(']'):
            section = line[1:-1]
        elif section == 'Misc' and '=' in line:
            key, raw = line.split('=', 1)
            if key not in MISC_KEYS:
                continue
            if key in result or not re.fullmatch(r'-?\d+(?:\.\d+)?(?:,-?\d+(?:\.\d+)?)*', raw):
                raise ValueError(f'Duplicate or unsupported Misc literal: {key}')
            values = [float(v) for v in raw.split(',')]
            result[key] = {'line': line_no, 'literal': raw,
                           'value': values if ',' in raw else values[0]}
    if set(result) != set(MISC_KEYS):
        raise ValueError('Missing reviewed Misc literals')
    return {key: result[key] for key in MISC_KEYS}


def script_records(text):
    lines = text.splitlines()
    definitions = jass_index(text)['functions']
    records = {}
    for name in FUNCTIONS:
        matches = [f for f in definitions if f['name'] == name]
        if len(matches) != 1:
            raise ValueError(f'Expected one definition: {name}')
        f = matches[0]
        # A normalized body digest supplements the exact whole-file fingerprint.
        body = '\n'.join(lines[f['start'] - 1:f['end']]) + '\n'
        records[name] = {'start': f['start'], 'end': f['end'],
                         'normalized_body_sha256': hashlib.sha256(body.encode()).hexdigest()}
    hooks = inventory(text)['registrations']
    return {'functions': records,
            'hook_sites': {name: [h for h in hooks if h['function'] == name]
                           for name in HOOK_FUNCTIONS}}


def recover(extraction):
    manifest = json.loads((extraction / 'manifest.json').read_text())
    if manifest['map_sha256'] != MAP_SHA256:
        raise ValueError('Target map fingerprint mismatch')
    entries = {e['name'].replace('\\', '/'): e for e in manifest['entries']}
    hashes, texts = {}, {}
    for name in ('war3map.j', 'war3mapMisc.txt'):
        raw = (extraction / 'raw' / name).read_bytes()
        hashes[name] = hashlib.sha256(raw).hexdigest()
        if hashes[name] != entries[name]['sha256']:
            raise ValueError(f'Extracted source fingerprint mismatch: {name}')
        texts[name] = raw.decode('utf-8-sig')
    if hashes['war3map.j'] != SCRIPT_SHA256:
        raise ValueError('Expected the reviewed 8e script')
    return {'map_sha256': MAP_SHA256, 'source_sha256': hashes,
            'status': 'Source locations, literal configuration and lexical hook sites only; '
                      'not native engine behavior or a complete live callback order.',
            'misc': misc_literals(texts['war3mapMisc.txt']),
            **script_records(texts['war3map.j'])}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('extraction', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    report = recover(args.extraction)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2) + '\n')
    print(f'Recovered {len(FUNCTIONS)} function records and {len(MISC_KEYS)} constants -> {args.output}')

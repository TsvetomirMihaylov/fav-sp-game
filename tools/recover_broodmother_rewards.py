#!/usr/bin/env python3
"""Recover the four named Broodmother epic templates from fingerprinted 8e source.

This is a deliberately narrow table reader, not a JASS interpreter or loot simulator.
It preserves source stat IDs and locations; drop conditions are in docs/rewards-v8e.md.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re

MAP_SHA256 = '0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a'


def number(token, constants):
    token = token.strip()
    if token in constants:
        return constants[token]
    if re.fullmatch(r'\$[0-9A-Fa-f]+', token):
        return int(token[1:], 16)
    if re.fullmatch(r'-?\d+', token):
        return int(token)
    if re.fullmatch(r'-?(?:\d+\.\d*|\.\d+)', token):
        return float(token)
    raise ValueError(f'Unsupported numeric expression: {token}')


def recover(text):
    lines = text.splitlines()
    constants, strings = {}, {}
    for line_no, line in enumerate(lines, 1):
        if m := re.fullmatch(r'\s*constant integer (\w+)=(\$[\dA-Fa-f]+|-?\d+)', line):
            constants[m[1]] = number(m[2], {})
        if m := re.fullmatch(r'set JE\[(\$[\dA-Fa-f]+|\d+)\]=(".*")', line):
            index = number(m[1], {})
            # These four names/descriptions contain no JASS-specific escapes.
            value = json.loads(m[2])
            if index in strings and strings[index]['value'] != value:
                raise ValueError(f'Ambiguous JE[{index}] assignment')
            strings[index] = {'value': value, 'line': line_no}

    start = lines.index('function VIM takes nothing returns nothing')
    end = lines.index('endfunction', start)
    result, current, slot = [], None, None
    for offset in range(start + 1, end):
        line, line_no = lines[offset], offset + 1
        if not line.strip():
            continue
        if line == 'set i=1':
            if result:
                break
            slot = 1
        elif line == 'set i=i+1':
            slot += 1
        elif m := re.fullmatch(r'set B8\[A8\]=KUM\(JE\[([^]]+)\],JE\[([^]]+)\],(.*)\)', line):
            name, description = (strings[number(m[i], constants)] for i in (1, 2))
            args = [number(v, constants) for v in m[3].split(',')]
            if len(args) != 7:
                raise ValueError(f'Unexpected KUM arguments at {line_no}')
            current = dict(zip(('slot_id', 'subtype_id', 'required_level', 'rarity_id',
                                'price', 'ability_rawcode_integer', 'item_rawcode_integer'), args))
            current.update(name=name['value'], description=description['value'],
                           definition_line=line_no, name_line=name['line'], stats=[])
            current['item_rawcode'] = args[-1].to_bytes(4, 'big').decode('ascii')
        elif line.startswith('call K4M('):
            m = re.fullmatch(r'call K4M\(B8\[A8\],([^,]+),([^,]+)\)', line)
            if not m or current is None:
                raise ValueError(f'Unsupported stat assignment at {line_no}')
            current['stats'].append({'stat_id': number(m[1], constants),
                                     'value': number(m[2], constants), 'line': line_no})
        elif line == 'set BBL[(1)*(50)+i]=B8[A8]':
            if current is None:
                raise ValueError('Pool entry without an item')
            current.update(pool_slot=slot, pool_assignment_line=line_no)
            result.append(current)
        elif m := re.fullmatch(r'set (RTG|RUG)\[B8\[A8\]\]=(.*)', line):
            current[m[1]] = number(m[2], constants)
        elif line.startswith('set ') or line.startswith('call '):
            # Only known, irrelevant writes in the initial ten-item prefix.
            if not re.fullmatch(r'(?:set (?:i=1|A8=A8\+1|C9L\[\(0\)\*\(20\)\+i\]=B8\[A8\]|MD\[(?:\d+|\$[A-F\d]+)\]=B8\[A8\])|call VHM\(\))', line):
                raise ValueError(f'Unexpected initialization statement at {line_no}: {line}')
        elif not line.startswith('local integer i=0'):
            raise ValueError(f'Unexpected syntax at {line_no}: {line}')
    if [r['pool_slot'] for r in result] != [1, 2, 3, 4] or 'set OD[1]=4' not in lines:
        raise ValueError('Unexpected Broodmother epic pool structure')
    return {'map_sha256': MAP_SHA256, 'script_sha256': hashlib.sha256(text.encode()).hexdigest(),
            'status': 'Verified source templates; not runtime measurements or a complete loot system.',
            'pool': 'BBL[1*50 + slot]', 'items': result}


def main(extraction, output):
    manifest = json.loads((extraction / 'manifest.json').read_text())
    data = (extraction / 'raw/war3map.j').read_bytes()
    expected = next(e['sha256'] for e in manifest['entries'] if e['name'] == 'war3map.j')
    if manifest['map_sha256'] != MAP_SHA256 or hashlib.sha256(data).hexdigest() != expected:
        raise ValueError('Target map/script fingerprint mismatch')
    report = recover(data.decode('utf-8-sig'))
    report['script_sha256'] = expected  # Hash archive bytes, including original line endings.
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')
    print(f'Recovered {len(report["items"])} templates -> {output}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('extraction', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    main(args.extraction, args.output)

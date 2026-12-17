#!/usr/bin/env python3
"""Inventory literal quest/boss declarations; offer call sites are not dependency proofs."""
import argparse
import hashlib
import json
from pathlib import Path
import re
from recover_slice_units import MAP_SHA256, SCRIPT_SHA256


def integer(value):
    return int(value[1:], 16) if value.startswith('$') else int(value)


def recover(extraction):
    manifest = json.loads((extraction / 'manifest.json').read_text())
    if manifest['map_sha256'] != MAP_SHA256:
        raise ValueError('Wrong target map')
    raw = (extraction / 'raw/war3map.j').read_bytes()
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SCRIPT_SHA256:
        raise ValueError('Wrong target script')
    script = raw.decode('utf-8-sig')
    lines = script.splitlines()
    functions = {}
    function = None
    for number, line in enumerate(lines, 1):
        match = re.match(r'function (\w+) takes ', line)
        if match:
            function = match[1]
            functions[function] = {'line': number, 'lines': []}
        if function:
            functions[function]['lines'].append(line)
        if line == 'endfunction':
            functions[function]['end_line'] = number
            function = None
    quest_function = functions['BUO']
    quests = []
    current_id = None
    for offset, line in enumerate(quest_function['lines']):
        if re.fullmatch(r'(?:local integer |set )i=1', line):
            current_id = 1
        elif line == 'set i=i+1':
            current_id += 1
        elif match := re.fullmatch(r'set AW\[i\]=BLO\(i,"([^"]+)",([\d$A-F]+),(\w+),"[^"]+",(true|false)\)', line):
            quests.append({'source_id': current_id, 'name': match[1], 'level': integer(match[2]),
                           'giver_symbol': match[3], 'required_flag': match[4] == 'true',
                           'declaration_line': quest_function['line'] + offset,
                           'accept_callback': 'qInit_', 'initial_offer': False,
                           'reward_callback': None, 'granted_item_rawcode': None,
                           'offer_call_sites': [], 'dependencies_status': 'not inferred from declarations'})
        elif line == 'call BOO(AW[i])':
            quests[-1]['initial_offer'] = True
        elif match := re.fullmatch(r'set KRG\[AW\[i\]\]="(\w+)"', line):
            quests[-1]['accept_callback'] = match[1]
        elif match := re.fullmatch(r'set KUG\[\(AW\[i\]\)\]=\("(\w+)"\)', line):
            quests[-1]['reward_callback'] = match[1]
        elif match := re.fullmatch(r'set KMG\[\(AW\[i\]\)\]=\((\d+)\)', line):
            quests[-1]['granted_item_rawcode'] = int(match[1]).to_bytes(4, 'big').decode('ascii')
    # Fail closed if a new declaration syntax was silently missed.
    if len(quests) != sum('=BLO(' in line for line in quest_function['lines']):
        raise ValueError('Unparsed quest declaration')
    if [q['source_id'] for q in quests] != list(range(1, len(quests) + 1)):
        raise ValueError('Nonsequential quest IDs need review')
    by_id = {q['source_id']: q for q in quests}
    for name, body in functions.items():
        for offset, line in enumerate(body['lines']):
            if match := re.fullmatch(r'call BOO\(AW\[([\d$A-F]+)\]\)', line):
                identifier = integer(match[1])
                if identifier not in by_id:
                    raise ValueError(f'Unknown quest offer ID {identifier}')
                by_id[identifier]['offer_call_sites'].append({'function': name, 'line': body['line'] + offset})
    for quest in quests:
        quest['callbacks'] = {}
        for name in (quest['accept_callback'], quest['reward_callback']):
            if name in functions:
                quest['callbacks'][name] = {k: functions[name][k] for k in ('line', 'end_line')}
    strings = {}
    for number, line in enumerate(lines, 1):
        if match := re.fullmatch(r'set IE\[(\d+)\]="([^"]*)"', line):
            strings[int(match[1])] = (match[2], number)
    bosses = []
    body = functions['GetBossName']
    identifier = None
    for offset, line in enumerate(body['lines']):
        if match := re.fullmatch(r'(?:if|elseif) bossId==(\d+) then', line):
            identifier = int(match[1])
        elif match := re.fullmatch(r'return IE\[(\d+)\]', line):
            title, title_line = strings[int(match[1])]
            bosses.append({'source_id': identifier, 'name': title, 'dispatch_line': body['line'] + offset,
                           'name_line': title_line, 'route_order': None, 'classification': 'unreviewed'})
        elif match := re.fullmatch(r'return "([^"]+)"', line):
            bosses.append({'source_id': identifier, 'name': match[1], 'dispatch_line': body['line'] + offset,
                           'name_line': body['line'] + offset, 'route_order': None, 'classification': 'unreviewed'})
    if [b['source_id'] for b in bosses] != list(range(20)):
        raise ValueError('Boss dispatch changed; review required')
    return {'map_sha256': MAP_SHA256, 'script_sha256': digest,
            'scope': 'BUO literal quest declarations and GetBossName index, not exhaustive gameplay or route order',
            'quests': quests, 'bosses': bosses}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('extraction', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    result = recover(args.extraction)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
    print(f"Recovered {len(result['quests'])} quest declarations and {len(result['bosses'])} boss IDs")

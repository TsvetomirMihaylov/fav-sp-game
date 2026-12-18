#!/usr/bin/env python3
"""Recover reviewed progression/build inputs, not an executable JASS model."""
import argparse
import hashlib
import json
from pathlib import Path
import re

from analyze_map import sections, slk_rows
from recover_content_inventory import integer, recover as content_inventory
from recover_slice_units import MAP_SHA256, SCRIPT_SHA256

NUM = r'[\d$A-F]+'


def functions(script):
    result = {}
    current = None
    lines = []
    for number, line in enumerate(script.splitlines(), 1):
        if match := re.match(r'function (\w+) takes ', line):
            current = match[1]
            result[current] = {'line': number}
            lines = []
        if current:
            lines.append(line)
        if line == 'endfunction' and current:
            result[current]['body'] = '\n'.join(lines)
            current = None
    return result



def evidence(body):
    return {'line': body['line'], 'end_line': body['line'] + body['body'].count('\n'),
            'body_sha256': hashlib.sha256(body['body'].encode()).hexdigest()}


def require(body, fragment):
    if fragment not in body['body']:
        raise ValueError(f'Reviewed source constraint changed: {fragment}')


def strings(script, array):
    return {integer(m[1]): m[2] for m in re.finditer(
        rf'^set {array}\[({NUM})\]="([^"\n]*)"$', script, re.M)}


def rawcode(value):
    return int(value).to_bytes(4, 'big').decode('ascii')


def clean_name(value):
    return re.sub(r'\|c[0-9a-fA-F]{8}|\|r', '', value)


def story_sequence(bodies, bosses):
    """TXM stages and boss identity are different numbering systems."""
    result = []
    for name, function in bodies.items():
        for match in re.finditer(rf'^call TXM\(({NUM}),([^\n,]+)\)$', function['body'], re.M):
            ids = {int(m[1]) for m in re.finditer(r'RYO\(\w+,(\d+)\)', function['body'])}
            if len(ids) != 1:
                raise ValueError(f'Ambiguous boss identity in {name}')
            boss_id = ids.pop()
            result.append({'challenge_stage': integer(match[1]), 'boss_id': boss_id,
                           'name': bosses[boss_id], 'handler': name,
                           'qualification_expression': match[2],
                           'line': function['line'] + function['body'][:match.start()].count('\n'),
                           'ordinary_travel_gate': False})
    result.sort(key=lambda row: row['challenge_stage'])
    if [r['challenge_stage'] for r in result] != list(range(17)):
        raise ValueError('Expected exactly 17 ordered challenge stages')
    return result


def early_talents(bodies, labels):
    result = {}
    body = bodies['MPN']
    for offset, line in enumerate(body['body'].splitlines()):
        if m := re.fullmatch(rf'call MKN\(XL\[i\],(\d+),1,(?:KE\[({NUM})\]|"([^"]+)")\)', line):
            slot = int(m[1])
            if slot in result:
                raise ValueError('Duplicate talent slot')
            result[slot] = {'slot': slot, 'name': labels[integer(m[2])] if m[2] else m[3],
                            'line': body['line'] + offset, 'prerequisite_slot': None,
                            'excluded_slots': []}
        elif m := re.fullmatch(rf'call MNN\(XL\[i\],(\d+),([35]),({NUM})\)', line):
            result[int(m[1])]['max_rank' if m[2] == '3' else 'required_level'] = integer(m[3])
        elif m := re.fullmatch(r'call MHN\(XL\[i\],(\d+),(\d+)\)', line):
            result[int(m[1])]['prerequisite_slot'] = int(m[2])
    early = [r for r in result.values() if r['required_level'] <= 10]
    if len(early) != 10 or any('max_rank' not in r for r in early):
        raise ValueError('Early talent table needs review')
    require(bodies['A6U'], 'if(A8U and BAU==BBU)or(not A8U)then')
    require(bodies['A6U'], 'set ABS=(S8G[S9G[M8L]+8]==0)')
    require(bodies['A6U'], 'set ABS=(S8G[S9G[M8L]+6]==0)')
    result[6]['excluded_slots'] = [8]
    result[8]['excluded_slots'] = [6]
    return sorted(early, key=lambda row: row['slot'])


def unit_templates(bodies, unit_names):
    """Inventory all reviewed encounter/elite/add templates, including variants."""
    body = bodies['U6P']
    index = None
    result = []
    current = None
    for offset, line in enumerate(body['body'].splitlines()):
        if m := re.fullmatch(rf'set id=({NUM})', line):
            index = integer(m[1])
        elif line == 'set id=id+1':
            if index is None:
                raise ValueError('Template index has no initializer')
            index += 1
        elif m := re.fullmatch(rf'set J9A\[(J[678]A)\[id\]\]=UYP\((\d+),({NUM}),\1\[id\]\)', line):
            raw = rawcode(m[2])
            current = {'table': m[1], 'template_id': index, 'rawcode': raw,
                       'name': clean_name(unit_names[raw]['fields']['Name']['value']),
                       'region_group': integer(m[3]), 'line': body['line'] + offset,
                       'reward_override': None}
            result.append(current)
        elif m := re.fullmatch(rf'call U0P\(J9A\[(J[678]A)\[id\]\],({NUM}),({NUM})\)', line):
            if current is None or current['table'] != m[1]:
                raise ValueError('Reward override lacks matching template')
            current['reward_override'] = {'xp': integer(m[2]), 'gold': integer(m[3]),
                                          'line': body['line'] + offset}
    counts = {table: sum(r['table'] == table for r in result) for table in ('J6A', 'J7A', 'J8A')}
    if counts != {'J6A': 36, 'J7A': 42, 'J8A': 77}:
        raise ValueError(f'Template coverage changed: {counts}')
    if len({(r['table'], r['template_id']) for r in result}) != len(result):
        raise ValueError('Duplicate encounter template')
    return result


def class_selection(script, bodies, unit_names):
    placed = {m[1]: (rawcode(m[2]), script[:m.start()].count('\n') + 1)
              for m in re.finditer(r'^set (\w+)=CreateUnit\(p,(\d+),.*$', script, re.M)}
    require(bodies['CUP'], 'if BGD[p]>=19 then')
    require(bodies['CUP'], 'set DWD[p]=CreateUnit(Player(p),(GetUnitTypeId((BFD[BGD[p]])))')
    result = []
    for m in re.finditer(rf'^set BFD\[({NUM})\]=(\w+)$', script, re.M):
        index = integer(m[1])
        raw, line = placed[m[2]]
        result.append({'selection_id': index, 'rawcode': raw,
                       'name': unit_names[raw]['fields']['Name']['value'],
                       'selectable': index < 19, 'placeholder_symbol': m[2],
                       'selection_line': script[:m.start()].count('\n') + 1,
                       'placement_line': line, 'forms': []})
    if [r['selection_id'] for r in result] != list(range(1, 21)):
        raise ValueError('Class selection inventory changed')
    # WQM groups transformed rawcodes with the base class. Its reverse mapping
    # follows these branches; only compare the forward unit-type branches here.
    for m in re.finditer(r'(?:if|elseif) (ut==\d+(?: or ut==\d+)*) then\nreturn ([\d$A-F]+)',
                         bodies['WQM']['body']):
        rawcodes = [rawcode(v) for v in re.findall(r'ut==(\d+)', m[1]) if int(v) > 1000]
        if not rawcodes:
            continue
        for row in result:
            if row['rawcode'] in rawcodes:
                row['forms'] = [r for r in rawcodes if r != row['rawcode']]
    return result


def generated_armor(bodies):
    body = bodies['V6O']
    arrays = {}
    for m in re.finditer(r'^set (\w+)\[(\d+)\]=([^\n]+)$', body['body'], re.M):
        arrays.setdefault(m[1], {})[int(m[2])] = m[3]
    def val(array, index):
        return float(arrays[array][index])
    return {'initializer': 'V6O', 'evidence': evidence(body),
            'tiers': [{'index': i, 'material': arrays['W6'][i].strip('"'),
                       'required_level': int(arrays['V6'][i])} for i in range(4)],
            'slots': [{'source_slot': int(arrays['Y6'][i]), 'name': arrays['Z6'][i].strip('"'),
                       'base_armor': val('A7', i), 'armor_per_required_level': val('B7', i),
                       'price_multiplier': val('D7', i)} for i in range(7)],
            'reviewed_affixes': [
                {'name': "Striker's", 'stat': 'attack_power', 'base': val('K6', 0),
                 'per_required_level': val('L6', 0), 'price_addition': val('N6', 0)},
                {'name': 'Guardian', 'stat': 'max_health', 'base': val('Q6', 0),
                 'per_required_level': val('R6', 0), 'price_addition': val('T6', 0)}],
            'bounds': 'Local literal inputs only. Other affixes inherit arrays; no claim of full generated pool or acquisition probability.'}


def region_inventory(script, labels):
    """Audio/region labels and rectangle membership, not exit connectivity."""
    rows = []
    current = None
    for line_no, line in enumerate(script.splitlines(), 1):
        if line == 'set ZQ[i]=CreateRegion()':
            current = {'declaration_line': line_no, 'name': None, 'rectangles': []}
            rows.append(current)
        elif current and (m := re.fullmatch(r'set BR\[i\]=(?:IE\[([\d$A-F]+)\]|"([^"]+)")', line)):
            current['name'] = labels[integer(m[1])] if m[1] else m[2]
        elif current and (m := re.fullmatch(r'call RegionAddRect\(ZQ\[i\],(\w+)\)', line)):
            current['rectangles'].append(m[1])
        elif line == 'endfunction':
            current = None
    if not rows or any(not r['rectangles'] for r in rows):
        raise ValueError('Region inventory has empty or missing definitions')
    for row in rows:
        row['id'] = 'region_' + row['rectangles'][0]
    if len({r['id'] for r in rows}) != len(rows):
        raise ValueError('Region identifiers are ambiguous')
    return rows


def recover(extraction):
    inventory = content_inventory(extraction)  # verifies exact map and script
    manifest = json.loads((extraction / 'manifest.json').read_text())
    entries = {e['name'].replace('\\', '/'): e for e in manifest['entries']}
    hashes = {}
    def read(name):
        raw = (extraction / 'raw' / name).read_bytes()
        digest = hashlib.sha256(raw).hexdigest()
        if digest != entries[name]['sha256']:
            raise ValueError(f'Wrong source fingerprint: {name}')
        hashes[name] = digest
        return raw.decode('utf-8-sig')
    script = read('war3map.j').replace('\r\n', '\n')
    bodies = functions(script)
    unit_names = {r['id']: r for r in sections(read('Units/HumanUnitFunc.txt'))}
    item_names = {r['id']: r for r in sections(read('Units/ItemFunc.txt'))}
    item_rows = {r['fields']['itemID']: r for r in slk_rows(read('Units/ItemData.slk'))}
    bosses = {r['source_id']: r['name'] for r in inventory['bosses']}
    unit_rows = {r['fields']['unitBalanceID']: r for r in slk_rows(read('Units/UnitBalance.slk'))}
    templates = unit_templates(bodies, unit_names)
    for template in templates:
        row = unit_rows[template['rawcode']]
        template['base_unit_inputs'] = {k: row['fields'][k] for k in
                                       ('level', 'HP', 'def', 'bounty', 'bountydice', 'bountysides')
                                       if k in row['fields']}
        template['unit_balance_line'] = row['line_start']
    selected = ['TXM', 'DOO', 'WAR', 'B6O', 'HVO', 'HWO', 'H0O', 'VIM', 'VZQ',
                'InitGardensQuests', 'AAS', 'WAQ', 'B7O', 'MPN', 'A6U', 'CIP', 'CNP',
                'H9O', 'CUP', 'WQM', 'XJO', 'ZLO', 'U6P']
    # Fail closed on the reviewed class-specific quest reward chain.
    for name, fragment in [
        ('HVO', 'elseif ut==1211117619 then\nreturn 2'),
        ('B6O', 'call HWO(DW,$C)'),
        ('H0O', 'set CTL[($C)*(50)+2]=C9L[(0)*(20)+5]'),
        ('VIM', 'KUM(JE[8],JE[9],J4,O4,8,3,$88,1110455884,1227895873)'),
        ('CIP', 'set SVG[XS[XTG[M8L]]]=1'),
        ('CNP', 'if ModuloInteger(CQP,2)==0 then\nset SVG[XS[p]]=SVG[XS[p]]+1')]:
        require(bodies[name], fragment)
    progress = []
    for name, body in bodies.items():
        for m in re.finditer(rf'^call DOO\(({NUM})\)$', body['body'], re.M):
            progress.append({'from': integer(m[1]), 'to': integer(m[1]) + 1, 'handler': name,
                             'line': body['line'] + body['body'][:m.start()].count('\n')})
    progress.sort(key=lambda r: r['from'])
    if [r['from'] for r in progress] != list(range(19)):
        raise ValueError('Progress milestone coverage changed')
    consumables = []
    for actual, shop in [('I03V', 'I0HA'), ('I03U', 'I0HE'), ('I05A', 'I0H4')]:
        data = item_rows[actual]
        name = item_names[actual]
        sellers = [{'rawcode': r['id'], 'name': r['fields']['Name']['value'],
                    'area': r['fields'].get('EditorSuffix', {}).get('value', ''),
                    'line': r['fields']['Sellitems']['line']}
                   for r in unit_names.values() if shop in r['fields'].get('Sellitems', {}).get('value', '').split(',')]
        if not any("Tol'Calm" in r['area'] for r in sellers):
            raise ValueError('Early consumable has no Tol\'Calm seller')
        consumables.append({'rawcode': actual, 'shop_rawcode': shop,
                            'name': clean_name(name['fields']['Name']['value']),
                            'tooltip': name['fields']['Ubertip'],
                            'item_data': {k: data['fields'][k] for k in
                                          ('Level', 'abilList', 'cooldownID', 'uses', 'goldcost', 'stockMax', 'stockRegen')},
                            'item_data_line': data['line_start'], 'sellers': sellers,
                            'evidence_state': 'shop/object/tooltip; executable effect audit belongs to P03'})
    return {'map_sha256': MAP_SHA256, 'script_sha256': SCRIPT_SHA256, 'files': hashes,
            'scope': 'Reviewed P01 constraints. Challenge order, travel counters, selection IDs and templates are distinct.',
            'functions': {name: evidence(bodies[name]) for name in selected},
            'story_challenge': story_sequence(bodies, bosses), 'progress_milestones': progress,
            'classes': class_selection(script, bodies, unit_names),
            'encounter_templates': templates,
            'regions': region_inventory(script, strings(script, 'IE')),
            'warrior_early_talents': early_talents(bodies, strings(script, 'KE')),
            'warrior_base_talent_points': {'1': 1, '2': 2, '4': 3, '6': 4, '8': 5, '9': 5, '10': 6},
            'talent_prerequisite_rule': 'Prerequisite must be at its maximum rank; stance slots6/8 exclude each other.',
            'proving_warrior_reward': {'quest_id': 12, 'class_reward_index': 2, 'template_index': 5,
                                      'name': strings(script, 'JE')[8], 'required_level': 8,
                                      'rawcode': rawcode(1227895873),
                                      'availability': 'After Broodmother completion and quest reward claim; never pre-first-kill'},
            'generated_armor': generated_armor(bodies),
            'equipment_vendors': [{'rawcode': code, 'area': unit_names[code]['fields']['EditorSuffix'],
                                   'source_symbol': symbol, 'generated_tier': tier}
                                  for code, symbol, tier in [('n00L', 'PMC', 0), ('n04R', 'OXC', 1)]],
            'early_consumables': consumables}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('extraction', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    result = recover(args.extraction)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
    print(f"Recovered {len(result['story_challenge'])} story stages, {len(result['classes'])} selection entries, "
          f"{len(result['encounter_templates'])} encounter templates and early Warrior inputs")

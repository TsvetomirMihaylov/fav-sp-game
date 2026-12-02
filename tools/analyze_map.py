#!/usr/bin/env python3
"""Decode legacy object data and index source evidence; never execute JASS."""

import argparse
import hashlib
import json
from pathlib import Path
import re
import struct


class Reader:
    def __init__(self, data):
        self.data, self.offset = data, 0

    def take(self, size):
        if size < 0 or self.offset + size > len(self.data):
            raise ValueError(f"Truncated binary at {self.offset}, requested {size} bytes")
        value = self.data[self.offset:self.offset + size]
        self.offset += size
        return value

    def integer(self):
        return struct.unpack('<i', self.take(4))[0]

    def string(self):
        end = self.data.find(b'\0', self.offset)
        if end < 0:
            raise ValueError(f"Unterminated string at {self.offset}")
        return self.take(end - self.offset + 1)[:-1].decode('utf-8', errors='strict')

    def count(self):
        count = self.integer()
        if not 0 <= count <= 100000:
            raise ValueError(f"Implausible record count {count}")
        return count


def objects_v2(data, leveled):
    """Strict v2 reader: preserves float32 bytes and checks complete consumption."""
    reader = Reader(data)
    version = reader.integer()
    if version != 2:
        raise ValueError(f"Only object format v2 supported, found {version}")
    result = {'version': version}
    for table in ('original', 'custom'):
        result[table] = []
        for _ in range(reader.count()):
            record = {'offset': reader.offset, 'base_id': reader.take(4).decode('latin1'),
                      'new_id': reader.take(4).decode('latin1'), 'modifications': []}
            for _ in range(reader.count()):
                mod = {'offset': reader.offset, 'id': reader.take(4).decode('latin1'),
                       'type': reader.integer()}
                if leveled:
                    mod.update(level=reader.integer(), column=reader.integer())
                if mod['type'] == 0:
                    mod['value'] = reader.integer()
                elif mod['type'] in (1, 2):
                    raw = reader.take(4)
                    mod.update(value=struct.unpack('<f', raw)[0], float32_le_hex=raw.hex())
                elif mod['type'] == 3:
                    mod['value'] = reader.string()
                else:
                    raise ValueError(f"Unknown modification type {mod['type']}")
                terminator = reader.take(4).decode('latin1')
                if terminator not in ('\0' * 4, record['base_id'], record['new_id']):
                    raise ValueError(f"Unexpected object terminator at {reader.offset - 4}")
                record['modifications'].append(mod)
            result[table].append(record)
    if reader.offset != len(data):
        raise ValueError(f"Unconsumed object bytes: {len(data) - reader.offset}")
    result['bytes_consumed'] = reader.offset
    return result


def slk_fields(line):
    # SYLK doubles quotes inside strings; semicolons in strings are not separators.
    return re.findall(r'(?:[^;"\r\n]|"(?:[^"]|"")*")+', line)


def slk_rows(text):
    """Read this map's K-last UTF-8 tables, retaining source error cells.

    Coordinate state also changes on F records (see docs/tooling.md).
    This is not a general spreadsheet formula evaluator.
    """
    cells, lines, cell_lines = {}, {}, {}
    x = y = None
    for number, line in enumerate(text.splitlines(), 1):
        if not line.startswith(('C;', 'F;')):
            continue
        # These exported tables place K last. Keep that entire suffix: some
        # localized source labels contain unescaped interior quotes.
        prefix, separator, value_token = line.partition(';K')
        fields = slk_fields(prefix)[1:]
        if separator:
            fields.append('K' + value_token)
        value = None
        for field in fields:
            if field.startswith('X'):
                x = int(field[1:])
            elif field.startswith('Y'):
                y = int(field[1:])
            elif field.startswith('K') and line.startswith('C;'):
                value = field[1:]
                if value.startswith('"') and value.endswith('"'):
                    value = value[1:-1].replace('""', '"')
                elif value.startswith('#'):
                    # Preserve source spreadsheet errors; never turn them into
                    # a usable numeric game stat or silently replace with zero.
                    value = {'sylk_error': value}
                else:
                    value = float(value) if '.' in value or 'e' in value.lower() else int(value)
        if value is not None:
            if x is None or y is None:
                raise ValueError(f"Missing SYLK coordinates at {number}")
            if (x, y) in cells:
                raise ValueError(f"Duplicate SYLK cell {(x, y)}")
            cells[x, y] = value
            cell_lines[x, y] = number
            lines.setdefault(y, []).append(number)
    headers = {x: str(v) for (x, y), v in cells.items() if y == 1}
    rows, field_lines = {}, {}
    for (x, y), value in cells.items():
        if y != 1:
            if x not in headers:
                raise ValueError(f"Missing SYLK column header {x}")
            rows.setdefault(y, {})[headers[x]] = value
            field_lines.setdefault(y, {})[headers[x]] = cell_lines[x, y]
    return [{'row': y, 'line_start': min(lines[y]), 'line_end': max(lines[y]), 'fields': fields,
             'field_lines': field_lines[y]}
            for y, fields in sorted(rows.items())]


def sections(text):
    result, current = [], None
    for number, line in enumerate(text.splitlines(), 1):
        if line.startswith('[') and line.endswith(']'):
            current = {'id': line[1:-1], 'line': number, 'fields': {}}
            result.append(current)
        elif current is not None and '=' in line and not line.startswith('//'):
            key, value = line.split('=', 1)
            current['fields'][key] = {'value': value, 'line': number}
    return result


def jass_index(text):
    functions, strings, current = [], [], None
    for number, line in enumerate(text.splitlines(), 1):
        match = re.match(r'^function (\w+) takes (.*?) returns (\w+)$', line)
        if match:
            current = {'name': match[1], 'arguments': match[2], 'returns': match[3],
                       'start': number, 'calls': set(), 'callbacks': set()}
        elif current is not None:
            if line == 'endfunction':
                current.update(end=number, calls=sorted(current['calls']), callbacks=sorted(current['callbacks']))
                functions.append(current)
                current = None
            else:
                code = re.sub(r'"(?:\\.|[^"\\])*"', '""', line).split('//', 1)[0]
                current['calls'].update(re.findall(r'\b(\w+)\(', code))
                current['callbacks'].update(re.findall(r'\bfunction (\w+)', code))
        match = re.match(r'^set (\w+)\[([^]]+)\]="((?:\\.|[^"\\])*)"$', line)
        if match:
            strings.append({'array': match[1], 'index_expression': match[2],
                            'raw_jass_string': match[3], 'line': number})
    if current is not None:
        raise ValueError('Unterminated JASS function')
    return {'line_count': len(text.splitlines()), 'functions': functions,
            'literal_string_assignments': strings,
            'limitation': 'Lexical index, not a JASS interpreter; trigger dispatch needs manual tracing.'}


def analyze(root):
    raw, output = root / 'raw', root / 'analysis'
    output.mkdir(exist_ok=True)
    summary = {'map_sha256': root.name, 'objects': {}, 'tables': {}, 'text_tables': {},
               'source_errors': []}
    def save(name, value):
        (output / name).write_text(json.dumps(value, indent=2, ensure_ascii=False, allow_nan=False) + '\n')
    for file, kind, leveled in [('war3map.w3a', 'abilities', True), ('war3map.w3h', 'buffs', False)]:
        content = (raw / file).read_bytes()
        parsed = objects_v2(content, leveled)
        save(kind + '.json', parsed)
        summary['objects'][kind] = {k: len(parsed[k]) for k in ('original', 'custom')}
        summary['objects'][kind].update(bytes_consumed=parsed['bytes_consumed'],
                                       sha256=hashlib.sha256(content).hexdigest())
    for file in sorted(raw.rglob('*.slk')):
        rows = slk_rows(file.read_text(encoding='utf-8-sig'))
        save(file.stem + '.json', rows)
        summary['tables'][str(file.relative_to(raw))] = len(rows)
        for row in rows:
            for field, value in row['fields'].items():
                if isinstance(value, dict) and 'sylk_error' in value:
                    summary['source_errors'].append({
                        'file': str(file.relative_to(raw)), 'row': row['row'],
                        'field': field, 'line': row['field_lines'][field], **value})
    for file in sorted(raw.rglob('*.txt')):
        data = sections(file.read_text(encoding='utf-8-sig'))
        if data:
            save(file.stem + '.json', data)
            summary['text_tables'][str(file.relative_to(raw))] = len(data)
    reader = Reader((raw / 'war3map.w3i').read_bytes())
    info = {'format_version': reader.integer(), 'saves': reader.integer(), 'editor_version': reader.integer()}
    for key in ('name', 'author', 'description', 'recommended_players'):
        info[key] = reader.string()
    info['decoded_prefix_bytes'] = reader.offset
    info['limitation'] = 'Header strings only; remaining map-info structures are not decoded.'
    save('info-header.json', info)
    summary['info'] = info
    index = jass_index((raw / 'war3map.j').read_text(encoding='utf-8-sig'))
    save('jass-index.json', index)
    summary['jass'] = {'lines': index['line_count'], 'functions': len(index['functions']),
                       'literal_string_assignments': len(index['literal_string_assignments'])}
    save('summary.json', summary)
    print(json.dumps(summary, indent=2, ensure_ascii=False))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('extraction', type=Path)
    analyze(parser.parse_args().extraction)

#!/usr/bin/env python3
"""Verify extraction integrity and compare independent legacy object decoders."""
import argparse
import hashlib
import json
import math
from pathlib import Path

from extract_map import safe_path, sha256


def verify(root, source):
    manifest = json.loads((root / 'manifest.json').read_text())
    if sha256(source) != manifest['map_sha256'] or root.name != manifest['map_sha256']:
        raise ValueError('Map, manifest, and extraction directory fingerprints differ')
    if not manifest['enumeration_complete'] or not manifest['source_unchanged']:
        raise ValueError('Extraction was incomplete or changed its source')
    verified = 0
    for entry in manifest['entries'] + manifest['probes']:
        if entry['status'] != 'extracted':
            if not entry.get('standard_probe'):
                raise ValueError(f"Unextracted enumerated entry: {entry['name']}")
            continue
        content = safe_path(root, entry['output']).read_bytes()
        if len(content) != entry['size'] or hashlib.sha256(content).hexdigest() != entry['sha256']:
            raise ValueError(f"Extracted file changed: {entry['name']}")
        verified += 1
    comparisons = {}
    for kind in ('abilities', 'buffs'):
        primary = json.loads((root / 'analysis' / f'{kind}.json').read_text())
        secondary = json.loads((root / 'decoded' / f'{kind}.json').read_text())
        fields = normalized_strings = rounded_floats = nul_ids = 0
        for table in ('original', 'custom'):
            if len(primary[table]) != len(secondary[table]):
                raise ValueError(f'{kind}: object counts differ')
            for record in primary[table]:
                key = record['base_id'] if table == 'original' else record['new_id'] + ':' + record['base_id']
                other = secondary[table][key]
                if len(record['modifications']) != len(other):
                    raise ValueError(f'{kind}/{key}: modification counts differ')
                for a, b in zip(record['modifications'], other):
                    expected = {k: v for k, v in a.items() if k not in ('offset', 'float32_le_hex')}
                    expected['type'] = ['int', 'real', 'unreal', 'string'][a['type']]
                    expected.setdefault('level', 0)
                    expected.setdefault('column', 0)
                    # readChars substitutes ASCII '0' for NUL bytes. Preserve
                    # primary raw IDs; normalize only the comparison view.
                    nul_ids += '\0' in expected['id']
                    expected['id'] = expected['id'].replace('\0', '0')
                    b = dict(b)
                    # wc3maptranslator 4.0.4 W3Buffer reads strings byte by byte
                    # as Latin-1. Compare its original bytes as UTF-8, strictly.
                    if a['type'] == 3:
                        converted = b['value'].encode('latin1').decode('utf-8')
                        normalized_strings += converted != b['value']
                        b['value'] = converted
                    elif a['type'] in (1, 2):
                        # The secondary decoder rounds to 3 decimal places.
                        # It can validate layout, not exact float precision.
                        if not math.isclose(a['value'], b['value'], rel_tol=0, abs_tol=0.000500001):
                            raise ValueError(f'{kind}/{key}: float differs beyond decoder rounding')
                        rounded_floats += a['value'] != b['value']
                        b['value'] = a['value']
                    if expected != b:
                        raise ValueError(f'{kind}/{key}: mismatch at source byte {a["offset"]}')
                    fields += 1
        comparisons[kind] = {'matching_modifications': fields,
                             'utf8_normalized_strings': normalized_strings,
                             'nul_field_ids_normalized_for_comparison': nul_ids,
                             'floats_matching_within_secondary_rounding': rounded_floats}
    report = {'map_sha256': root.name, 'verified_extracted_files': verified,
              'object_comparisons': comparisons,
              'scope': 'Extraction/decoder consistency only; secondary floats have 0.000500001 absolute tolerance. No Warcraft runtime validation.'}
    (root / 'analysis/verification.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(report, indent=2))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('extraction', type=Path)
    parser.add_argument('map', type=Path)
    args = parser.parse_args()
    verify(args.extraction, args.map)

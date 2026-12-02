#!/usr/bin/env node
// Decode recovered object files without changing or executing source content.
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const { ObjectsTranslator } = require('wc3maptranslator');
const root = process.argv[2];
if (!root) throw new Error('Usage: node tools/decode_objects.cjs extracted/<sha256>');
const output = path.join(root, 'decoded');
fs.mkdirSync(output, { recursive: true });
// This release handles the map's v2 objects. Its map-info reader does not
// consume this w3i correctly; analyze_map.py reads only the verified header.
const jobs = [['war3map.w3a', 'abilities'], ['war3map.w3h', 'buffs']];
const records = [];
for (const [file, type] of jobs) {
  const buffer = fs.readFileSync(path.join(root, 'raw', file));
  try {
    const result = ObjectsTranslator.warToJson(type, buffer);
    fs.writeFileSync(path.join(output, `${type}.json`), JSON.stringify(result.json, null, 2) + '\n');
    const record = { file, type, status: 'decoded', sha256: crypto.createHash('sha256').update(buffer).digest('hex') };
    if (type !== 'info') {
      record.original = Object.keys(result.json.original).length;
      record.custom = Object.keys(result.json.custom).length;
    }
    records.push(record);
  } catch (error) {
    records.push({ file, type, status: 'failed', error: error.message });
    process.exitCode = 1;
  }
}
fs.writeFileSync(path.join(output, 'decoder-report.json'), JSON.stringify({ tool: 'wc3maptranslator', version: require('wc3maptranslator/package.json').version, records }, null, 2) + '\n');
console.log(JSON.stringify(records, null, 2));

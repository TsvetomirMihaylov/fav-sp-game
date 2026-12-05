# Reproducing the 8e source analysis

For the runnable standalone project, engine version, local saves and Godot checks, see [game/README.md](../game/README.md). The source tools below remain development evidence; Warcraft save-code and native-event emulation are not requirements for the game under the [current standalone scope](standalone-decisions.md).

Run from the repository root. Raw maps, extracted assets, dependencies, and bulk analysis JSON remain ignored by Git. Reviewed slice data under `data/source/` is checked in. Never execute the recovered JASS as host code.

```sh
python3 tools/map_intake.py maps/TKoK_Eastern-3515-8e.w3x
python3 tools/extract_map.py maps/TKoK_Eastern-3515-8e.w3x
tkok_extract=extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a
python3 tools/analyze_map.py "$tkok_extract"
python3 tools/index_damage_hooks.py "$tkok_extract"
python3 tools/recover_broodmother_rewards.py "$tkok_extract" data/source/v8e/broodmother_epics.json
python3 -m unittest discover -s tests -v

# Optional independent legacy decoder and integrity comparison:
npm ci --ignore-scripts --no-audit --no-fund
node tools/decode_objects.cjs "$tkok_extract"
python3 tools/verify_analysis.py "$tkok_extract" maps/TKoK_Eastern-3515-8e.w3x
```

Python 3.11+ is needed for `hashlib.file_digest`. Node 24+ is declared in package.json. The Python analyzer has no third-party dependencies. Extraction needs a compatible StormLib Linux ABI; the existing installation is `.tools/stormlib/root/usr/lib/libstorm.so.9.22.0`, with libtommath/libtomcrypt unpacked beside it. On a new machine install a compatible system StormLib or pass `--library /path/to/libstorm.so`. The extractor locates the existing local installation first, then a system library. No game engine is required for analysis.

## Outputs and limits

- `manifest.json`: enumerated members, extra standard probes, sizes, hashes, extraction outcomes, and source-unchanged check. Complete enumeration means all entries returned by this reader were handled, not proof that no protected or unnamed content exists.
- `analysis/abilities.json`, `buffs.json`: strict version-2 object decoding with byte offsets, original/custom IDs, field IDs, levels/columns, and exact float32 bytes. Truncation, invalid terminators, and trailing bytes are rejected. Inherited engine data is not filled in.
- `analysis/Unit*.json`, `ItemData.json`, and other table JSON: source fields and line locations. These are raw definitions, not final script-modified combat values.
- `analysis/info-header.json`: first 289 bytes of the map-info structure only.
- `analysis/jass-index.json`: lexical function/call/callback and string-assignment index. It does not resolve trigger dispatch or interpret JASS.
- `analysis/summary.json`: counts, identity, and source errors. `analysis/verification.json`: optional independent comparison results.

The SLK reader targets this map's UTF-8 exports with K last; it is not a general spreadsheet reader. Some source labels use unescaped interior quotes. F formatting records change the current cell coordinates, which must be carried into subsequent C value records. This is documented in [SheetJS's SYLK format notes](https://oss.sheetjs.com/notes/sylk/#global-state). Actual duplicate coordinates still fail. Two `#VALUE!` stockRegen cells remain tagged errors rather than becoming numeric stats.

## Independent decoder limitations

`wc3maptranslator` is pinned to 4.0.4 for legacy object support. Inspection of its installed `dist/W3Buffer.js` confirms that it rounds floats to three decimals, reads string bytes as Latin-1, and replaces NUL characters in field IDs with ASCII zero. Its map-info reader fails on this file, so the wrapper decodes only abilities and buffs.

**Use the Python output as the primary evidence.** The comparison normalizes the Node decoder's UTF-8 strings and NUL-ID substitution in memory, and allows an absolute float difference of at most 0.000500001. It never rewrites primary evidence. This verifies record layout and values within the secondary decoder's limits; it is not bit-exact float corroboration.

On 2026-12-02: 15,488 ability modifications and 3,388 buff modifications matched under those rules; 115 strings required encoding normalization, 470 ability floats differed due to rounding, and one ability field contained a NUL. All 1,610 extracted hashes matched. Nine regression tests passed, including coordinate carry, source errors, binary truncation, string/comment call filtering, and extraction path safety. No original-game runtime tests have been performed.

## Callback and arithmetic analysis added 2026-12-03

`index_damage_hooks.py` writes `analysis/damage-hooks.json`: 43 IU, 236 LU, and 41 OU lexical registration sites, with action/condition locations. All sites have actions and no unresolved attachments for this map. The binding model is textual within each function; it is not control-flow or reachability analysis. See [inventory limits](damage-hooks-v8e.md).

`reference_math.py` contains source-arithmetic studies only. The test suite checks 73 manually calculated cases from `tests/fixtures/source_math_v8e.json` plus parser, trigger-binding, and recalculation regressions. These use Python binary64 and do not replace original-runtime or JASS-precision tests. Run them with the same unittest command above. These tools are not part of the future Windows installation requirements.

## Reward recovery added 2026-12-04

`recover_broodmother_rewards.py` is a narrow reader for the initial VIM Broodmother epic pool. It preserves UTF-8 names, source stat IDs, rawcodes, and line references; rejects unknown expressions in the parsed prefix; and verifies the target map/script fingerprint. It is not a general JASS evaluator. See [reward conditions and unresolved ordinary drops](rewards-v8e.md). The 23-test suite passes, including 73 arithmetic cases, 16 saved-level boundaries, table-reader rejection tests, and an independently reviewed Mandible template check. Generated reward data was also reproduced from the extracted source. No original-runtime or Windows execution checks were performed.

`data/source/v8e/progression.json` preserves the 81 literal EMA assignments at war3map.j:87215–87295 and the script hash. All entries were compared to the source literals; the four item rawcodes were cross-checked against the primary ItemData decode. EMA is a save-data lookup, while native C9D is populated at runtime; see [progression findings](progression-v8e.md). The Python `saved_level_lookup` study follows EJP/GZP and does not implement native leveling.

## Slice unit recovery added 2026-12-04

`recover_slice_units.py` verifies the target map manifest and reviewed script hash, checks each selected SLK against its manifest hash, then preserves H003/n00C rows and literal CWL/rectangle assignments. Missing cells remain absent. It does not evaluate arbitrary JASS or compute final units. Reproduce the checked-in artifact with:

```sh
python3 tools/recover_slice_units.py extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a data/source/v8e/slice_units.json
```

The 30-test suite includes seven new tests for literal-reader rejection, absent/conflicting source fields, growth boundaries, signed attribute conversion, the initial substat sequence, and Normal Spider scaling. Existing 73 arithmetic fixtures and 16 saved-level boundaries still pass. See [source findings and limits](slice-units-v8e.md). No original-runtime or Windows execution checks were performed.

## Native damage recovery added 2026-12-05

`recover_native_damage.py` verifies the manifest and reviewed script hash, selects 22 function ranges with normalized body hashes, preserves 15 numeric Misc constants, and records the reviewed functions' lexical damage hooks. It reuses the existing lexical inventory; it does not resolve full runtime order. Reproduce the artifact with:

```sh
python3 tools/recover_native_damage.py extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a data/source/v8e/native_damage.json
```

`damage_boundary.py` studies source operations at interception, deferred replay, and the absorb/integer/native-call boundary. Native life reads remain symbolic. Its `pre_native_pt` result is not actual health loss or the function's eventual reported value. See [assumptions, local hook order and required observations](native-damage-v8e.md).

The 42-test suite includes nine boundary/sequence checks and three evidence-reader/artifact checks added in this milestone; previous numerical fixtures still pass. The new artifact reproduces byte-for-byte. These checks do not validate native engine behavior or a Windows build.

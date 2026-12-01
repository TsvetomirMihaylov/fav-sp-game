# Reverse-engineering report — intake pending

## Scope and evidence available

Target: TKoK 3.5.15 English Version 8e. Inspection date: 2026-12-01.

**The target 8e archive is not present.** A later download of the official site's older release 8 was opened with StormLib to identify its embedded version. Its JASS script was recovered but has not been analyzed for gameplay. See [source acquisition](source-acquisition.md). No gameplay mechanics have been established for the target; this remains a preliminary intake report, not a completed reconstruction.

| Observation | Evidence | What it establishes |
| --- | --- | --- |
| The project initially contained only an empty `maps/` directory | Local directory inspection | There was no source to extract |
| A matching version is listed online | [WC3Maps map 453370](https://wc3maps.com/map/453370) | External version claim only |
| Listed description requests classic graphics | Same listing | A requirement stated by the listing, not a tested compatibility result |
| Download requests returned HTTP 403 | Local HTTP requests to listing download endpoint and storage URL | No map bytes were obtained |
| Python 3 and a C compiler are available | Local executable lookup | Basic intake and native-tool preparation are possible |
| Godot and .NET were not detected; StormLib was initially absent | Local executable/library checks | No engine is selected yet; StormLib was subsequently unpacked locally and used to read the reference archive |

The date in a listing, its filename, and its displayed Warcraft version are not sufficient to establish runtime compatibility or authenticity. Fingerprint the actual file and compare embedded title/version text before accepting it as the target.

## Tool choices

1. **Python 3:** immutable-source fingerprinting, inventory manifests, evidence indexing, and later analysis/simulation scripts. The included intake tool uses only the standard library.
2. **StormLib:** preferred MPQ reader/extractor, opened read-only. Its [upstream repository](https://github.com/ladislav-zezula/StormLib) documents MPQ support and installation. Ubuntu packages `libstorm9` and `libstorm-dev` version `9.22-1build1`, plus dependencies, were unpacked under `.tools/stormlib/` without a system installation. This library successfully opened the older release 8 reference. Do not equate opening an archive with complete extraction.
3. **WC3MapTranslator:** candidate decoder for supported object, placement, region, string, and map-info files after extraction. [Upstream documentation](https://github.com/ChiefOfGxBxL/WC3MapTranslator) lists supported formats and currently requires Node 24 or newer. It is not a JASS/Lua decompiler, trigger interpreter, or MPQ extractor. Choose and lock a tested release after inspecting the map formats; report unsupported files explicitly.
4. **Script analysis:** preserve original JASS/Lua bytes and line numbers. Start with searches and manual call tracing; build parsers only if script structure warrants them. Text matches identify candidates, not verified semantics.
5. **Original game runtime:** use a compatible Warcraft III installation for engine-dependent measurements, encounter recordings, and comparison fixtures. No compatible installation or gameplay recordings have been provided.

Reference for file formats: [WC3MapSpecification](https://github.com/ChiefOfGxBxL/WC3MapSpecification). File names below are investigation targets, not claims about this map's contents.

## Extraction procedure once the file arrives

1. Record size, SHA-256, source URL or user provenance, and tool versions. Preserve the original unchanged. If multiple maps are present, explicitly select the intended archive.
2. Open with StormLib read-only. Inventory accessible entries, sizes, extraction outcomes, and hashes. Use its listfile where available; also probe standard names. A missing listfile or stripped name is an extraction limitation, not evidence that a system does not exist.
3. Prioritize `war3map.j`, `Scripts/war3map.j`, `war3map.lua`, `war3map.w3i`, `war3map.wts`, `war3map.w3u`, `war3map.w3t`, `war3map.w3a`, `war3map.w3h`, `war3map.w3q`, `war3mapUnits.doo`, `war3map.w3r`, `war3mapMisc.txt`, and imported configuration files. Inspect `war3map.wtg`/`.wct` if accessible; do not assume editor triggers survive map optimization.
4. Keep raw extraction under `extracted/<map-sha256>/raw/` and decoded data under a separate directory. Reject absolute paths, traversal, and symlink escapes during extraction. Record every unreadable/unsupported entry rather than silently skipping it.
5. Resolve object rawcodes, base-object inheritance, string references, difficulty branches, ability levels, and script-generated values. Object modifications alone may not include inherited Warcraft defaults; retrieve the matching base data before assigning final stats.
6. Trace initialization, damage handling, timers, leveling, inventory/equipment effects, loot generation, aggro, and encounter state changes. Follow callers and mutations; preserve evaluation order, rounding, event order, and random draws.
7. Build class, ability, item, enemy, and encounter catalogs only from recovered records. Link each value to the map hash plus file/line or object/field/level. Separate UI tooltips from actual behavior.
8. Identify native engine calls and assumptions requiring runtime tests. Check patch-specific behavior, collision/pathing, attack timing, armor/resistance, damage events, status interactions, aggro, and random-number behavior without assuming Warcraft defaults apply unchanged.
9. Produce the completed mechanical specification and a small set of golden comparison fixtures before implementing combat.

## Exact reproduction versus approximation

At present **all gameplay systems are unknown**. Readable, fully resolved script arithmetic and tables may become exactly reproducible, subject to numeric and event-order semantics. Native behavior may require matched base data and runtime experiments. Protection, obfuscation, missing files, or unresolved native behavior must remain documented gaps.

Solo encounter changes and companion decision logic are intentional adaptations unless the source contains those behaviors. They must never be reported as recovered original mechanics. No armor formula, class roster, drop rate, boss phase, or leveling curve is assumed in this report.

## Current blockers

- Target 8e map bytes are missing. The older release 8 reference must not be used to claim 8e fidelity. Exact-version acquisition is still required.

## Repository destination

Initial automatic repository creation returned `403: Resource not accessible by personal access token`. The user subsequently supplied [TsvetomirMihaylov/fav-sp-game](https://github.com/TsvetomirMihaylov/fav-sp-game); authenticated inspection found no existing refs. This is the destination for the local project, so repository creation is no longer needed.

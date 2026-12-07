# TKoK standalone RPG

Reconstruct **TKoK — Eastern Kingdom 3.5.15, English Version 8e** as a standalone single-player RPG. Meaningful RPG mechanics, difficulty, and build depth take priority over graphics. Warcraft lobby limitations, native damage plumbing and save codes are replaced with standalone systems; see the [approved adaptation direction](docs/standalone-decisions.md).

**Delivery target:** an installable desktop game for another Windows computer. Default target is Windows 10/11 x64. Release the game as a Windows installer with the executable and all required runtime/data files included; players must not need Godot, Python, Node, or this repository. Development tools and the raw map are not installation prerequisites.

One shared engine is intended to support:

- **Pure solo:** one hero; explicit encounter adaptations preserve positioning, timing, cooldown decisions, and class differences.
- **Companion party:** one controlled hero plus tank, healer, DPS, and support AI as required by the source encounters.

## Current state

The [Godot combat prototype](game/README.md) now supports a Warrior-versus-Spider practice fight: targeting, basic attacks, Shield Slam, attack telegraphs, retreat, defeat/retry, camp rest, pause and local saves. Starting stats rebuild from recovered inputs with [explicit standalone rules](docs/combat-prototype.md). Normal, Legendary, Heartcore and Nightmare are selectable, with persistent difficulty and schema3 migration for old saves. An in-game guide and [source catalog](docs/difficulties.md) retain the full challenge-mode scope.

A separate [Normal Broodmother practice encounter](docs/broodmother-prototype.md) now adds the35/35/5 phase loop, eight eggs, add waves, hatching, telegraphed attacks and per-attempt VX qualification. Acid now follows its target and poisons over time; web uses a visible frontal cone, homing missiles and a five-second root. It uses a temporary training Warrior; campaign rewards and full Nightmare/UVX combat are still unfinished.

A [repeatable Windows x64 build](docs/windows-build.md) produces an installer and portable ZIP in `build/`. The Windows executable, gameplay and installer lifecycle have been exercised through Wine on Linux; clean Windows10/11 validation remains outstanding. The campaign, boss objectives (VX/UVX), Champion and other advanced modes, loot, progression and companions remain unfinished. Source research supports feature development rather than blocking on Warcraft-specific behavior.

The user supplied the target map, and its embedded metadata confirms **English Version 8e — 2026/09/01**. All 1,610 enumerated archive entries were extracted and their hashes rechecked. The analysis pipeline decodes legacy objects and SLK/text tables and indexes the 191,441-line JASS script.

The [first mechanical findings](docs/mechanics-v8e.md) cover difficulty scaling, damage processing, Shield Slam, progression discrepancies, and Broodmother's phase schedule. These are source findings, not original-runtime validation. The first gameplay slice remains Warrior plus Broodmother; the current area is a placeholder practice encounter.

Further analysis resolves [Warrior talents, attack power, block, and buff scheduling](docs/warrior-v8e.md), inventories [320 damage callback registration sites](docs/damage-hooks-v8e.md), and adds 73 source-calculated arithmetic fixtures. The [reward study](docs/rewards-v8e.md) now includes four extracted named items and their drop conditions. The [progression study](docs/progression-v8e.md) traces XP, saved-level lookups, and hero-level refreshes. The [unit and growth study](docs/slice-units-v8e.md) recovers Warrior starting substats and growth, plus an ordinary Spider and its regional spawn/scaling path. The [native damage study](docs/native-damage-v8e.md) traces attack interception, deferred health restoration, native-call selection, and local Warrior callback registration order. Forty-two tests now pass. The numerical studies are development tools, not the Windows game.

See the [acquisition record](docs/source-acquisition.md) for the target fingerprint. The older release 8 remains in `maps/reference/` and is excluded from automatic intake discovery.

## Start the analysis

See [tooling and reproduction commands](docs/tooling.md) for extraction, decoding, independent comparison, and tests. The main Python analyzer uses only the standard library; extraction uses the local StormLib installation.

Place the `.w3x` or `.w3m` file in `maps/` (or the project root), then run:

```sh
python3 tools/map_intake.py
# Or select a specific file explicitly:
python3 tools/map_intake.py maps/TKoK_Eastern-3515-8e.w3x
```

This read-only preflight prints JSON with a SHA-256 fingerprint, basic container markers, and locally available tools. It does **not** extract the archive, confirm its version, or establish that a map is playable. Raw maps and extraction output stay local; source-derived mechanics should retain provenance in reviewed specifications.

## Project documents

- [Reverse-engineering status and procedure](docs/reverse-engineering.md)
- [Mechanical specification and evidence rules](docs/mechanical-specification.md)
- [Proposed architecture and vertical slice](docs/architecture.md)
- [Development roadmap and validation gates](docs/roadmap.md)

Keep original gameplay evidence separate from standalone adaptations and label uncertainty explicitly. Do not copy Warcraft platform workarounds simply because they appear in the source.

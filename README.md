# TKoK standalone RPG

Reconstruct **TKoK — Eastern Kingdom 3.5.15, English Version 8e** as a standalone single-player RPG. Meaningful RPG mechanics, difficulty, and build depth take priority over graphics. Warcraft lobby limitations, native damage plumbing and save codes are replaced with standalone systems; see the [approved adaptation direction](docs/standalone-decisions.md).

**Delivery target:** an installable desktop game for another Windows computer. Default target is Windows 10/11 x64. Release the game as a Windows installer with the executable and all required runtime/data files included; players must not need Godot, Python, Node, or this repository. Development tools and the raw map are not installation prerequisites.

One shared engine is intended to support:

- **Pure solo:** one hero; explicit encounter adaptations preserve positioning, timing, cooldown decisions, and class differences.
- **Companion party:** one controlled hero plus tank, healer, DPS, and support AI as required by the source encounters.

## Completion plan

Follow the [step-by-step completion plan](docs/COMPLETION_PLAN.md): Warrior pure solo through the campaign and required modes first, other classes next, companions afterward. Each boss must pass Normal → Legendary → Heartcore before the next boss. The plan defines dependencies, completion checks and targeted user QA.

## Current state

The [Godot game](game/README.md) now starts a level-one Warrior on Normal, with ordinary combat, persistent XP/gold, level growth, attribute allocation, pause and local saves. See [the campaign contract](docs/campaign.md) for what is implemented and the explicit standalone rules. Four opening quests now connect Tol'Calm, Vormur Forest and Vormur Temple, with a Gnoll Fighter, restored portal travel and a persistent journal. See [opening quest evidence and limits](docs/opening-quests-v8e.md). Medicinal Purposes and Eggtastic now add persistent collection and partial deliveries in a forest glade and cave nursery; see [collection quest evidence](docs/gathering-v8e.md). The herb glade now supports two individually selectable enemies, movement around actors and persistent partial clears. [Shared combat contracts](docs/shared-combat-contract.md) include canonical stats, effects, atomic per-enemy rewards and internal earned-character boss entry. The0.9 development build adds [Warrior talents/skills](docs/warrior-build.md), [equipment and the outfitter](docs/equipment-economy.md), and [purchased supplies](docs/supplies.md). The [earned preparation ledger](docs/preparation-ledger.md) records the current route and build tradeoffs. Preparation pacing, the full route and public campaign boss integration remain unfinished.

The user requested regular gameplay rather than separate practice modes. The public Broodmother practice entry is removed; its phases, eggs, spells and objective tracking remain internal building blocks. Development now completes **each boss on Normal, Legendary and Heartcore before moving to the next boss**, then UVX and Champion. The [full mode plan](docs/difficulties.md) retains the remaining required modes.

A [repeatable Windows x64 build](docs/windows-build.md) produces an installer and portable ZIP in `build/`. Gameplay and installer lifecycle are checked under Wine; clean Windows10/11 validation remains outstanding.

The user supplied the target map, and its embedded metadata confirms **English Version 8e — 2026/09/01**. All 1,610 enumerated archive entries were extracted and their hashes rechecked. The analysis pipeline decodes legacy objects and SLK/text tables and indexes the 191,441-line JASS script.

The [first mechanical findings](docs/mechanics-v8e.md) cover difficulty scaling, damage processing, Shield Slam, progression discrepancies, and Broodmother's phase schedule. These are source findings, not original-runtime validation. The first gameplay slice remains Warrior plus Broodmother; the route uses compact placeholder terrain.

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

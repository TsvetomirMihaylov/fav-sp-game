# Development roadmap

## Phase 1 — Reverse engineering

Current phase. Target acquisition, extraction, table decoding, and script indexing are complete. Initial damage/scaling/Shield Slam/Broodmother findings are documented. Next resolve Warrior stats and talents, damage callback order, encounter helper behavior, progression conflicts, and one reward path. Exit with a complete slice specification and comparison fixtures. Unknown systems remain explicitly unknown.

## Phase 2 — Combat prototype

Implement movement, targeting, source-derived stats/damage, attacks, selected abilities, resources, timing, and initial enemy behavior. Exit with a runnable placeholder prototype and passing numerical comparisons. This phase starts after source inspection.

## Phase 3 — Playable vertical slice

Add the chosen source area, class/build, enemies, boss, equipment/loot, XP, and progression. Compare encounter behavior and gameplay feel with the original. Maintain a runnable build and document incomplete fidelity rather than filling gaps with invented systems.

## Phase 4 — Two game modes

Add explicit solo encounter adaptations and companion AI with the verified roles. Expose a mode selector over the shared engine. Validate solo feasibility, meaningful difficulty, commands, and party encounter fidelity separately; keep mode balance records distinct.

## Phase 5 — Expansion

Expand verified classes, skills/talents, areas, bosses, items, farming, and endgame content in small slices. Each addition requires provenance and relevant regression coverage. Crafting or upgrades are included only if recovered from the source.

## Standing priorities

Mechanical fidelity over visuals; difficulty and strategic depth; source reconstruction before redesign; shared mode systems; modular configurable data; no unnecessary systems; no full-game implementation before source inspection. Placeholder graphics remain acceptable throughout.

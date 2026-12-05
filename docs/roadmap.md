# Development roadmap

## Phase 1 — Reverse engineering

Current phase. Target acquisition, extraction, table decoding, and script indexing are complete. Initial damage/scaling/Shield Slam/Broodmother findings are documented. Warrior talent gates, AP contribution paths, block/stance arithmetic, and default buff scheduling are traced; 320 callback registration sites are indexed and 73 arithmetic examples have executable checks. FOD stat effects/replacement, per-callback damage resets, and the four named Broodmother epic templates and conditional rolls are traced. XP award paths, the separate save/native tables, and registered level-up refreshes are documented; native XP values remain unmeasured. Warrior CWL defaults, substat effects and fractional attributes are recovered, along with an ordinary Spider, region 2 spawn geometry and Normal scaling inputs. Native attack interception/deferred replay, native damage-call selection, and local Warrior hook registration order are source-traced; 42 tests pass. Next close native armor/event behavior through runtime observations, remaining hero load paths, encounter helpers, progression conflicts, and ordinary generated-item drops. Exit with a complete slice specification and comparison fixtures. Unknown systems remain explicitly unknown.

## Phase 2 — Combat prototype

Implement movement, targeting, source-derived stats/damage, attacks, selected abilities, resources, timing, and initial enemy behavior. Establish repeatable Windows x64 export. Exit with a runnable placeholder Windows prototype and passing numerical comparisons. This phase starts after the slice specification gate.

## Phase 3 — Playable vertical slice

Add the chosen source area, class/build, enemies, boss, equipment/loot, XP, and progression. Compare encounter behavior and gameplay feel with the original. Package a Windows installer and validate it on a separate clean Windows machine/VM without development tools. Maintain a runnable build and document incomplete fidelity rather than filling gaps with invented systems.

## Phase 4 — Two game modes

Add explicit solo encounter adaptations and companion AI with the verified roles. Expose a mode selector over the shared engine. Validate solo feasibility, meaningful difficulty, commands, and party encounter fidelity separately; keep mode balance records distinct.

## Phase 5 — Expansion

Expand verified classes, skills/talents, areas, bosses, items, farming, and endgame content in small slices. Each addition requires provenance and relevant regression coverage. Crafting or upgrades are included only if recovered from the source.

## Standing priorities

Mechanical fidelity over visuals; difficulty and strategic depth; source reconstruction before redesign; shared mode systems; modular configurable data; no unnecessary systems; no full-game implementation before source inspection. Placeholder graphics remain acceptable throughout.

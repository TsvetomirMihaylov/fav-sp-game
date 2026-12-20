# Development roadmap

**Current execution authority:** [Completion plan](COMPLETION_PLAN.md), agreed scope2026-12-17. Warrior first, pure solo first, then other classes and companions. The sections below retain historical milestones; use the completion plan task register for current work.

Updated direction, 2026-12-05: [standalone adaptations](standalone-decisions.md) are authorized. Build the offline prototype while resolving gameplay dependencies. Warcraft save codes, lobby behavior and native damage-event quirks are reference material, not implementation gates.

## Current priority — regular campaign

User decision, 2026-12-07: **complete each boss on Normal, then Legendary, then Heartcore before moving to the next boss**. Start with Broodmother and its real opening quests, character growth, gear and travel. UVX and Champion come after this boss-by-boss campaign work. A separate player-facing practice mode is not wanted; encounter test fixtures are development tools only.

Version0.9.0 adds early Warrior talents/skills, owned equipment, the outfitter and persistent purchased supplies. Its [earned preparation audit](preparation-ledger.md) exposes the remaining pacing work; the user target is roughly60 minutes to the first Broodmother attempt. Version0.8.0 establishes shared combat/encounter contracts, a two-Gnoll glade, per-actor saved rewards and internal earned-character boss entry. Version0.7.0 adds collection quests and saved partial deliveries; 0.6.0 added the four opening quests and travel. Version0.5.0 removes the separate practice entry and begins persistent Normal character progression: ordinary kills grant XP/gold, levels grant attribute points, and growth is saved with the encounter. Preparation pacing, the full route, remaining quests and campaign Broodmother integration are unfinished. See [the campaign contract and next actions](campaign.md) and [the user-supplied community references](community-references.md). Do not prioritize more isolated arena features ahead of those dependencies.

## Phase 1 — Reverse engineering

Source foundation established; targeted research continues alongside Phase 2. Target acquisition, extraction, table decoding, and script indexing are complete. Initial damage/scaling/Shield Slam/Broodmother findings are documented. Warrior talent gates, AP contribution paths, block/stance arithmetic, and default buff scheduling are traced; 320 callback registration sites are indexed and 73 arithmetic examples have executable checks. FOD stat effects/replacement, per-callback damage resets, and the four named Broodmother epic templates and conditional rolls are traced. XP award paths, the separate save/native tables, and registered level-up refreshes are documented; native XP values remain unmeasured. Warrior CWL defaults, substat effects and fractional attributes are recovered, along with an ordinary Spider, region 2 spawn geometry and Normal scaling inputs. Native attack interception/deferred replay, native damage-call selection, and local Warrior hook registration order are source-traced; 42 tests pass. Prioritize gameplay-relevant encounter helpers, progression decisions and ordinary loot as their features enter the prototype. Native event timing and original hero save-code loaders are no longer blockers. Unknown gameplay remains explicit; preserve comparison fixtures and record adaptation choices.

## Phase 2 — Combat prototype

Active alongside focused source work. The Godot4.5.1 prototype implements offline Warrior creation, bounded movement, direct combat, targeting/auto-attack, Shield Slam, a telegraphed Spider fight, retreat/reset, defeat/retry, rest, pause and schema3 local saves with version1/2 migration and persistent base difficulty. Normal, Legendary, Heartcore and Nightmare are playable in the practice encounter; the full mode catalog is in [difficulties](difficulties.md). Linux combat/save/scene checks pass. Windows x64 installer/ZIP packaging is reproducible. Windows gameplay and installer lifecycle pass under Wine; clean Windows validation is pending.

Starting stats and explicit standalone combat rules are documented in [the prototype contract](combat-prototype.md). Next add build choices, collision/navigation and campaign encounter/progression content, while completing Broodmother and its supporting gameplay on Normal, Legendary and Heartcore in that order. Validate the installed build on clean Windows. Exit with a runnable placeholder Windows combat prototype and passing source/adaptation comparisons. Full source closure is not a prerequisite for each independent feature.

The internal Broodmother encounter fixture implements timed phases, eggs/adds, hatching and practice VX qualification with a temporary training loadout. Version0.4.1 adds source-informed following acid/web missiles, periodic poison, five-second web roots and a visible cone windup for solo counterplay. See [its contract and remaining work](broodmother-prototype.md). This does not close the campaign, complete boss mechanics, loot or mode gates.

## Phase 3 — Playable vertical slice

Add the chosen source area, class/build, enemies, boss, equipment/loot, XP, and progression. Compare encounter behavior and gameplay feel with the original. Package a Windows installer and validate it on a separate clean Windows machine/VM without development tools. Maintain a runnable build and document incomplete fidelity rather than filling gaps with invented systems.

**Required future modes, confirmed by the user2026-12-06:** VX, UVX, Champion and Empowered Heartcore already exist in TKoK and must be implemented in the standalone game. Their implementation may wait for encounter/build/progression dependencies; it is not optional. Also retain Task VX, Pioneer, Empowered Tower, Victorious General and Hero Test. Public Practice was removed from scope on2026-12-07; internal fixtures remain. The [mode implementation checklist](difficulties.md#required-implementation-plan) defines the work and completion checks. Follow the per-boss Normal → Legendary → Heartcore order first, then UVX and Champion. Empowered Heartcore and other requested modes remain later required work. A guide entry or selector does not satisfy this milestone.

## Phase 4 — Two game modes

Add explicit solo encounter adaptations and companion AI with the verified roles. Expose a mode selector over the shared engine. Validate solo feasibility, meaningful difficulty, commands, and party encounter fidelity separately; keep mode balance records distinct.

## Phase 5 — Expansion

Expand verified classes, skills/talents, areas, bosses, items, farming, and endgame content in small slices. Each addition requires provenance and relevant regression coverage. Crafting or upgrades are included only if recovered from the source.

## Standing priorities

Gameplay fidelity over visuals; difficulty and strategic depth; source-informed design; explicit standalone adaptations; shared mode systems; modular configurable data; no unnecessary systems. Source inspection is established and now supports incremental implementation. Placeholder graphics remain acceptable throughout.

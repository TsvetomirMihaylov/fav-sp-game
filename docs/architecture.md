# Provisional architecture and representative slice

## Required Windows deliverable

The user clarified on 2026-12-03 that the game must install on another Windows computer. Default target: Windows 10/11 x64. The final deliverable is a downloadable/copyable Windows installer containing the executable and all necessary game data/runtime components, with a shortcut and uninstaller. No editor, development environment, source checkout, Python/Node tooling, or source Warcraft map should be needed to install and launch it.

Store player saves separately from installed binaries so ordinary updates and reinstalls can preserve progress. The two game modes remain modes of the same installed game. The core single-player campaign should launch offline; any source dependence on platform/server APIs needs an explicit offline replacement or a documented unresolved requirement.

Once the combat prototype exists, establish repeatable Windows export and packaging alongside it. Validate the package on a clean Windows machine or VM: install, launch, play, save/load, update, and uninstall. A Linux-only run or successful export alone does not satisfy this release gate. Signing, installer tooling, engine version, and native-runtime dependencies will be selected and documented when the engine/export pipeline is established; none is configured yet.

## Technology recommendation

Start with **Godot 4 and GDScript**, provisionally, for a desktop 2D top-down game with placeholder visuals. This is a project design proposal, not a source-derived conclusion. Finalize the language and pin an engine release after examining script size, numeric requirements, and simulation throughput. Consider C# if the recovered systems make typed tooling or simulation performance materially valuable; do not adopt both languages preemptively.

There is no engine project yet. The initial source inspection is complete; combat implementation remains gated on a resolved slice specification and comparison fixtures. Once a prototype exists, keep a runnable build at every milestone.

## Small shared engine

- **Source data and evidence:** reviewed catalogs retain source IDs, units, provenance, uncertainty, and adaptation links. Convert only recovered data needed by the first slice.
- **Combat simulation:** one authoritative simulation owns stats, resources, damage, buffs, abilities, aggro, loot, and progression. Preserve recovered timing/order; choose a deterministic scheduling strategy after measuring source timers. Route random draws through an explicit seeded service; identical distribution is not a claim of identical Warcraft RNG sequences.
- **Controllers:** the player, enemies, and companions issue the same move/target/ability commands. Start with the one player controller and the enemy logic needed for the slice.
- **Encounters:** small explicit state machines or scripts describe phases and triggers. Use data for numeric values and tables; do not build a generic encounter scripting language before understanding the bosses.
- **Mode rules:** explicit solo/party overlays reference the original encounter. Avoid duplicated combat implementations. Party size, difficulty, and mode are distinct inputs; never inherit scaling accidentally from companion count.
- **Presentation:** top-down placeholder actors, movement/target selection, readable telegraphs, health/mana, skills/cooldowns, inventory, and combat feedback observe the simulation. UI does not calculate damage.
- **Persistence:** add versioned saves for the standalone slice when progression exists. Original save-code compatibility is not assumed or required by the current brief.

Do not create a large ECS, custom editor, generalized behavior framework, or elaborate asset pipeline before the source warrants it.

## Representative vertical slice

**Candidate after extraction: Warrior (`H003`) with Shield Slam (`A01M`), a short route into Broodmother's arena, then Broodmother (boss ID 0).** This is a proposed slice, not yet implementation-ready. The source provides attack-power scaling, a melee ability, and a timed multi-phase encounter with eggs/adds and spatial hazards. Broodmother's Mandible is the candidate equipment reward from the recovered four-item epic pool; preserve its original roll and eligibility rather than guaranteeing a drop. Exact route enemies and ordinary generated-item drops remain to resolve. See [mechanical findings](mechanics-v8e.md) for evidence and blockers.

The selected slice must contain:

1. One class with a basic attack and a small set of verified abilities exercising resource cost, cooldown, mitigation, and at least one meaningful build choice.
2. One bounded area with a short repeatable combat route and several enemy behaviors.
3. One boss with a complete recovered state machine and positioning/timing counterplay. Prefer a boss that also exposes a genuine party coordination constraint for later mode work.
4. A source-defined equipment reward, at least one verified loot roll, and a measurable progression step.

Score candidate segments by evidence completeness, dependency count, reproducibility in Warcraft, and coverage of important systems. Do not choose a named boss from a community guide and assume its mechanics match 8e.

First implement the original rules and validate combat arithmetic and encounter traces. Then introduce a separately specified solo adaptation. Do not label the full original encounter solo-completable until each mandatory action is reachable by the chosen hero. Add companions only when the encounter and role requirements are known.

## Mode-specific design constraints

Pure solo must preserve execution pressure and class distinctions. For every multi-actor mechanic, document its original purpose, solo interaction, timing budget, cooldown/resource feasibility, and failure condition. Solutions are encounter-specific; no generic redesign is approved yet.

Party mode should preserve original role demands. Companion AI will need role-aware targeting, healing decisions, threat handling, hazard avoidance, and encounter coordination where verified. Proposed player commands are move/rally, hold/follow, focus target, and ability/role priority. These commands are new interface design, not claims about source behavior.

## Validation strategy

- Golden damage/resource fixtures cover order, rounding, critical hits, mitigation boundaries, and effect stacking using original-source or runtime expectations.
- Deterministic encounter traces check phases, ability timing, targeting, resets, deaths, and victory conditions.
- Build simulations compare DPS and resource sustainability over representative source-defined windows.
- Loot checks validate table structure and probability totals as appropriate to the recovered roll algorithm; seeded sampling uses stated statistical tolerances, not exact random frequencies.
- Progression checks cover level thresholds and boundary awards; equipment checks cover scaling and equip/unequip reversibility.
- Boss tests compare survivability and time-to-kill across documented builds. Solo feasibility tests cover required mechanic schedules, not only average DPS.
- Companion tests measure survival, healing waste, threat, required mechanic completion, and commanded behavior under reproducible encounters.

Automate only against established expectations. Manual comparisons against the original remain necessary for movement, responsiveness, pacing, and challenge.

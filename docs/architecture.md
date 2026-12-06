# Provisional architecture and representative slice

## Required Windows deliverable

The user clarified on 2026-12-03 that the game must install on another Windows computer. Default target: Windows 10/11 x64. The final deliverable is a downloadable/copyable Windows installer containing the executable and all necessary game data/runtime components, with a shortcut and uninstaller. No editor, development environment, source checkout, Python/Node tooling, or source Warcraft map should be needed to install and launch it.

Store player saves separately from installed binaries so ordinary updates and reinstalls can preserve progress. The two game modes remain modes of the same installed game. The core single-player campaign should launch offline; any source dependence on platform/server APIs needs an explicit offline replacement or a documented unresolved requirement.

The initial combat prototype now has repeatable Windows x64 export and portable ZIP packaging; see [Windows builds](windows-build.md). A per-user NSIS installer now includes shortcuts/uninstall and preserves separate user saves. Validate the package on a clean Windows machine or VM: install, launch, play, save/load, update, and uninstall. A Linux-only run or successful export alone does not satisfy this release gate. Godot is pinned below. NSIS packaging and Wine runtime/lifecycle checks are established; signing and clean Windows validation remain pending.

## Standalone scope

The [standalone decisions](standalone-decisions.md) record the user's 2026-12-05 direction: preserve meaningful RPG mechanics while removing Warcraft-specific damage plumbing, save codes, lobby/network dependencies and engine workarounds. Earlier native-emulation and full-source-completion gates are superseded for prototype work. Both intended modes are offline single-player.

## Technology

Use **Godot 4.5.1 standard and GDScript**, pinned for the initial desktop 2D shell. Placeholder visuals and the compatibility renderer keep the first build small. This is a standalone implementation choice, not a source-derived mechanic. Do not adopt a second language without a demonstrated need.

The engine project lives in `game/`. It now contains offline movement, pause, local persistence and the first direct Warrior-versus-Spider combat loop with documented adaptations. Keep the project runnable at each milestone. Windows export, installation and clean-machine validation remain separate delivery gates.

## Small shared engine

- **Source data and evidence:** reviewed catalogs retain source IDs, units, provenance, uncertainty, and adaptation links. Convert only recovered data needed by the first slice.
- **Combat simulation:** one authoritative simulation owns stats, resources, damage, buffs, abilities, aggro, loot, and progression. Use explicit event-local state and scheduling; preserve gameplay timing without emulating native damage callbacks or shared-global accidents. Route random draws through an explicit seeded service; identical distribution is not a claim of identical Warcraft RNG sequences.
- **Controllers:** the player, enemies, and companions issue the same move/target/ability commands. Start with the one player controller and the enemy logic needed for the slice.
- **Encounters:** small explicit state machines or scripts describe phases and triggers. Use data for numeric values and tables; do not build a generic encounter scripting language before understanding the bosses.
- **Mode rules:** explicit solo/party overlays reference the original encounter. Avoid duplicated combat implementations. Party size, difficulty, and mode are distinct inputs; never inherit scaling accidentally from companion count.
- **Presentation:** top-down placeholder actors, movement/target selection, readable telegraphs, health/mana, skills/cooldowns, inventory, and combat feedback observe the simulation. UI does not calculate damage.
- **Persistence:** local versioned saves store canonical character/world state outside the installation. Derived stats are rebuilt once. No original save-code compatibility, account binding or server dependencies. Add progression fields as gameplay is implemented.

Do not create a large ECS, custom editor, generalized behavior framework, or elaborate asset pipeline before the source warrants it.

## Representative vertical slice

**Candidate after extraction: Warrior (`H003`) with Shield Slam (`A01M`), a short route into Broodmother's arena, then Broodmother (boss ID 0).** This is the gameplay target; its complete encounter is not implemented yet. The source provides attack-power scaling, a melee ability, and a timed multi-phase encounter with eggs/adds and spatial hazards. Broodmother's Mandible is the candidate equipment reward from the recovered four-item epic pool; preserve its original roll and eligibility rather than guaranteeing a drop. Exact route enemies and ordinary generated-item drops remain to resolve. See [mechanical findings](mechanics-v8e.md) for evidence and blockers.

The selected slice must contain:

1. One class with a basic attack and a small set of verified abilities exercising resource cost, cooldown, mitigation, and at least one meaningful build choice.
2. One bounded area with a short repeatable combat route and several enemy behaviors.
3. One boss with a complete recovered state machine and positioning/timing counterplay. Prefer a boss that also exposes a genuine party coordination constraint for later mode work.
4. A source-defined equipment reward, at least one verified loot roll, and a measurable progression step.

Score candidate segments by evidence completeness, dependency count, reproducibility in Warcraft, and coverage of important systems. Do not choose a named boss from a community guide and assume its mechanics match 8e.

Implement recovered gameplay rules with the approved standalone replacements from the start. Validate combat arithmetic and encounter traces against their stated source or adaptation expectations. Do not label the full encounter solo-completable until each mandatory action is reachable by the chosen hero. Add companions only when the encounter and role requirements are known.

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

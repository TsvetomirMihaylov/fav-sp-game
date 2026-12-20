# TKoK standalone — completion and execution plan

Created 2026-12-17; execution started2026-12-18 after the user requested a full plan before further implementation. This is the current implementation plan; historical source reports remain evidence, not competing priorities. Progress and the next task are recorded here and in `CONTEXT_HANDOFF.md`.

## 1. Decisions and completion target

Confirmed user decisions:

1. Finish **Warrior through the full campaign/endgame first**, then implement the other original playable classes.
2. Finish **pure solo first**, then add AI companions. Both are offline single-player modes.
3. Complete **each boss on Normal → Legendary → Heartcore before advancing to the next boss**. Broodmother is first. This is a development order, not an invented requirement for players to beat three difficulties before traveling.
4. After the ordinary campaign sequence, implement UVX, then Champion. Nightmare and advanced progression prerequisites must exist when those features require them. All previously requested advanced modes remain required.
5. Gameplay, builds and challenge take priority over elaborate graphics. Remove Warcraft lobby, networking, accounts and loading-code requirements; preserve meaningful mechanics and document deliberate solo adaptations.
6. Deliver an installable offline Windows10/11 x64 game, with everything required included. The player needs no Warcraft, Godot, Python, Node or repository.
7. Pure solo has no threat scores, threat modifiers or taunts. Replace threat-only mechanics with explicit useful solo damage, defense or control effects. Detection, pursuit, target choice and retreat remain enemy behavior. Companion threat/roles are considered only in P12. Confirmed2026-12-20.
8. Target roughly60 minutes from a fresh Warrior to the first serious Broodmother attempt, including quests, exploration and gearing (confirmed2026-12-20). This is a playtesting target, not a mandatory timer or an excuse for repetitive farming.
9. The user can provide original-game recollections, possibly saves, and QA of our builds. Exact original-runtime recording capability is not established. Do not treat memory as measured evidence or demand that the user reverse-engineer the map.

**Latest clarification,2026-12-18:** this is a source-informed recreation, **not a1:1 reconstruction**. Preserve the general atmosphere, leveling/item progression and challenging boss fights. The user recommends using boss-item required levels as approximate encounter-level anchors, Legendary about+1 and Heartcore a further+1; inspect map unit levels/XP rewards and talent trees to derive suitable builds. These are preparation/balance heuristics, not mandatory player level gates. Infer legal builds from available rarity/stats and validate them through play. Do not demand original-runtime traces or resolve obscure engine quirks when an explicit, reasonable standalone design achieves the intended experience.

This changes the fidelity gate throughout the plan: recover gameplay-relevant constraints and progression relationships, then make deliberate design choices and test them. Exact generated-loot indexing, every internal callback and native timing are **not blockers**. Quest layouts/dialogue, encounter geometry, numerical tuning and implementation details may be adapted coherently. Preserve required classes/mode scope and the user's per-boss development order. Ask about major player-facing tradeoffs, not every deviation from Warcraft.

**Final completion means:** the intended campaign and endgame progression is complete, with original content accounted for as implemented, coherently adapted or deliberately consolidated in the coverage ledger; all intended classes are playable; required difficulties/challenges work with appropriate eligibility, mechanics, consequences, rewards and persistence; pure solo and companion modes are complete; the game can be installed, completed, updated and resumed reliably on real Windows. Adaptations are documented; ask the user about exclusions that materially change agreed gameplay scope. A menu entry, isolated fixture, extracted table or passing formula test is not a completed feature.

Excluded unless the user changes scope: multiplayer/netcode; Warcraft save-code import as a player feature; original account/server services; a public practice mode; reproducing engine defects or lobby restrictions. Original saves may be analyzed as evidence without becoming an import feature. Hero Test remains a later sandbox requirement, separate from campaign progression.

Interpretation of the new ordering: Warrior solo campaign and required modes → remaining classes in pure solo → companions → final whole-game release validation. Shared data and controller interfaces will accommodate later classes/companions, without implementing their full gameplay early.

## 2. Honest baseline and diagnosis

The table and diagnosis below record the pre-P02 baseline. Current implementation and acceptance evidence are in the P02 checklist and task register.

Baseline checkpoint:0.7.0 is committed/pushed in `55f8be4`, with the first P01 catalog in `fe2b43b`. No preexisting user edits were present. The0.7 Windows build and all eight installed suites/lifecycle checks passed under Wine; real Windows QA remains pending. Preserve this work; do not restart it.

| Area | Working now | Missing before a complete RPG |
|---|---|---|
| Source | Exact8e map extracted; script/object analysis; targeted source records | Whole-game content/quest/loot dependency inventory; many behavior paths |
| Character | Warrior, level1–8, nine allocated substats, one combat ability | Earned talent/skill progression, remaining abilities, equipment, consumables, complete levels/caps |
| Ordinary combat | One enemy at a time; basic attack, Slam, simple defense/aggro/leash | Common multi-actor combat, attack-speed rules, regeneration, full defenses/statuses, collision/navigation, varied AI |
| World | Compact connected screens, NPC interactions, four opening quests | Authentic progression topology, complete quest/enemy population, meaningful travel/terrain |
| Collection0.7 | Herbs/eggs, partial deliveries, cave access prerequisite, persistent pickups | Other cave quests and a balanced earned route to boss readiness |
| Boss | Internal Broodmother phases/spells/eggs/objective fixtures | Earned campaign character, remaining mechanics, rewards, records, N/L/HC completion |
| Economy | Saved gold and ordinary kill rewards | Inventory/equipment, vendors, prices, drops, source-supported upgrades/crafting, repeatable farming |
| Saving | Versioned local saves, validation, backup, transactional quest actions | Multiple characters/run identities, complete world/loot/attempt state, difficulty/death policies |
| Modes | Normal campaign; higher difficulty scaling fixtures | Complete Legendary/Heartcore/Nightmare, VX/UVX, Champion and advanced modes |
| Delivery | Reproducible installer/ZIP; Wine verification | Real Windows QA, final controls/accessibility/art/audio, release readiness |

Critical findings:

- Ordinary and boss sessions are separate; the boss uses a fixed2600HP/180AP training character. Connecting a button to that fixture would falsely claim campaign completion.
- EMA save-level lookup values are being used as an explicit early standalone XP curve; native XP is not established. Repeated single-enemy rest farming is not proof of good campaign pacing.
- Equipment/talents, complete mitigation/timing and real quest dependencies are the critical path. More isolated quest screens alone will not make Broodmother viable.
- Source object names and boss IDs do not establish selectable classes or campaign order. The existing report catalogs20 candidate class names and20 named boss IDs; these are not an exhaustive coverage promise yet.
- Current graphics lack world collision and route identity. Preserve readable placeholders while adding meaningful topology; final visuals must communicate hazards and actions.
- Current eight game suites plus42 Python tests demonstrate specific contracts. They do not prove full fidelity, campaign balance or real Windows behavior.
- Audit found the action bar can extend beyond the right edge when Shield Slam displays its longer ready label. Fix and verify this in baseline stabilization.

## 3. Execution rules

Before each work session: read this plan's active task, then `CONTEXT_HANDOFF.md`, reconcile with git/status/files and latest user decisions. Select the earliest unblocked task in the dependency chain. Do not begin the next boss before the current boss's N/L/HC gates pass.

Each task ends with: implemented behavior; linked source/adaptation evidence; relevant automated checks; a playable/manual check when applicable; documentation/status updated; commit. Package Windows at playable milestone gates, rather than rebuilding an installer for every research note. Push completed work under the standing authorization. Never commit secrets, raw maps, extracted proprietary assets or build binaries.

Task statuses: `not started`, `active`, `blocked (reason)`, `implemented — verification pending`, `complete`. A blocker names the missing fact/action, what can continue independently, and when it must be resolved. Do not hide an unknown behind a guessed constant or mark a task complete because tests only cover its easy branch.

Every research task must name the implementation that consumes its result and its stopping criterion. Recover enough for that dependency, choose and document reasonable standalone behavior for unresolved details, then implement. Do not wait for perfect reverse engineering of unrelated systems. Conversely, do not implement gameplay whose necessary rules are still unknown without documenting a deliberate adaptation.

Use small vertical changes over a whole-engine rewrite. Keep the existing game runnable. Migrate one ordinary encounter and the boss onto shared interfaces with their regressions intact. Keep development fixtures isolated from campaign saves and rewards. Do not introduce ECS/custom scripting/editor frameworks without a demonstrated requirement.

User approval is not needed for routine implementation, source inspection, reversible fixes or already authorized packaging/pushes. Ask when a choice materially changes requested gameplay, rules/penalties, scope or an unresolved fidelity tradeoff. Present concrete alternatives and consequences. Continue independent work while awaiting an answer. Silence never approves a required decision.

## 4. Dependency-driven task sequence

### P00 — Stabilize and preserve the current baseline

Status: complete2026-12-18. Plan read back;0.7 stabilized, HUD corrected, all eight installed suites/lifecycle checks and artifact checks pass. Real Windows QA remains explicitly pending in `qa-0.7.md`.

- Finish documenting0.7, verify artifact hashes/payload and preserve the current successful checks.
- Fix action-bar overflow; exercise ready/cooldown text, supported window scaling and journal scrolling.
- Separate current implementation status from historical source notes; link this plan from README/roadmap/handoff. Remove contradictory instructions claiming public practice is still required.
- Commit/push the baseline and provide the installer with a short smoke-test checklist.

Exit: clean repository, reproducible0.7 package, complete save migration and regression checks, explicit real-Windows QA status. Existing progress survives. No false claim that the campaign or Broodmother is complete.

### P01 — Recover the campaign dependency graph and completion inventory

Status: complete at planning/inventory depth2026-12-18; see the acceptance boundary in [content-coverage.md](content-coverage.md). Depends on: P00. This precedes further content expansion.

Produce reviewed machine-readable catalogs (stable IDs and provenance) for: selectable classes/forms; story/optional bosses and named quest enemies; regions/exits; quests/prerequisites/rewards; level and equipment unlocks; source-supported endgame systems/modes. Start with a detailed level-one-to-Broodmother graph; extend the high-level inventory across the map so nothing silently disappears from final scope.

Trace source quest activation, completion/reward callbacks, travel/key gates, story progress counters and boss-death dispatch. Cross-check community references and user recollection; do not use Pioneer level caps as ordinary recommended levels or boss ID order as travel order.

The reviewed inventory and graph are in [content-coverage.md](content-coverage.md); legal first-boss inputs and deliberate acquisition choices are in [first-boss-preparation.md](first-boss-preparation.md). The P01 checklist is complete at this stated depth. Later local key/skill/loot details are recovered at the implementation gate that consumes them. Create/extend the ledger plus appropriate `data/source/v8e` catalogs. Each row has classification, dependencies, N/L/HC applicability, solo adaptation needs, evidence state, implementation/test status and task owner (Codex/user QA). Identify content absent from GetBossName, including towers, side encounters and post-story activities.

Exit: first-boss progression prerequisites and legal pre-boss gear/skills are known or explicitly adapted; later route order is source-backed; all discovered content is tracked. If a necessary early named encounter conflicts with the user's Broodmother-first instruction, show that dependency and resolve its treatment with the user rather than quietly changing the order.

### P02 — Establish canonical character, combat and encounter interfaces

Status: complete2026-12-20. Depends on: P01's reviewed first-boss dependency list. Scope only systems needed by the first complete loop.

Implemented checklist:

1. Shared physical and fractional spell-damage arithmetic, preserving ordinary/legacy fixture results.
2. Canonical progression-to-stats rebuild across entry, leveling, allocation, validation and earned boss entry. Talents/equipment extend it in P03.
3. Stable actors/targets, independent timers, routed movement/collision and generic group UI; the herb glade now contains two Gnolls.
4. Actor-local effect snapshots/refresh/expiry and cleanup. Persistent consumable serialization remains P03.
5. Schema7 area/cycle/actor reward receipts, schema1–6 migration, partial clears, atomic rest/recovery, separate reward/combat/scheduling RNG, and internal earned-character boss lifecycle without training resources.
6. All12 Godot suites pass on Linux and the installed Windows build under Wine;48 Python tests pass. Rendered group view inspected; installer/reinstall/downgrade/save-preserving uninstall and artifact checks pass. Real Windows QA remains pending. See [shared contracts](shared-combat-contract.md) and [0.8 QA](qa-0.8.md).

Do not mark P02 complete after step1: shared arithmetic alone does not provide actors, canonical builds, movement or earned-character boss integration.

- Separate definitions, canonical character/world/run state, simulation and presentation. Replace enemy-specific field assumptions gradually with stable actor/target IDs.
- One character-stat computation composes automatic growth, allocated attributes, talents, equipment and active effects once. Save canonical inputs, not duplicated derived totals.
- One damage/effect path supports basic/ability damage, mitigation, block/dodge/crit, armor/resistance, shields and ordered procs as needed by Warrior/Broodmother. Specify rounding, soft limits, snapshots and refresh/expiry.
- Resolve attack speed, windups, range, regeneration and cooldown timing; retain deliberate standalone choices where native details do not matter. Add explicit effect cleanup/reset and event-local state.
- Define an encounter contract for enter, update, victory, defeat, abandon and return using an earned character. Victory produces a single reward transaction; fixture constants never enter player state.
- Add reusable walkable boundaries, collisions, pathing/target reach and multi-enemy handling needed by the approach and eggs/adds. Avoid permanent overlap and unreachable interaction points.
- Define seeded RNG boundaries for combat, loot and encounter scheduling; retries/loads must not accidentally duplicate committed rewards.

Exit: existing ordinary fights use the shared character/stat/damage contracts; boss integration can consume the same character without a training loadout. Regression behavior is accounted for. A small real multi-actor encounter demonstrates targeting, movement, cleanup and consistent effects.

### P03 — Finish the pre-Broodmother Warrior build and economy

Status: active2026-12-20. Talent/skill slice implemented: legal points/ranks, canonical stance tradeoffs, Q/1/2/3 skills, solo Improved Charge, free early camp respec, schema8 and reviewed level10 growth. See [Warrior build contract](warrior-build.md). Equipment/inventory slice is implemented and verified: canonical owned instances, curated tier0 Tol’Calm stock, buy/equip/sell, separate loot RNG and persistent reserve. See [equipment contract](equipment-economy.md). Purchased consumables, persistent shared cooldowns and Spirit regeneration are implemented and verified; see [supplies](supplies.md). The0.9 checkpoint passes all16 game suites on Linux and installed Windows under Wine,48 Python tests and installer lifecycle/artifact checks; [real Windows QA](qa-0.9.md) remains pending. Next active: resolve preparation pacing and record an earned budget/build comparison. The [earned preparation audit](preparation-ledger.md) now measures the current playable route, including movement, six quest rewards, legal purchases/drops, saved loadout and three legal talent comparisons. It exposes excessive repeated camp fights and surplus gold; the60-minute user pacing target is not met. P03 remains incomplete.

Depends on: P01 and P02.

- Recover talent-point grants, unlock levels, prerequisites/exclusions, skill ranks and respec rules. Implement the Warrior abilities and choices actually available before the first boss; extend later ranks only as progression requires them.
- Implement inventory/equipment slots, item requirements, owned instances, stack counts, equip/unequip/swap, tooltips and canonical stat rebuild. Preserve missing resources on changes according to a documented rule; never create healing or stacking exploits.
- Identify legitimate pre-boss loot/vendor/quest sources and define the standalone generated-item rules needed for progression. Do not grant the Warrior's Vormur Storm Shield (Proving reward), other class quest rewards or Broodmother drops before their source quest/kill. Use a safe, explicit loot-selection rule with appropriate rarity/progression. Document any deviation from the ambiguous source indexing; reproducing that indexing defect is not a prerequisite.
- Add source-backed consumables and purchase/use/cooldown/stock behavior. Remove free training potions from campaign integration. Implement buying/selling and source-supported storage only where needed.
- Resolve the early XP curve choice and level growth with source/user benchmarks. Account for quest XP, ordinary combat and repeat farming; expand beyond level8 only with a reviewed curve and caps.
- Show a usable character/build/inventory interface and a clear next objective. Give each allowed choice a real effect, including tradeoffs.

Exit: a fresh Warrior can earn and equip a viable pre-boss build through legal gameplay, with meaningful alternative build choices evaluated, with working talent prerequisites and sustainable resource/consumable decisions. Equip/save/load/unequip and talent recalculation are reversible and never stack. A progression ledger explains the actual path and time/combat required to reach readiness.

### P04 — Complete the real opening route and save/run rules

Depends on: P01–P03.

- Replace the one-enemy grind path with the source-informed quest/enemy/travel graph. Complete necessary quest targets and supporting optional content; preserve collection prerequisites and full species counts (Cave Infestation is not just eight Spiders).
- Add encounter persistence and meaningful rest/respawn rules. Separate exploration/quest state, character progression, active run settings and temporary boss attempts.
- Decide from source plus user input how the same character enters difficulties, which progress persists, which areas reset, and whether character selection requires multiple slots. Do not invent a three-difficulty player gate from the development order.
- Implement Normal defeat/recovery, boss entry/exit, save timing and interrupted-run handling. Plan Legendary/Heartcore records now, but implement their exact consequences in their own gates.
- Make reward and quest completion atomic with the defeated encounter; handle full inventory, failed save and crash/reload without lost or duplicated rewards. Define rollback limitations honestly for an offline game; no account anti-cheat emulation.

Exit: a new character can follow the opening route into a boss-ready saved state without debug grants, artificial stat multipliers or hundreds of placeholder rest kills. Quest blockers are discoverable, travel works, and restarting the app preserves the run.

### P05 — Complete Broodmother on Normal

Depends on: P02–P04.

- Re-audit every relevant boss/add/egg initialization, spell/status, targeting, phase, reset and reward path. Resolve provisional egg/add scaling and missing hooks or record a deliberate port decision with evidence.
- Integrate the earned character, skills, equipment, consumables, arena navigation, entry/return and death policy. Preserve timings/counterplay; replace mandatory multi-person interactions with explicit solo interactions, not blanket enemy nerfs.
- Implement normal/VX objective success and failure, proper rewards and quest turn-in, ordinary/epic loot eligibility and permanent records. Preserve the conditional random epic pool; Mandible is not guaranteed.
- Verify no-egg-kill, egg-kill, early kill, wipe, abandon, retry, return-to-title and interrupted-save cases. Test phase-boundary scheduling and cleanup under long fights as well as fast kills.
- Record earned builds, attempt strategy, resource use, survival windows and actual completion time. Compare source expectations and user feedback. A scripted win using2600HP is not evidence.

Exit: reproducible complete new-character → preparation → Normal boss victory → loot/quest reward → save/Continue route. A viable source-informed Warrior build, a documented comparison of relevant build choices, and meaningful failure/counterplay are demonstrated. Do not invent a second viable early build merely to satisfy a quota. User can test the actual installer; material QA issues are resolved or explicitly blocking.

### P06 — Complete the same boss on Legendary, then Heartcore

Depends on: P05. Do not move to another main boss yet.

**Legendary:** recover/apply its actual stat/spell/behavior/loot rules; use legal earned equipment and run entry; verify reset/recovery, records and rewards; repeat success/failure/persistence and balance checks. A health multiplier alone does not satisfy this task.

**Heartcore:** separately recover/apply its rules, especially death, revival/attempt limits, recovery and reward consequences. Present these clearly before entering a run. Persist consumed resources and terminal outcomes so ordinary retry/Continue cannot silently erase them. Resolve unexpected shutdown behavior without silently converting Heartcore into Normal.

Exit: both modes have complete campaign entry/exit, earned-build wins, meaningful difficulty, failure consequences, qualified rewards/records and save/load checks. All three boss difficulty rows are complete before the next boss starts. Ask the user for any material unresolved death-policy adaptation before implementing it.

### P07 — Repeat the boss-by-boss campaign loop through the full Warrior campaign

Depends on: P06. Use the verified graph from P01, not numeric boss IDs.

For **each next boss**, execute this exact task group:

1. Recover its region/quest/gear/level dependencies and any new system; add them to coverage.
2. Implement only required shared-system extensions and the complete route/preparation content.
3. Complete earned-character Normal, including loot, quest consequences, repeatability and records.
4. Complete Legendary, then Heartcore, including their distinct consequences.
5. Run success/failure/reset/save tests and a continuous playthrough from the previous completed segment; package a QA build and resolve material defects.
6. Mark that boss's three gates complete, update the coverage ledger, then select the next verified dependency.

Expand Warrior skills, talents, levels, equipment tiers and source-supported crafting/upgrades along this path. Include optional bosses and quests at their source-appropriate stage; do not reduce “full campaign” to only a story-boss list. Recovery from being undergeared must be a playable farming/build loop, not a debug instruction.

Exit: a Warrior can complete all ordinary campaign branches/endings and source-confirmed repeatable endgame preparation on N/L/HC, with progression connecting all implemented content.

### P08 — Nightmare and UVX

Depends on: complete P07; required advanced progression systems may be implemented as prerequisites here.

Implement Nightmare gameplay/entry/death rules and each supported boss's distinct mechanics; then complete its UVX conditions, failure/reset behavior, rewards and persistent records. Follow the verified supported-boss list. For Broodmother, trace colored adds, hatchlings, ground hazards, sacrifice/modifier interactions and end-of-fight escape; the existing predicate alone is insufficient.

Exit: all source-supported Nightmare/UVX encounters are playable by Warrior pure solo with deliberate adaptations, real gear/resource routes and no fake eligibility. Both successful and invalidated runs are verified.

### P09 — Champion

Depends on: P08, following the user's UVX-before-Champion priority.

Recover supported encounters, fixed levels/build/gear constraints, entry/setup, Champion-specific balance and applicable VX combinations. Implement setup, retry/abandon/resume rules, result records and rewards without leaking fixed challenge builds into campaign saves. Verify every supported Warrior encounter.

Exit: Champion is a distinct functioning challenge system, not a Heartcore multiplier or menu label.

### P10 — Complete remaining advanced progression and required modes

Depends on: preceding campaign/mode foundations; order inside this task is determined by the source eligibility graph.

- Task VX: ordered story bosses, travel restrictions, success/failure and World Level rewards.
- World Level/other source progression: persistent offline equivalents for meaningful unlocks and rewards. Audit account/event-only bonuses; ask before materially removing gameplay rewards or inventing replacement grinds.
- Empowered Heartcore: actual supported levels, resolved default-vs-explicit multiplier discrepancy, correctly scoped damage, encounter and quality/reward rules. Keep UV distinct from UVX.
- Pioneer: eligibility, progress-dependent level caps, records and reward consequences.
- Empowered Tower: full required Ommog/tower content, Nightmare eligibility, contextual multipliers, rewards and termination rules.
- Victorious General: fresh-character run setup, distinct balance, restrictions, The Twins VX completion, achievements/rewards.
- Other source-confirmed endgame content: inventory and implement rather than assuming these named modes cover everything (e.g. item/card/shard systems where confirmed by source).
- Hero Test: a clearly separated sandbox with no campaign reward/progression contamination. No public practice mode.

Exit: Warrior pure solo has the full requested campaign/endgame/mode experience. Every supported combination is cataloged and verified; unsupported combinations are prevented and explained. User accepts the Warrior completion milestone before the class expansion begins if outstanding gameplay judgments require their decision.

### P11 — Add the remaining original playable classes

Depends on: Warrior solo completion P07–P10.

Confirm selectable classes and alternate forms from source; do not count rawcode variants as separate classes. Order implementation by distinct mechanics and reuse (e.g. a ranged caster, healer, transformation/pet/stealth class), then cover all remaining confirmed classes. Select the exact order after the catalog exists.

For each class: automatic growth/resources → abilities/talents/ranks/exclusions → equipment restrictions and unique effects → UI/input → early earned campaign → whole-campaign and supported-mode solo feasibility → save/migration and respec → user QA. Preserve class identity; a solo adjustment must not turn every class into a Warrior with different artwork.

If a mandatory mechanic is impossible for a class, document its purpose and offer a concrete encounter-specific adaptation. Ask before removing it, requiring companions in pure solo, or materially changing the class. Validate all mandatory bosses at supported difficulty levels; use targeted build/edge-case combinations rather than claiming to exhaust every possible gear permutation.

Exit: all confirmed original classes can progress from creation through the full supported solo game, with their actual abilities/builds and appropriate encounter adaptations.

### P12 — AI companion mode

Depends on: pure solo completion. Earlier interfaces support it but AI development does not delay solo milestones.

Recover encounter role/party demands, then implement companions using the same actor/ability/gear rules. Add party creation/recruitment, explicit party-size scaling, threat/taunt, tank positioning, healer triage/dispels/resource control, DPS/support priorities, hazard avoidance, resurrection/death policy and encounter-specific coordination.

Provide concise follow/hold/rally/focus/role-priority controls with visible state. Companions must not gain hidden invulnerability, unlimited mana, perfect knowledge or mechanics exemptions. Specify allowed reaction timing and scaling. Handle path blockage, targeting conflicts and a dead controlled hero.

Validate first on Broodmother, then each completed encounter/mode with relevant party compositions. Check command obedience, mandatory mechanics, threat stability, healing waste, resource pressure and meaningful player agency. Persist party roster/equipment/run state and prevent companion inventory/reward duplication.

Exit: every supported campaign/mode works in companion mode with preserved role demands, documented deviations and successful/failing QA scenarios. Pure solo regression remains clean.

### P13 — Final presentation, usability and release

Polish incrementally throughout; reserve this gate for whole-game consistency rather than leaving all usability until the end.

- Cohesive original or appropriately licensed visuals/audio, distinct readable enemies/areas, animation/telegraphs and clear sound cues. Do not distribute raw Warcraft assets by default. Detailed visual style is a later user decision before major asset production.
- Usable key rebinding, audio/display/UI scale settings, readable color-independent cues, tooltips/help, clear difficulty consequences and input handling. Check resizing, focus loss and performance with late-game actor/effect counts.
- Complete character/run management, save migration from supported releases, backup/recovery, disk failure handling and clear errors. Save formats and content IDs are versioned.
- Full offline Windows packaging, install/reinstall/real upgrade/uninstall, non-admin and Unicode paths, writable/read-only/locked-file scenarios, crash/close behavior and multiple supported display/GPU configurations.
- Fresh-machine Windows10/11 QA and a continuous campaign completion run from a clean character for each mode family, plus per-class/companion coverage from earlier gates. Wine is an additional check, not a substitute.
- Audit coverage ledger, unresolved decisions, severe defects, required modes and release artifacts. Provide player guide, release notes, checksums and known limitations. Signing/distribution arrangements are handled before public release; no purchase/account action without authorization.

Exit: every required coverage row is complete or has an explicit user-approved exclusion, no progression/save-loss/duplicate-reward blockers remain, real Windows gates pass, and the user accepts release-candidate gameplay. Remaining cosmetic defects are documented, not disguised as completed work.

## 5. Boss and class coverage safeguards

The existing source index names the following bosses. These are **inventory IDs, not the execution order**:

| ID | Name | N / L / HC campaign status |
|---|---|---|
|0|Broodmother|not complete / not complete / not complete|
|1|Narith|not started / not started / not started|
|2|Sand Golem|not started / not started / not started|
|3|Lord Naztar|not started / not started / not started|
|4|Karrix|not started / not started / not started|
|5|Avnos|not started / not started / not started|
|6|Karnos|not started / not started / not started|
|7|Karavnos|not started / not started / not started|
|8|Muarki|not started / not started / not started|
|9|Vjaier|not started / not started / not started|
|10|Crueltis|not started / not started / not started|
|11|Tal'navi|not started / not started / not started|
|12|M'Karsa|not started / not started / not started|
|13|Ancient Hydra|not started / not started / not started|
|14|Ortakna|not started / not started / not started|
|15|Crypt Fiend|not started / not started / not started|
|16|Ghoul|not started / not started / not started|
|17|Zanatath|not started / not started / not started|
|18|The Twins|not started / not started / not started|
|19|Talus|not started / not started / not started|

P01 must establish mode applicability, route order, side/story classification and encounters missing from this list. A source-inapplicable difficulty is marked N/A with evidence, not fabricated to fill a table.

Candidate class names already cataloged: Warrior, Arcanist, Pyromancer, Cleric, Barbarian, Ranger, Shadowblade, Chaotic Knight, Druid, Hydromancer, Phantom Stalker, Paladin, Medicaster, Chronowarper, Venomancer, Aeromancer, Earthquaker, Shadow Shaman, Necromancer, Fighter. P01 verifies18 selectable classes and grouped Druid/Chaotic Knight/Chronowarper forms. Necromancer and Fighter are hidden, explicitly rejected selection entries in exact8e; retain them as unavailable source placeholders, not invented playable classes. P11 recovers transformation unlock mechanics for the18 actual classes. All except the partial Warrior are unimplemented.

## 6. Verification and balance method

Every completed gameplay feature must join the real loop: acquire/unlock → use → succeed or fail → obtain appropriate consequences/rewards → save → resume. Use independently reviewed source arithmetic, event timelines and stated adaptations as expectations. Do not derive expected results solely from implementation output.

Testing layers:

1. Small deterministic mechanics/data checks: thresholds, prerequisites, rounding, effect lifecycle and loot eligibility.
2. Simulation scenarios: phases, resource sustainability, AI/pathing, success/failure, interruption and cleanup.
3. Full earned progression scenarios: fresh character or legitimately saved predecessor state; no hidden training stats or gifted post-boss equipment.
4. Persistence/failure scenarios: migration, duplicate transactions, full inventory, failed writes, lost focus, process interruption, difficulty/run transitions.
5. Render/input checks and human QA: targeting, controls, readability, navigation, pacing, challenge and original-game comparison.
6. Installed Windows scenarios: executable/PCK/payload, lifecycle and real-machine play.

Use fixed seeds for reproducibility plus multiple seeds/builds for balance. Loot tests verify the algorithm and probability bounds, not exact counts in a tiny sample. Record actual builds, skill use, consumables, deaths, fight duration and failure causes. Establish numerical balance targets from source and user benchmarks; do not invent universal kill-time or win-rate targets in advance.

A bug affecting save integrity, progression reachability, quest/loot duplication, mandatory mechanics or claimed mode rules blocks that milestone. Unrelated later content does not block a completed earlier slice. Publish explicit limitations and evidence levels.

## 7. User collaboration and manual tasks

The agent handles extraction, coding, data conversion, automated tests, packaging and documentation. Request only the observation/decision that cannot be established independently. For each request provide the exact build/map/version, short steps, what to report and why it matters.

| When | User contribution | Effect if unavailable |
|---|---|---|
|Now / P01–P03|Approximate pre-Broodmother Warrior level, skills/talents, gear/consumables on N/L/HC; how difficulty changes used existing characters|Continue source work; mark balance/run-policy assumptions and resolve material choices before their gate|
|P03–P06|Optional representative original save/build information; screenshots or recordings only if the user can produce them|Use source plus documented adaptations; no false runtime-verification claim|
|Each playable milestone|Install the supplied Windows build; follow a short route and report controls, pacing, errors, expected-vs-actual behavior|Automated/Wine work continues; real-Windows gate remains open|
|Before Heartcore implementation|Confirm source-informed death/revival/save continuity adaptations if ambiguous|Do unrelated work; do not ship a guessed consequence policy|
|First boss and each major campaign tier|Playtest one or more prepared earned builds; assess challenge and recognizable mechanics|Report simulation evidence separately; subjective fidelity remains unverified|
|Before major art production|Approve concrete visual/readability options and any licensing/distribution costs|Retain readable original placeholders; gameplay work continues|
|Release candidate|Fresh install/upgrade and sustained real Windows play; accept or reject remaining gameplay defects|Do not declare final Windows release complete|

User answered the build question on2026-12-18: use droplist item levels as approximate boss levels (Legendary+1, Heartcore+2), map unit XP/levels and talent trees, and derive builds from available rarity/stats. Exact builds need not be supplied from memory. Character continuity across difficulties was not answered; recover the sensible source-inspired flow and ask only if a material design choice remains. No further memory/build question, file upload or original-runtime recording is required now. Later original save analysis must remain read-only and use copies; it must not overwrite the user's originals or import platform account restrictions into the standalone game.

QA reports should include build version, Windows version, character/difficulty, steps, expected behavior, actual behavior, reproducibility, and a screenshot/log/save copy if useful and available. Send targeted follow-ups instead of asking the user to test “everything.”

## 8. Current task register and next actions

| Task | Status | Immediate output |
|---|---|---|
|Planning audit and user scope decisions|complete|This plan; Warrior first, pure solo first, user memory/QA available|
|P00 baseline stabilization|complete|Verified0.7 milestone, action-bar fix, current docs and installer|
|P01 dependency/coverage inventory|complete at planning depth|[Coverage ledger](content-coverage.md),155 encounter templates,18 selectable classes, separate story/travel order and [first-boss build inputs](first-boss-preparation.md)|
|P02 shared contracts|complete|Verified0.8 package; playable group combat, schema7 per-actor transactions and internal earned-character boss lifecycle|
|P03 pre-boss build/economy|active|Talents, equipment, vendors and supplies implemented; earned budget and legal build comparison recorded; preparation pacing/readiness remain open|
|P04 opening route/run persistence|not started|Complete route and coherent run rules|
|P05 Broodmother Normal|not started|Earned campaign victory and rewards|
|P06 Broodmother Legendary, then Heartcore|not started|Both complete difficulty gates|
|P07–P13|not started|Later campaign, modes, classes, companions and final release as above|

Planning/P00/P01/P02 are complete at their stated boundaries. Next execute P03, then P04; do not add another isolated quest or arena feature merely because it is easy. Keep this register current as tasks finish and break each newly active task into concrete implementation checks. Replan only when source evidence or a user decision changes dependencies, preserving completed work and recording the reason.

No honest completion date or percentage is available yet: the full content catalog, late-game mechanics and balance/QA effort are not resolved. Report verified gates and remaining blockers; provide estimates after representative complete boss/system work establishes a real baseline.

# Broodmother practice encounter — version0.4.0

This milestone adds a playable **Normal-only training encounter**, launched from the title menu. It advances the boss implementation without requiring a campaign character that the game cannot yet build. The separate temporary Warrior, training potions and spell telegraphs are explicitly provisional. This is not a complete or runtime-matched port of Broodmother, and does not complete the required VX/UVX mode plan.

## Playable behavior

Click Broodmother to engage and auto-attack; WASD/arrows or ground click moves and cancels your windup. Q uses Shield Slam on the selected boss, egg or spider. R consumes one of three training potions, healing45% maximum HP and100mana with a20-second cooldown. Pause and focus loss freeze the entire encounter. Retry starts a fresh attempt. Returning to title abandons it. Existing journey/backup files are never read, written or rotated by the rehearsal.

Broodmother alternates35 seconds of combat,35 seconds of invulnerable egg phase, and5 seconds of return/hatching. Eight eggs appear sequentially every.75seconds. Phase adds arrive every6seconds during the egg phase. Preserved eggs produce two hatchlings each; after any egg is killed, each remaining egg produces three. Previous-wave hatchlings are removed at the next hatch boundary without ordinary death callbacks. Phase adds remain until killed or the attempt ends.

The boss and spiders chase, telegraph melee attacks and check range on impact. Acid circles and web circles target the hero's position at announcement; move out before they activate. Web roots briefly when it connects. The boss cannot be targeted or hurt while hidden; reselect her when she returns. Smaller overlapping actors take click priority so eggs/adds remain targetable.

A boss kill with no ordinary egg deaths produces a **VX practice result**; otherwise it is a Normal practice result. A fast kill before eggs appear can qualify, matching the source predicate. There are no campaign rewards, XP or permanent boss records yet. Death or leaving never produces a victory. All enemies, hazards and attack state are cleared on completion/abandonment; retry resets objective state, timers, potions and resources.

## Implementation and source evidence

- `game/scripts/broodmother_phase.gd`: rendering-independent chronological scheduler and per-attempt objective state. Deadlines are processed in time order; phase boundaries precede coincident callbacks from the outgoing phase. `start()` clears the previous attempt. Terminal results freeze; a stopped encounter cannot produce queued events.
- `broodmother_session.gd`: Normal combat, target IDs, hero/enemy resources, attacks, hazards and cleanup. The caller advances it at fixed60Hz; it is not intended for arbitrary large simulation steps.
- `broodmother_practice.gd`: separate screen, controls, source-shaped arena, phase/objective HUD and pause/retry/return. It has no SaveStore dependency. Main's title entry leaves the saved journey intact.
- [Source artifact](../data/source/v8e/broodmother_encounter.json): fingerprinted target map/script/SLKs, selected unit fields/field lines, arena rectangles and function ranges/body hashes. Reproduce with `python3 tools/recover_broodmother_encounter.py extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a data/source/v8e/broodmother_encounter.json`.

Source WKR starts phase1 with35s transition, acid10s and first web15s. V0R/CWV/CXV/CYV define the35/35/5 cycle, subsequent web11s, eight egg spawns at.75s intervals and add waves every6s. The port hides the boss immediately in phase2 instead of animating her route while laying; the invulnerability and spawn cadence are retained. The final arena is not a copied terrain/pathing map: it uses the source MAA rectangle and egg/add/return centers translated by(22624,1760), with a uniform.245 render scale and Y inversion. The broken/uninitialized HWE[0] spawn is deliberately replaced with one of four explicit valid locations. A second Normal phase add has50% probability and uses a different location. These are local seeded-RNG decisions, not a reconstruction of native random sequences.

Normal boss HP4097 is `int(2650*1.3*1.175 + 8*6.25)`, from n00M and K8N's early-zone EL path with one hero. Armor15, speed280, dice23…27, interval1.4 and windup.5 use source fields. Real attack bonus5.58875 is retained until the standalone armor resolver's final truncation. Source speed bonuses and untraced template hooks are not modeled.

For temporary spawned units the prototype applies the ordinary BL Normal formula to raw n02I/n02K/n02H stats: phase add165HP/armor13, hatchling139HP/armor11, egg120HP/armor10. **This uniform spawned-unit scaling is a provisional composition**, not verified IMP/template initialization. CXV requests5040 current life for a solo egg; the port bounds life to the chosen120 maximum rather than treating that request as a maximum-health definition. Actual source maximum-health/clamping behavior remains unresolved. Phase adds move210 (VOR override), hatchlings300 (unit field). Both use13…15 dice plus3.856, windup.5; their attack intervals are1.8/1.7. Navigation, physical collision, buffs, dodge/crit and all native initialization effects are not complete.

## Explicit training adaptations

The training Warrior has2600HP,400mana,35armor,180AP, basic damage82…85, movement300, attack interval2s/windup.55, and mana regeneration2/s. Shield Slam retains `20+1.6*AP`, ±4.5% variance,10mana and3.5s cooldown. Melee range uses target-edge approximations (boss265, small actor145); Slam allows15 more. These are rehearsal settings, not a recovered level-eight build, equipment reward or future campaign balance promise. They never enter a character save.

Acid is currently a1.2-second location warning followed by a5-second radius150 zone ticking18.4 once per second. Web is a1-second location warning, radius150, one19.2 hit and1-second root; return web uses3.84damage. The damage bases correspond to Normal BMN(23)/BMN(24), with phase3 web's80% reduction. **Delivery, duration, target locking and dodgability are adaptations**: original VNR/VMR use a targeted projectile and a facing cone/projectile with periodic buffs. This prototype does not claim their source semantics. It must not be used as evidence that these exact tells or ground pools existed in TKoK. Full poison/web effects and source-informed solo counterplay are next work.

The practice loadout and potions make the mechanism test runnable while level-eight character stats, gear and progression are unfinished. Keep source-style enemy pressure; do not copy this loadout into campaign characters or interpret a scripted training win as validated campaign balance.

## VX / UVX scope

Normal egg eligibility is connected to actual target deaths and the practice result. Scripted hatching/cleanup does not invalidate it. The reusable objective layer additionally tests Nightmare's `HOE>1 and HLE` boss-death predicate, immediate failure on protected-hatchling death, and the arena-exit assignmentHOE=-1. Later egg-phase entries increment that score as the source does; it is not a permanent achievement counter. The layer awards no real rewards.

**Nightmare/UVX combat is not exposed yet.** The colored phase adds, persistent poison/lurker zones, sacrifice buffs, hatchling modifiers/reflection/healing interactions, end-of-fight poison escape, complete spell/status system and exact reward paths still need implementation. Passing objective-unit tests alone does not make UVX playable. Champion and Empowered Heartcore remain required future work in [the mode plan](difficulties.md#required-implementation-plan).

## Validation and next work

`test_broodmother.gd` checks exact source phase/event times, large-versus-partitioned scheduling, eight eggs/five add waves, invulnerability, real egg damage and hatching counts, objective success/failure/reset/freeze, a scripted Normal VX training win, movement avoidance of web, root/potion cooldowns, terminal cleanup, scene pause/focus/retry/return, and byte-identical campaign-save isolation. Rendered egg/hatch previews are written to the OS cache. The existing Spider/save/difficulty suites remain separate regressions. The Windows installer checker also runs this test against exported resources.

Next replace the temporary loadout with level/build/equipment systems, finish source-informed poison/web behavior and collision/navigation, connect route/arena/return flow and campaign state, and implement reward records. Then add the Nightmare combat systems and end-to-end UVX checks before exposing that difficulty for this boss. Broader mode-plan checkboxes remain open until gameplay, records/rewards and persistence are complete.

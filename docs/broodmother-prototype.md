# Internal Broodmother encounter fixture — mechanics through0.4.1

**As of0.5.0 this fixture has no public title entry.** The user requested regular gameplay instead of practice mode. Its mechanics are retained for integration into the real campaign; see [campaign priorities](campaign.md). The earlier milestone added a **Normal-only training encounter** for development. It advances the boss implementation without requiring a campaign character that the game cannot yet build. The separate temporary Warrior, training potions and the added web windup are explicitly provisional. This is not a complete or runtime-matched port of Broodmother, and does not complete the required VX/UVX mode plan.

## Playable behavior

Click Broodmother to engage and auto-attack; WASD/arrows or ground click moves and cancels your windup. Q uses Shield Slam on the selected boss, egg or spider. R consumes one of three training potions, healing45% maximum HP and100mana with a20-second cooldown. Pause and focus loss freeze the entire encounter. Retry starts a fresh attempt. Returning to title abandons it. Existing journey/backup files are never read, written or rotated by the rehearsal.

Broodmother alternates35 seconds of combat,35 seconds of invulnerable egg phase, and5 seconds of return/hatching. Eight eggs appear sequentially every.75seconds. Phase adds arrive every6seconds during the egg phase. Preserved eggs produce two hatchlings each; after any egg is killed, each remaining egg produces three. Previous-wave hatchlings are removed at the next hatch boundary without ordinary death callbacks. Phase adds remain until killed or the attempt ends.

The boss and spiders chase, telegraph melee attacks and check range on impact. Acid missiles follow the hero and apply seven seconds of poison. Web displays a fixed frontal cone for one second: move sideways or behind Broodmother before it fires. Once selected, the web missile follows its target and applies impact damage plus a five-second root with periodic damage. Return web selects heroes within2000 units regardless of facing. Root stops movement but permits attacks, Shield Slam and potions. The HUD shows both effect timers; potions heal without cleansing either effect. The boss cannot be targeted or hurt while hidden; reselect her when she returns. Smaller overlapping actors take click priority so eggs/adds remain targetable.

A boss kill with no ordinary egg deaths produces a **VX practice result**; otherwise it is a Normal practice result. A fast kill before eggs appear can qualify, matching the source predicate. There are no campaign rewards, XP or permanent boss records yet. Death or leaving never produces a victory. All enemies, hazards and attack state are cleared on completion/abandonment; retry resets objective state, timers, potions and resources.

## Implementation and source evidence

- `game/scripts/broodmother_phase.gd`: rendering-independent chronological scheduler and per-attempt objective state. Deadlines are processed in time order; phase boundaries precede coincident callbacks from the outgoing phase. `start()` clears the previous attempt. Terminal results freeze; a stopped encounter cannot produce queued events.
- `broodmother_session.gd`: Normal combat, target IDs, hero/enemy resources, attacks and cleanup. The caller advances it at fixed60Hz; it is not intended for arbitrary large simulation steps.
- `broodmother_spells.gd`: target-following projectiles, locked web windup and per-target periodic effects. Refresh replaces the existing effect and restarts its tick clock; expiry includes the final tick. The session stops it on pause and clears it on every terminal outcome/retry. Projectile travel uses the fixed60Hz caller contract.
- `broodmother_practice.gd`: separate screen, controls, source-shaped arena, phase/objective HUD and pause/retry/return. It has no SaveStore dependency. Main's title entry leaves the saved journey intact.
- [Source artifact](../data/source/v8e/broodmother_encounter.json): fingerprinted target map/script/SLKs, selected unit fields/field lines, arena rectangles and function ranges/body hashes. Reproduce with `python3 tools/recover_broodmother_encounter.py extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a data/source/v8e/broodmother_encounter.json`.

Source WKR starts phase1 with35s transition, acid10s and first web15s. V0R/CWV/CXV/CYV define the35/35/5 cycle, subsequent web11s, eight egg spawns at.75s intervals and add waves every6s. The port hides the boss immediately in phase2 instead of animating her route while laying; the invulnerability and spawn cadence are retained. The final arena is not a copied terrain/pathing map: it uses the source MAA rectangle and egg/add/return centers translated by(22624,1760), with a uniform.245 render scale and Y inversion. The broken/uninitialized HWE[0] spawn is deliberately replaced with one of four explicit valid locations. A second Normal phase add has50% probability and uses a different location. These are local seeded-RNG decisions, not a reconstruction of native random sequences.

Normal boss HP4097 is `int(2650*1.3*1.175 + 8*6.25)`, from n00M and K8N's early-zone EL path with one hero. Armor15, speed280, dice23…27, interval1.4 and windup.5 use source fields. Real attack bonus5.58875 is retained until the standalone armor resolver's final truncation. Source speed bonuses and untraced template hooks are not modeled.

For temporary spawned units the prototype applies the ordinary BL Normal formula to raw n02I/n02K/n02H stats: phase add165HP/armor13, hatchling139HP/armor11, egg120HP/armor10. **This uniform spawned-unit scaling is a provisional composition**, not verified IMP/template initialization. CXV requests5040 current life for a solo egg; the port bounds life to the chosen120 maximum rather than treating that request as a maximum-health definition. Actual source maximum-health/clamping behavior remains unresolved. Phase adds move210 (VOR override), hatchlings300 (unit field). Both use13…15 dice plus3.856, windup.5; their attack intervals are1.8/1.7. Navigation, physical collision, buffs, dodge/crit and all native initialization effects are not complete.

## Explicit training adaptations

The training Warrior has2600HP,400mana,35armor,180AP, basic damage82…85, movement300, attack interval2s/windup.55, and mana regeneration2/s. Shield Slam retains `20+1.6*AP`, ±4.5% variance,10mana and3.5s cooldown. Melee range uses target-edge approximations (boss265, small actor145); Slam allows15 more. These are rehearsal settings, not a recovered level-eight build, equipment reward or future campaign balance promise. They never enter a character save.

Version0.4.1 replaces the old temporary ground circles with source-informed missiles and periodic effects:

| Normal solo effect | Impact | Periodic damage | Duration / control |
| --- | --- | --- | --- |
| Acid ball | No direct hit with only one hero |18.4 every1s, seven ticks |7s poison, follows movement |
| Web spray |32 |19.2 every1s, five ticks |5s root |
| Return web, landing in phase3 |6.4 |3.84 every1s, five ticks |5s root |

VMR calls I9N with1200 range and55 degrees **full cone width**; I9N halves the angle for selection. OLM/OMM route through YOL/KGN, using1200 projectile speed. ASG[596]/[597] inherit ASG[88]'s WQT homing update (187124–187144), and XIL dispatches **AQG**, whose596/597 callbacks are D3U/D4U (187879–187884). Do not confuse these with unrelated J6L callbacks at the same numeric index. D3U applies BMN(40) impact, reduced80% in phase3, and a5s H3E buff. CRV snapshots BMN(24), also reduced80% in phase3; CSV removes root and CTV supplies periodic damage. D4U applies7s H4E; CUV/CVV supply BMN(23) periodic damage. Its splash loop excludes the original target when counting nearby heroes but damages the original target inside the loop; with one hero the loop is empty, so this solo implementation has no initial acid damage. Companion splash semantics need an explicit later decision, not a copied target-loop bug. BMN applies .8 for Normal solo.

WKR registers both buffs with1s periodic callbacks. E6O delivers the final tick before expiry; FFO replaces the existing same-type buff and restarts its periodic clock. The port preserves these semantics. Damage/root magnitude is sampled at impact, then retained for the effect's life even across phase changes. Effects remain active while the boss hides, but are cleared on victory, defeat, abandon or retry. Spell damage currently uses these payload values directly; gear resistances and control immunities remain unfinished.

**Solo adaptation:** web has a visible1s windup with locked facing/origin; Broodmother suspends her melee attack and movement during it. After the windup, eligible targets receive homing missiles. The source selects its cone immediately. Return web has no added windup, uses the source2000-radius selection, and retains reduced phase3 damage. Missiles use straight2D pursuit instead of the native3D arc; impact is resolved on the next fixed simulation step. These intentional adaptations are not claims about original telegraphs or native timing. Acid is a following debuff, not a dodgeable poison pool. Nightmare spiderling pools are a separate future mechanic.

The practice loadout and potions make the mechanism test runnable while level-eight character stats, gear and progression are unfinished. Keep source-style enemy pressure; do not copy this loadout into campaign characters or interpret a scripted training win as validated campaign balance.

## VX / UVX scope

Normal egg eligibility is connected to actual target deaths and the practice result. Scripted hatching/cleanup does not invalidate it. The reusable objective layer additionally tests Nightmare's `HOE>1 and HLE` boss-death predicate, immediate failure on protected-hatchling death, and the arena-exit assignmentHOE=-1. Later egg-phase entries increment that score as the source does; it is not a permanent achievement counter. The layer awards no real rewards.

**Nightmare/UVX combat is not exposed yet.** The colored phase adds, persistent poison/lurker zones, sacrifice buffs, hatchling modifiers/reflection/healing interactions, end-of-fight poison escape, complete spell/status system and exact reward paths still need implementation. Passing objective-unit tests alone does not make UVX playable. Champion and Empowered Heartcore remain required future work in [the mode plan](difficulties.md#required-implementation-plan).

## Validation and next work

`test_broodmother.gd` checks exact source phase/event times, large-versus-partitioned scheduling, eight eggs/five add waves, invulnerability, real egg damage and hatching counts, objective success/failure/reset/freeze, a scripted Normal VX training win, web cone angle/range boundaries, homing and impact selection, source spell damage/tick counts, effect refresh/expiry, movement avoidance of web, root/potion cooldowns, terminal cleanup, scene pause/focus/retry/return including pending missiles and status timers, and byte-identical campaign-save isolation. Rendered egg, hatch, web-cone and active-status previews are written to the OS cache. The existing Spider/save/difficulty suites remain separate regressions. The Windows installer checker also runs this test against exported resources.

Next replace the temporary loadout with level/build/equipment systems, add collision/navigation and remaining spell/resistance/control interactions, connect route/arena/return flow and campaign state, and implement reward records. Then add the Nightmare combat systems and end-to-end UVX checks before exposing that difficulty for this boss. Broader mode-plan checkboxes remain open until gameplay, records/rewards and persistence are complete.

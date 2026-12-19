# Shared combat contracts — P02

P02 establishes the character, actor, damage, effect and encounter boundaries required before the Warrior build/economy work. The playable proof is the herb glade's two Gnoll Fighters. Population and geometry are deliberate standalone choices, not a reconstruction of the map's exact spawn layout. Boss campaign entry, balance and rewards remain P05.

## Canonical character and damage

`character_build.gd::stats(progression)` derives Warrior level and allocated substats from validated canonical progression. Campaign entry, combat/quest leveling, allocation, save validation and earned boss entry use it. Each rebuild returns fresh totals without mutating saved inputs. Talents and equipment extend this boundary in P03; derived bonuses must not be serialized or replayed on load.

`damage_rules.gd::physical_damage` clamps negative raw damage, multiplies critical power, halves a blocked hit, divides by `1 + max(armor, 0) * .01`, then truncates once. Callers roll crit/block/dodge and provide event-local inputs. For example,100 raw,20 critical power, block and25 armor resolve to48. This is a standalone armor adaptation. `spell_damage` retains fractional periodic damage, applies bounded fractional resistance and bypasses armor/block. Current earned builds have no spell resistance. Future gear supplies it; no resistance is granted merely by entering the boss.

Basic damage, Slam scaling, windups, ranges, attack intervals, cooldowns and regeneration consume the current stat snapshot. Enemy profiles remain source-informed. Boss training defaults remain available only to internal legacy fixtures; the earned path uses the same canonical strength/AP, defense chances, timing and regeneration as ordinary combat, including its current HP/mana/cooldown and zero free potions.

## Actors, movement and effects

`enemy_actor.gd` owns stable instance ID, definition kind, spawn/position, health, profile and timers. `CombatSession.actors` indexes records. Legacy `spider_*` properties forward to the primary actor for older fixtures, without duplicating state. Selection and damage events use IDs; windups lock a target and switching cancels the pending hit. Hero death cancels every enemy windup. Main renders/selects every actor and positions floating damage at the affected actor.

`local_navigation.gd` routes ground clicks, automatic approach, chase and retreat around live actor circles inside the area bounds. Twelve candidate points at44 units around40-unit collision boundaries form a small visibility graph. Occupied attack endpoints have alternatives. Swept collision prevents tunneling; corpses do not block. This is a deterministic small-encounter approximation, not a static terrain mesh or proof of arbitrary dense formation pathing.

`timed_effects.gd` stores actor-local records by effect key. Application copies modifiers; same-key refresh replaces magnitude and duration. Sorted independent reductions multiply; critical-power bonuses add. Effects expire before the next tick's hits; hits read current factors without changing base stats. Basic-attack reduction, received physical reduction and critical-power bonus are supported internal descriptors. Death/retreat/reset clean up appropriate actors; pause freezes time. Broodmother's periodic poison/web scheduler retains its tested final tick before expiry and refresh timing.

Active temporary effects block ordinary saves rather than silently losing duration. Persistent purchased buffs require canonical identity/source/time serialization in P03. No public ability or item receives an unreviewed bonus from this infrastructure.

## Schema7 transactions and lifecycle

Each encounter area has `campaign.encounters[area] = {cycle, actors: {actor_id: defeated}}`. A true actor flag is also its reward receipt: defeat and XP/gold are committed in the same verified file replacement. `campaign.defeated[area]` and the legacy current-combat `spider_defeated` field now summarize a full clear; validation requires agreement. Resource snapshots do not duplicate actor health/receipt state. Living enemies save only outside active/returning combat, after leash recovery; dead actors persist independently.

Kill events identify `(area, cycle, actor_id)` and kind. Main verifies current identity, cycle and actual death before awarding; duplicate, foreign-area and stale-cycle events are rejected. The receipt is marked before a save attempt so an effect/combat save gate or disk failure cannot reroll/pay twice. Pending changes stay together in memory; explicit retry commits them. Process loss or quitting without saving rolls back to the prior disk record. Partial kills can be saved after escaping the survivor, and Continue preserves the dead actor without respawning it.

Rest and defeat recovery build a candidate with a new cycle, reset actors/resources and retained progression. They write successfully **before** replacing the playable world. Failed rest leaves the old clear/partial world; failed recovery leaves the defeat screen. Safe-area rest uses the same atomic resource transition. Ordinary return-to-title uses the save gate; an explicit unsaved exit preserves the previous disk state.

Schema1–6 migration remains read-only until the next successful save. Schema6's old clear flag maps to all actors in that area: previously cleared glades stay cleared; uncleared glades receive both actors. No retrospective rewards. Existing progression, quest and gathering state remain intact. Missing actor records, malformed cycles and inconsistent aggregate flags are rejected. Future schemas are protected from downgrade.

Combat and reward rolls have separate seeded RNG streams. Boss add scheduling has its own stream, separate from hit rolls. RNG handles/state are not saved; a new session reseeds uncommitted simulation. Reward receipts, rather than replaying randomness, prevent duplicate committed awards.

## Internal earned boss boundary

`encounter_run.gd` validates and copies a Normal character, constructs Broodmother from canonical progression/current resources, advances it, collects exactly one terminal outcome and returns a character once. Victory preserves remaining resources; internal defeat/abandon returns the entry snapshot. All endings clear adds, projectiles, effects, targeting and windups. The input character remains untouched. `take_outcome()` delivers once; it grants no invented boss loot/XP. P04/P05 supply the public death/travel and reward policy before exposing this boundary in campaign.

This proves integration can consume an earned character, not that an unequipped starter can defeat Broodmother. The lethal boss strike in the lifecycle test is explicitly a fixture, not a viability result. Internal training defaults cannot enter the returned character.

## Acceptance evidence

`test_encounters.gd` uses actual starter stats/basic attacks/Slam to defeat both glade guards, escape/save/Continue after the first kill, finish the group and persist rewards. Separate fault-injection cases check partial-save failure, duplicates, foreign/stale events, failed rest/death recovery, schema6 migration and malformed records. It exercises earned boss resources, no free potion, victory/defeat/abandon cleanup, one outcome and return isolation. Rendered campaign group screenshot is inspected.

The other suites cover canonical stat nonaccumulation, independent actor attacks/targets, navigation/retreat, effects/expiry, legacy boss mechanics, earned quest/gathering progression, save corruption/version/backup and file-write failures. Release verification and manual Windows status are recorded in `qa-0.8.md` and `COMPLETION_PLAN.md`.

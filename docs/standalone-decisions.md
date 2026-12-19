# Standalone adaptation decisions

Approved direction from the user, 2026-12-05: this is a fully single-player standalone game. Warcraft III lobby artifacts and engine limitations, explicitly including damage-type machinery and loading codes, may be removed. Preserve the RPG's meaningful mechanics and challenge; do not make platform emulation a prerequisite for implementation.

This changes the earlier strict reconstruction gate. Original-source studies remain evidence, not a requirement to reproduce every defect or workaround. New standalone behavior is labeled as an adaptation; it must not be retroactively described as original-game behavior.

## Clarification — 2026-12-18

The user explicitly prioritizes general atmosphere, leveling/item progression and challenging boss fights over a1:1 recreation. Use the droplist, map unit levels/XP and talent trees to derive plausible preparation; treat boss-item levels as approximate readiness anchors (Legendary+1, Heartcore+2 guidance to cross-check). Define and document coherent standalone rules when source details are unclear. Exact native behavior, broken loot indexing and exhaustive callback recovery are not implementation gates. Preserve meaningful challenge and agreed classes/modes. The [completion plan](COMPLETION_PLAN.md) incorporates this direction.

## Keep and replace

| Area | Standalone decision | Gameplay to preserve |
| --- | --- | --- |
| Damage | Apply damage directly through one combat resolver. Remove Warcraft attacktype/damagetype enums, native-event interception, +15000 health protection and zero-delay replays. | Damage amounts, meaningful physical/spell distinctions, crits, block/dodge, armor/resistance, shields and ability-specific interactions. A source category is retained only when a rule needs it. |
| Nested effects | Give each damage event its own state and resolve explicit follow-up effects. Do not reproduce accidental shared-global resets or another caster overwriting a delayed action. | Intended reflection, procs, buffs and their documented timing/stacking. Uncertain balance outcomes require an explicit port rule and tests. |
| Saving | Local versioned files, Continue, manual save and autosave. Store canonical character/world state; rebuild derived stats once. No original save-code import in scope. | Character identity, earned progression, allocations, inventory/equipment and world progress as those systems are implemented. |
| Save/loading checks | Remove code encoding, name/account binding, server save APIs, anti-cheat bans and staged loader timers. Keep format validation and recovery from an incomplete save. | Reliable continuation without duplicated stats or lost progress. |
| Lobby/network | No hosts, player slots, votes, lobby readiness, network synchronization or server accounts. Offline boot and real pause. | Difficulty selection and two intended single-player modes: one hero, or one hero with AI companions. Companion mode is not multiplayer. |
| Scaling | Explicit difficulty/mode/party inputs. No hidden human-slot count or host-state dependency. | Meaningful challenge, encounter roles and deliberate solo adaptation. Do not globally nerf enemies or bosses. |
| Engine bookkeeping | Replace rawcodes, dummy abilities/units, handle-index arrays and binary ability stat setters with stable content IDs and explicit values. Preserve source IDs only as provenance. | Stat contributions, stacking and purposeful thresholds; do not copy accidental limits merely because the engine imposed them. |
| World/UI | Native movement, targeting, collision, inventory and quest UI. Ordinary menu flow replaces chat commands and preparation-lobby exits. | Range, positioning, resource pressure, equipment decisions and encounter counterplay. |

No blanket removal of defenses, immunities, status interactions, death penalties, loot rarity or class restrictions follows from this approval. Native Warcraft damage types may disappear while an enemy still resists spells or an ability still deals physical damage. Exact armor coefficients and progression curves need a documented standalone choice where source evidence is incomplete; do not silently invent one.

## Implementation gate

Begin a runnable prototype now using recovered content and explicit adaptations. Resolve only the source dependencies needed by the next gameplay feature. Exact native event timing, save-code compatibility and Warcraft lobby execution are no longer blockers. Original-runtime comparison remains useful for challenge and feel, but is not a prerequisite for unrelated work such as movement, menus or local persistence.

The first shell has advanced to a Warrior-versus-Spider practice fight; see [combat decisions](combat-prototype.md). The [internal Broodmother fixture](broodmother-prototype.md) retains phases, eggs and objective tracking. User direction2026-12-07 removes the public practice mode; [regular campaign growth](campaign.md) now takes priority, with each boss completed on Normal, Legendary and Heartcore before advancing. Neither prototype is a complete campaign/progression system. Equipment and progression will extend the same canonical state rather than porting the old load-time stat replay.

## Persistence contract

Version1 stored `schema_version`, `hero` (name and stable class ID), `mode`, and `location` (stable area ID and position). Version2 adds canonical current HP/mana, Shield Slam cooldown and the practice Spider-defeated flag; it migrates version1 while preserving identity/location. Derived stats are rebuilt once. Saving is outside combat; no transient attack events are serialized. There are no earned XP or inventory fields until those features exist. Later additions require a schema migration and round-trip tests. There are no Warcraft player IDs, encoded save strings, native handles or temporary combat accumulators.

Files live in Godot's writable `user://saves` directory, separate from installation files. A write uses a temporary file, validates it, retains a previous valid save, then replaces the primary file. A missing/corrupt primary can recover the backup. A newer unsupported schema is reported, not silently downgraded or overwritten. These protections are local reliability features, not account/anti-cheat enforcement. File replacement is not a guarantee against every filesystem or power-loss failure; clean-Windows recovery testing remains required.

## Pure solo targeting — confirmed2026-12-20

Pure solo has no threat scores, threat multipliers or taunts. Enemy detection, pursuit and retreat still apply. Convert threat-only skills and item bonuses into explicit useful solo effects, recording the adaptation instead of preserving dead stats. Improved Charge gains25% damage and one extra second of ordinary-enemy stun in either stance; bosses get the damage bonus without stun. Threat-based companion roles, if needed, belong to the later companion milestone and must not burden pure-solo builds.

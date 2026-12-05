# Mechanical specification — partial source reconstruction

The first populated records are in [8e mechanical findings](mechanics-v8e.md), with source locations, formulas, conditional behavior, arithmetic examples, and unresolved dependencies. The inventory and catalog are in the [reverse-engineering report](reverse-engineering.md). This document retains the evidence schema and completion gates; Phase 1 is not complete.

Additional populated records: [Warrior stat/skill dependencies](warrior-v8e.md), [damage callbacks](damage-hooks-v8e.md), [Broodmother rewards](rewards-v8e.md), and [progression](progression-v8e.md). The checked-in `tests/fixtures/source_math_v8e.json` contains 73 manually calculated source-arithmetic cases; another test covers 16 saved-level boundaries, explicitly separate from still-missing original-runtime comparisons.

## Evidence vocabulary

- **Verified source:** supported by an identified record or a complete script path in the fingerprinted target map. Note unresolved engine dependencies separately.
- **Verified runtime:** measured in the original game with recorded game build, map hash, setup, inputs, and results.
- **Inferred:** a hypothesis with supporting evidence and a concrete experiment to confirm or falsify it.
- **Unknown:** no sufficient evidence. Never substitute a generic RPG or Warcraft formula.
- **Adaptation:** a deliberate deviation for solo play, companion AI, controls, or standalone runtime. Link to the original mechanic and rationale.

A source-verified expression does not automatically verify its runtime inputs or its interaction with engine damage processing.

## Evidence record

Each recovered mechanic needs:

| Field | Required content |
| --- | --- |
| Identity | Stable mechanic ID; human-readable name; category |
| Status | One of the evidence states above |
| Provenance | Map SHA-256; archive path; line range or rawcode/field/level; extraction tool version |
| Definition | Formula/table/state transitions; units; valid ranges; defaults; evaluation order |
| Context | Class, skill rank, equipment, buffs, target, game difficulty, player/party count |
| Semantics | Rounding, numeric precision, clamping, stacking, snapshots, timing, RNG calls |
| Dependencies | Other mechanics, native calls, inherited base data, runtime build assumptions |
| Verification | Concrete inputs and expected outputs with source or original-game trace |
| Gaps | Unsupported branches, unresolved symbols, contradictory evidence, confidence limits |
| Adaptations | Separate mode rule IDs; reason, feasibility constraints, and balance results |

## Required system coverage

Every gameplay row needs source/runtime evidence or an explicit standalone adaptation before the slice is considered complete. Initial coverage: damage core, scaling, one ability, and one encounter are **partial**; class/object names are cataloged; progression has a documented conflict; complete loot, aggro, item effects, and endgame behavior remain unresolved.

| System | Required recovered details |
| --- | --- |
| Damage | Attack/spell classification; damage types; mitigation order; armor/resistance; crits; scaling; rounding; caps |
| Timing | Attack speed, windup/recovery, cooldown start, cast interruption, travel times, timer cadence |
| Status | Buff/debuff duration, stacking, refresh, dispels, immunity, crowd-control interaction |
| Targeting | Range, collision, movement speed, line of sight if used, aggro generation/decay, taunts, leashes |
| Classes | Rawcodes, attributes and growth, resources, abilities by rank, talent dependencies, build constraints |
| Progression | XP awards and curve, party sharing, penalties, level caps, unlocks, equipment requirements |
| Equipment | Slots, stats, requirements, rarity, sets, unique effects, stacking and equip/unequip behavior |
| Loot | Tables, conditional weights, independent versus exclusive rolls, quantities, ownership, rerolls |
| Enemies | Base stats, difficulty scaling, AI states, rotations, targeting and reset rules |
| Encounters | Entry/reset triggers, phases, thresholds, timers, spatial mechanics, adds, failure conditions |
| Endgame | Repeatability, reset rules, rare rewards, actual farming loops and long-term progression |
| Optional systems | Crafting/upgrades only if established in this map |

## Encounter record

For each recovered boss, capture initial conditions, participating roles, state/phase transitions, action timelines, target selection, telegraphs, counterplay, damage/status effects, arena geometry, victory/wipe/reset rules, loot, and scaling inputs. Record whether a mechanic requires simultaneous actors, assigned roles, or actions unavailable to some classes.

Keep three linked definitions:

1. Original encounter behavior and evidence.
2. Party-mode behavior, with every deviation listed explicitly.
3. Solo adaptation, including proof that the required actions are achievable by the selected class/build and still impose meaningful execution demands.

Do not silently remove mechanics or treat reduced HP/damage as sufficient evidence of solo feasibility.

## Implementation and fidelity gates

The user's 2026-12-05 [standalone direction](standalone-decisions.md) permits implementation without reproducing Warcraft damage plumbing, save codes or lobby limitations. Build the prototype incrementally from recovered gameplay and documented standalone decisions; unresolved unrelated source behavior does not block movement, menus, local saves or other independent features.

Before claiming the complete slice is faithful, resolve or explicitly adapt its damage pipeline, resource costs, timing, class/build, item interactions, progression, enemy behavior and boss state machine. Unknown gameplay remains labeled. Numerical tests must derive from reviewed source/runtime expectations or a stated adaptation decision, not the port's own output. No requirement remains to reproduce engine defects just to match an obfuscated implementation.

# Native damage boundary — 8e

Status: source study, 2026-12-05. Map SHA-256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`; script SHA-256 `3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920`. Locations below are one-based `war3map.j` lines unless a different file is named. No Warcraft runtime measurements have been made.

An ordinary native attack and Shield Slam enter the custom damage system through different paths. An ordinary attack first reaches a native damage event, then QHN redispatches its observed amount as category 1. Shield Slam calls UnitDamageUnit as category 5 with the normal-damage flag enabled. Porting S6N alone cannot reconstruct either final HP loss or native armor application.

## Native event entry and health protection

`main` calls `ExecuteFunc("TRN")` at 164695. TRN attaches TPN/TQN to KT (56559–56562). TON (56526–56532) clears HS/GS/FS for the unit's user-data index and registers EVENT_UNIT_DAMAGED. LAO calls TON at 66664; other explicit hero paths call it at 83663, 86501 and 87859. Registration is per unit; clearing these arrays is part of registration, not a generic per-hit reset.

TPN accepts only `GetEventDamage() >= 1`. An event below 1 is ignored by this handler; that does **not** establish that the engine deals no damage. TQN calls QHN only when the shared custom category OT is zero (56536–56538). For OT=1 it skips the non-attack accounting branch; other nonzero categories perform display/counter/threat work. TQN then calls TNN and conditionally Q9M for every accepted event, including OT=0/1 (56553–56557). These trailing effects are outside the operation-study helper.

QHN (54360–54381) reads the target's current maximum life and life into HS[id]/GS[id] when FS[id] is false. When FS is true, it instead reuses those shared snapshots. With observed event damage `d`, it compares `GS + d` to `HS`:

| Condition | Source operations |
| --- | --- |
| `GS + d <= HS` | Set life to `GS + d`, then RBM with amount d, ATTACK_TYPE_NORMAL, category 1, normal-damage flag false, display kind 1. |
| `GS + d > HS` | Call QGN, which stores target/source/id/d in a temporary record. If FS is false, set it true and request maximum life `HS + 15000`; then set life to the **currently read** maximum and schedule QFN with a zero-delay, nonperiodic timer. |

For example, observed life 90/max 100 with d=10 takes the immediate path; d=11 takes the deferred path. Full observed life with any accepted positive damage takes the deferred path. The observation point is supplied by the engine: these are not assertions about whether EVENT_UNIT_DAMAGED occurs before or after actual health subtraction.

QFN (54332–54343) releases its timer, checks the **current** FS flag and, if set, clears it, sets life to current max, and requests current max minus 15000. It then sets life to the **current shared GS**, redispatches the stored damage as category 1, and frees the record. It does not store a private GS/HS snapshot in that record. A second pending callback can therefore restore GS again after the first callback has cleared FS. S6N writes GS from current life for categories other than 1 (56382–56384); IJP also writes GS during spawn setup (88064). Pending callbacks do not own an isolated health snapshot.

The max-life request is not a direct engine setter: L8M → GRL/B7U → WZN (25185–25189, 187731–187732, 170580–170583, 58151–58194). WZN truncates the request and current max to integers, handles a hidden negative-life accumulator, and toggles native abilities to apply the difference. Consequently, the helper records requests and symbolic current-max reads, rather than pretending `+15000` is a verified floating-point health assignment.

## Custom arithmetic to the native call

RBM stores arguments in shared dispatch globals and executes KQL[1] (26807–26816); its attached HVU calls S6N (188280–188282, 172962–172965). The [callback study](damage-hooks-v8e.md) explains the resets before each callback and nested-call hazards.

After LU and mitigation arithmetic, S6N saves PT to local BJN before OU (56413). OU can change PT, but another callback's condition restores it from BJN. After OU, full absorb YT sets ZT=PT and PT=0; otherwise PT becomes PT-ZT. R2I truncates PT toward zero, and only a result at least 1 enters the native-call branch (56433–56446).

Under unchanged shared state during the intervening display/threat calls, the native-call selection is:

| Current OT at dispatch | S9N | Requested amount | Native damage type |
| --- | --- | --- | --- |
| 8 (pure) | Either | Saved pre-OU BJN | UNIVERSAL |
| 1 (attack) | Either | Integer PT | UNIVERSAL |
| Other | True | Integer PT | NORMAL |
| Other | False | Integer PT | UNIVERSAL |

All three calls pass the original S7N attack type, `false,false` for attack/ranged booleans, and null weapon type (56465–56471). Custom damage categories and native attack/damage types are separate inputs.

Category 8 still must pass the post-absorption integer gate. With pre-OU BJN=20.75 and final PT=20.75, subtracting 5 gives gate 15 but native amount 20.75; subtracting 20 gives gate 0 and no native call. Full absorption also prevents the call. A last OU edit that leaves PT=7.5 gives gate 7 but still dispatches 20.75. This is the source branch, not a proposed correction to pure damage.

S6N reads PT into TDN **after** UnitDamageTarget, then resets globals and writes HU/FU (56475–56479). Native handlers or nested callbacks can change PT before that read. The requested native amount, resulting HP loss, and returned/reported value must therefore remain distinct. The development helper exposes `pre_native_pt`, not a predicted S6N return. It assumes no intervening shared-state edits by display/threat calls; it does not simulate those calls, the dead-target guard, dodge, or callback execution.

`war3mapMisc.txt:15` sets DefenseArmor=0.01. Its seven DamageBonus rows each contain eight 1.00 values (43–48, 50); EtherealDamageBonus has seven (49). These are preserved literal configuration, not proof of the native armor formula, attack event timing, or full immunity/type behavior. The native engine must supply those observations. In particular, do not apply a guessed armor formula both to the original native attack and its category-1 redispatch.

## Resolved local registration order

M9O is invoked by `main` at 164707. Its eight LU registrations are ordered MUO→MVO, MLO→MMO, MYO→MZO, M1O→M2O, M3O→M4O, M5O→M6O, M7O→M8O, L7O→L8O (67742–67779). The last pair is the Warrior stance callback. The intervening MWO→MXO registration uses O7N, not a damage stage.

CHP's H003 branch checks FMD and executes J6L[120] only if it is false (81512–81527). That trigger's attached action is P7U (189174–189176). P7U sets FMD=true, installs block, and executes J6L slots in the order 335,336,337,338 (175743–175754):

| Execution order within P7U | Wrapper | Damage stage | Condition → action |
| --- | --- | --- | --- |
| Direct registration | P7U | LU | A0Q → AYQ (block) |
| Slot 335 | QOU | LU | CGQ → CHQ |
| Slot 336 | QJU | LU | B2Q → B3Q |
| Slot 337 | QCU | IU | A4Q → A5Q (Shield Slam reflection) |
| Slot 338 | QMU | LU | CCQ → CDQ |

Wrapper bindings are at 189189–189227; definitions and hook sites are preserved in the artifact. Thus this path adds four LU hooks in the stated relative order and one IU hook. With the stable equal-priority sorts already recovered, the local order is meaningful. This does not establish a total live order against every class, item or encounter callback, or prove which predicates pass on a hit. Named duplicate registration bodies must not be added as extra callbacks. TriggerExecute uses the attached action path here; the presence of the same function as a condition is not two executions in this traced call.

## Reproduction and remaining measurements

`tools/recover_native_damage.py` checks the target manifest and script fingerprint, records 22 reviewed function ranges/body hashes, selects the lexical hooks above, and preserves 15 Misc literals with line numbers. Its checked-in output is `data/source/v8e/native_damage.json`. The artifact is evidence, not an engine configuration with all missing defaults supplied.

`tools/damage_boundary.py` provides isolated source-operation studies. Tests cover the <1 filter, equality/overflow routing, shared protected snapshots, multiple pending replays, integer and absorb boundaries, category-8 bypass after its gate, and the 47.5→47 stance/block example. Python binary64 is not JASS precision. These tests do not need Warcraft or enter the Windows deliverable.

Original-runtime traces still need: event-time life/max and damage; FS/GS/HS before each entry and timer callback; every native max-life request/result; callback and nested-call order; OT/PT/BJN around UnitDamageTarget; actual before/after HP; HU/FU after return. Include full-health and near-lethal attacks, two hits before replay, an intervening non-attack hit, block/stance, Shield Slam, reflection and category-8 partial/full absorb. No armor/event behavior is marked verified until those observations exist.

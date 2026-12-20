# Campaign foundation — 0.9 development

The [P02 combat milestone](shared-combat-contract.md) adds two selectable Gnolls in the herb glade, routed actor movement, effects infrastructure and schema7 partial-clear/reward receipts. Rest and recovery save a new cycle before respawning. Internal boss entry can consume the earned character without training resources; public boss gameplay remains P05.

The [collection quest milestone](gathering-v8e.md) adds herb/egg pickups, partial deliveries, source level-gated rewards and cave access after accepting Proving Your Worth. Schema6 preserves earlier progress.

The [opening quest milestone](opening-quests-v8e.md) adds four playable quests, safe Tol'Calm and Vormur Temple areas, forest combat, a restored portal and a persistent journal. Schema5 preserves old progression and adds quest/area state. The original 0.5.0 foundation below describes the earlier growth rules; the single-area limitation is superseded by this milestone.

The user redirected development on 2026-12-07: build regular gameplay, not a separate practice mode. Finish **each boss on Normal, Legendary and Heartcore before moving to the next boss**. UVX and Champion follow that campaign work. The separate Broodmother menu entry is removed. Its encounter code supports internal training and earned-character adapters for later campaign integration; the training Warrior never enters campaign state.

## What the player can do now

Create a level-one Warrior in Tol'Calm on Normal. Speak with the Royal Guard and Elder, accept the Temple journey and deliveries, fight the forest Gnoll Fighter to earn levels, reach Vormur Temple, restore its portal and report back for rewards. J opens the journal; C assigns earned attributes. The existing Spider encounter remains at the cave approach.

This is an opening quest milestone, **not the complete campaign or a finished Broodmother progression loop**. Areas use compact placeholder terrain. [Talents and skills](warrior-build.md), [owned equipment and shops](equipment-economy.md), and [purchased supplies](supplies.md) are implemented. Growth ends at level10. Preparation pacing, remaining opening quests and the full cave/boss route are unfinished.

## Source inputs and explicit standalone choices

- The ten level floors are `0,30,115,228,369,538,735,961,1214,1495`, from the recovered EMA table in `data/source/v8e/progression.json`. We deliberately adopt this early table for standalone progression. EMA is a save-data lookup, **not a measured Warcraft native XP curve**. Levels9/10 use the next reviewed entries; nothing beyond10 is extrapolated. P03 is auditing the amount of ordinary combat needed.
- Spider uses recovered base XP3/gold2, level5. TWP supplies variation in [.8,1.2], the upper-clamped level factor `1+.18*min(3,5-hero_level)`, and truncation after adding .4999. Normal/solo uses OV1 and no party, account, event or bonus multipliers. At level1 and variation1, the award is5XP/2gold; at level8,1XP/2gold before the current XP cap. See `docs/progression-v8e.md` and `docs/slice-units-v8e.md`.
- Warrior automatic substats are `base + level*growth` for levels1–10, using recovered CWL inputs. Each additional level adds one to the three attribute accumulators, one armor and four allocatable points. Canonical recomputation combines these inputs with allocated substats once; it does not replay native callbacks or saved derived bonuses. The existing explicit armor/attribute conversion choices remain in effect.
- Level2 with no allocated points yields STR12/AGI4/INT2,250HP and8.78armor. Level1 remains238HP. There is no imported2600HP training loadout or blanket enemy nerf.
- Standalone level-up refills to the newly computed HP/mana maxima. Allocating a point preserves missing HP/mana while raising maxima; spending is blocked during combat and committed only after a successful save. These are explicit local resource rules, not claims about native event order.
- Rest currently restores resources and repopulates the current area's ordinary encounter. Recovery at camp retains earned XP, gold and allocated points. This is a temporary Normal death/recovery rule; it must not be copied into Heartcore or challenge modes. Final source-informed death penalties remain required before those difficulties are exposed.

## Persistence and failure behavior

Schema4 adds `progression: {xp,gold,spider_kills,allocated[9]}`. Level, remaining points and derived stats are rebuilt rather than stored. Validation rejects fractional/negative/nonfinite counters, XP above the implemented cap, wrong allocation lengths and overspending. Valid JSON counts are normalized to integers after validation.

Versions1–3 migrate by adding fresh progression. Prior identity/location/resources/defeated-enemy state and existing version3 difficulty are preserved; earlier practice kills do not produce retroactive XP. Reading does not rewrite files. New characters use Normal. Older non-Normal saves remain intact and Continue explicitly reports that their campaign difficulty is not available yet; it never silently changes their difficulty.

A kill event is produced once, and its XP/gold plus the dead enemy are saved together. Reopening the save cannot reward the same corpse. Rest starts a new encounter. Failed reward saves remain visible, preserve the old disk save and leave the earned in-memory state available to retry saving. Failed attribute saves spend nothing. Existing temporary-write verification, previous valid backup, future-schema protection and save-on-close behavior remain.

User-supplied [item and mechanics references](community-references.md) now support source cross-checking for quests, equipment and boss progression.

## Next implementation order

1. Complete the real opening quests, equipment/build progression, travel and encounter state needed for Broodmother on Normal. Connect the existing boss mechanics to that earned character and implement source-defined rewards/records. Check an actual character can complete the route and boss; do not substitute a training loadout for balance validation.
2. Complete that same boss and supporting progression on Legendary, then Heartcore, including death/revival and reward consequences.
3. Repeat for the next boss in the original progression order. Recover names/order from source as the next route is implemented; do not invent a boss list.
4. After the ordinary boss-by-boss campaign work, implement UVX, then Champion. Keep other requested modes in the later plan. A public practice mode is not required by the user.

`test_progression.gd` checks boundaries, source fixtures, actual combat to level2, persistent rewards, duplicate prevention, attribute spend/rebuild, save failures, legacy migration and invalid data. The ordinary combat/save/difficulty tests remain; the Broodmother fixture tests preserve work for campaign integration.

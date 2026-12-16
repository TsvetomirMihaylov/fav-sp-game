# Opening quests and route — 0.6.0

The exact English Version 8e extraction is the authority. `data/source/v8e/opening_quests.json` records map/script/table fingerprints, declaration lines, callback ranges and the n005 Gnoll Fighter SLK rows. Regenerate with `python3 tools/recover_opening_quests.py extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a data/source/v8e/opening_quests.json`.

## Quest contracts

BLO (59288–59313) sets minimum level, base XP `int(level*2.5)+35`, and gold `int((int(level*19.25)+41)/2)` for these early quests. DRO (59757–59815) checks hero level and prior claim, applies a 0.4 factor for automatic region claims, then XP adjustment `1+.18*(GetLevelScale(questLevel)-heroLevel)`, clamps XP nonnegative and truncates both awards after adding .4999. Normal GetLevelScale is the quest level here. Standalone uses no account/event/party bonus; current XP cap still applies.

| Quest | Level | Completion | XP / gold at required level |
|---|---:|---|---:|
| Village Elder | 1 | Accept from Royal Guard, visit Elder | 15 / 12 |
| Vormur Temple | 2 | Accept from Elder, reach temple | 16 / 16 |
| Restoring the Portal | 2 | Deliver Sealed Scroll, return to Tol'Calm Portal Master | 40 / 39 |
| First Class Mail | 2 | Deliver letter to Loric, return to his wife | 40 / 39 |

BWO unlocks portal/mail offers when the Temple quest is **accepted**, not when its reward is claimed. VBQ completes the Elder region quest and unlocks Temple; VEQ claims Temple on entry. VHQ restores the portal on scroll delivery and unlocks Proving Your Worth, before the return reward. VJQ explicitly directs the player back to Loric's wife. DQO grants the quest items on acceptance. The standalone quest journal represents custody of these two items; they are not equipment or tradeable inventory. Early temple arrival remains pending until level 2. Revisit the entrance or reenter after leveling to claim.

## Forest combat

n005 is Gnoll Fighter (T1P 95030–95032); U6P 95420–95425 registers base XP2/gold1 in zone1. Its SLK inputs are HP40, level1, armor11, speed275, melee range100, interval1.45, windup .3, damage dice4–5. The existing ordinary-unit scaling at one Normal solo hero gives HP57 and damage bonus1.856. Existing combat approximations remain: floating damage bonus, unmodified object attack interval, simplified aggro/leash, no native regeneration or unknown runtime callbacks. This is not a verified full native Gnoll simulation.

## Standalone route and persistence

Four compact screens connect Tol'Calm, Vormur Forest, Vormur Temple and the existing cave approach. Geometry, NPC placement, dialogue, explicit interaction buttons, safe travel outside combat, camp recovery and a single repeatable forest enemy are deliberate staging adaptations. This is **not** recovered Warcraft terrain or the full forest population. The cave retains the internal `prototype_camp` ID for old saves. Rest/retry repopulates only the current encounter; travel preserves each area's defeated enemy and hero resources/cooldown. New games start in safe Tol'Calm. Old games remain at their saved cave location and can return to town.

Schema5 adds four quest stages (unaccepted/active/delivered/claimed) and per-area defeated flags. Quest actions, rewards, travel and arrival completion commit as one validated save before changing live state. Reading schemas1–4 never rewrites them or grants retroactive quests; version4 XP, gold, allocations and encounter victory are retained. The existing unsupported-difficulty protections remain.

`test_campaign.gd` completes the opening loop with actual level-one combat, checks prerequisites, underlevel arrival, duplicate rewards after Continue, failed-save atomicity, travel during combat, persistent defeated enemies and version4 migration. The old combat shell tests explicitly use the cave fixture. Gear, talents, additional opening quests/enemies, the full cave and campaign Broodmother integration remain unfinished. Next boss order is still Broodmother Normal, Legendary, Heartcore, before moving on.

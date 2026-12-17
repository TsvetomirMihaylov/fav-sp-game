# Content coverage — P01 in progress

Updated2026-12-18. This is a working completion ledger for the [execution plan](COMPLETION_PLAN.md), not a claim of full source recovery. The target is a coherent standalone recreation of atmosphere, progression and challenging fights, not a1:1 engine port.

## Evidence and bounds

`data/source/v8e/content_inventory.json` reproducibly inventories **60 quest declarations** in BUO and **20 boss IDs** in GetBossName, with source lines, quest levels, giver symbols, callbacks, granted item IDs and literal offer-call sites. `tools/recover_content_inventory.py` verifies the exact map/script fingerprints and rejects skipped declaration syntax or unexpected ID sequences. Offer-call sites identify research leads; they do not prove prerequisites, because surrounding conditions and dynamic callbacks still matter.

The index is not exhaustive: source-side systems, tower encounters, named quest enemies and generated items may exist outside these two functions. Boss IDs are not travel order; `required_flag` is the source quest UI flag, not proof that a quest is essential to progression. Source titles are preserved, including untranslated text; final player-facing English will be reviewed separately.

All rows below are owned by Codex for implementation/evidence and user QA for real Windows/feel checks. Ordinary quest behavior is currently implemented only on Normal; Legendary/Heartcore applicability and reward/run rules are pending. “Complete” quest rows refer to their documented standalone slice, not the surrounding world or boss campaign.

## Detailed opening graph

Established from local source paths, with compact travel/layout adaptations:

```mermaid
flowchart TD
  Guard[Royal Guard: Village Elder] --> Elder[Visit Elder]
  Elder --> Temple[Accept Vormur Temple]
  Temple --> Portal[Accept Restoring the Portal]
  Temple --> Mail[Accept First Class Mail]
  Portal --> Deliver[Deliver Sealed Scroll at Vormur]
  Deliver --> Link[Portal restored; return reward available]
  Deliver --> Proving[Cleric: accept Proving Your Worth]
  Proving --> Cave[Cave mission/key and cave quest offers]
  Cave --> Eggs[Eggtastic: collect and deliver five eggs]
  Cave --> Infestation[Five-species Cave Infestation]
  Cave --> Others[Equipment / radiation / Krix quests]
  Cave --> Boss[Broodmother encounter]
  Boss --> Reward[Proving Your Worth reward and next progression]
```

BWO opens portal/mail offers on Temple acceptance; VHQ opens Proving on scroll delivery, before claiming the portal reward. B7O opens cave-side quests on Proving acceptance. These relationships do **not** make every cave side quest mandatory for the boss; distinguish preparation content from hard gates. Medicinal Purposes is initially offered at the temple and can support preparation independently. Source-backed named enemies such as Crizzy/Razzick/Krix require classification in the coverage pass; do not silently treat GetBossName as the only encounter list.

The current standalone implements the first four opening quests, herbs/eggs and acceptance of Proving. Boss entry/completion/rewards and other cave quests remain missing. Source collection requirements and reward-level gates are retained; geometry and item custody are adapted.

## First-boss preparation target

The user's guidance is to use boss-item required levels as approximate encounter levels and add roughly1 for Legendary/2 for Heartcore. The map's recovered Broodmother epic templates and Proving reward equipment require level8. Therefore use **level8/9/10 as provisional N/L/HC preparation anchors**, not hard boss-entry gates or proof of balance. Current level8 cap must be extended before Legendary/Heartcore progression. The map's GetLevelScale also distinguishes these difficulty offsets; unit XP/level inputs and the standalone leveling curve still need composition checks.

Do not equip a first-kill character with the boss's own drops or Proving completion reward. Derive a lawful preparation set from earlier enemies/vendors/quests, rank available Warrior talents at the relevant levels, and compare relevant stat/rarity choices. Resolve unclear numerical details as explicit standalone design decisions, then test actual earned builds. No requirement remains to reproduce the ambiguous generated-item indexing bug.

## Quest coverage

| ID | Source quest | Reward level | Normal implementation |
|---|---|---:|---|
|1|Village Elder|1|complete (0.6)|
|2|Vormur Temple|2|complete (0.6)|
|3|Restoring the Portal|2|complete (0.6)|
|4|The Gnoll Threat|3|not started|
|5|Save My Baby!|3|not started|
|6|First Class Mail|2|complete (0.6)|
|7|Wanted: Razzick|4|not started|
|8|Medicinal Purposes|3|complete (0.7)|
|9|Knock Knock|2|not started|
|10|My Expensive Equipment!|6|not started|
|11|Eggtastic|6|complete (0.7)|
|12|Proving Your Worth|8|partial: acceptance/key only|
|13|Tol'Calm Cave Infestation|7|not started|
|14|Radiation Poisoning|6|not started|
|15|Wanted: Krix|6|not started|
|16|Vormur Gardens|7|not started|
|17|Spirits Gone Wild|10|not started|
|18|The Vormur Corruption|12|not started|
|19|Books of Value|12|not started|
|20|Unexplained Evil|12|not started|
|21|The Betrayal|13|not started|
|22|Beyond Our Gates|13|not started|
|23|Naga? Here?!|15|not started|
|24|Infected Scorpions|15|not started|
|25|Infected Coyotes|15|not started|
|26|It's Centaur Season|16|not started|
|27|Missing Caravan|15|not started|
|28|Desert Oasis|15|not started|
|29|Centaur Lords|16|not started|
|30|They're Coming Right At Us!|16|not started|
|31|The Investigation|6|not started|
|32|Detoxification|7|not started|
|33|Put Them To Rest|11|not started|
|34|Save the Fallen|10|not started|
|35|The Valley of Trials|18|not started|
|36|Temple of Sanctity|18|not started|
|37|Corruption of the Tomb|21|not started|
|38|Our Beloved Father|27|not started|
|39|Shamanistic Magic|26|not started|
|40|Avnos: The Lord of Fire|25|not started|
|41|Karnos: The Lord of Frost|25|not started|
|42|And The Next Problem Is...|27|not started|
|43|Revenge|28|not started|
|44|Blood From a Stone|30|not started|
|45|Defeating the Guardians|30|not started|
|46|Savage Killers|30|not started|
|47|Traversing The Depths|31|not started|
|48|The Twins|39|not started|
|49|Treasure Hunt|31|not started|
|50|Training Grounds|3|not started|
|51|Burning Road|31|not started|
|52|西方和东方|34|not started|
|53|Dragons, Merchants, and Eggs|33|not started|
|54|The Lost Soul|34|not started|
|55|The Restless Soul|35|not started|
|56|Meat Wagon|33|not started|
|57|Opening The Path|37|not started|
|58|With Magic|45|not started|
|59|The East Road|42|not started|
|60|A Simple Task|45|not started|

## Boss coverage

No campaign boss is complete. For each applicable boss, Normal → Legendary → Heartcore must pass before starting the next one in the verified route. Mode applicability/classification and subsequent order remain under review.

| Source ID | Boss | Current campaign status |
|---|---|---|
|0|Broodmother|internal fixture only; N/L/HC campaign incomplete|
|1|Narith|not started|
|2|Sand Golem|not started|
|3|Lord Naztar|not started|
|4|Karrix|not started|
|5|Avnos|not started|
|6|Karnos|not started|
|7|Karavnos|not started|
|8|Muarki|not started|
|9|Vjaier|not started|
|10|Crueltis|not started|
|11|Tal'navi|not started|
|12|M'Karsa|not started|
|13|Ancient Hydra|not started|
|14|Ortakna|not started|
|15|Crypt Fiend|not started|
|16|Ghoul|not started|
|17|Zanatath|not started|
|18|The Twins|not started|
|19|Talus|not started|

## Remaining P01 work — in execution order

- [x] Inventory main quest declarations and boss-name dispatch with provenance.
- [x] Record known opening unlock graph and the user's preparation-level heuristic without inventing hard gates.
- [ ] Verify the first-boss reward/next-region transition, classify opening named quest encounters and mandatory vs optional prerequisites.
- [ ] Identify actual pre-boss Warrior talent availability/point grants and lawful equipment/consumable sources. Use explicit standalone loot design where needed.
- [ ] Recover the high-level story/side/tower/endgame progression graph, including content outside these60 quests/20 IDs. Record meaningful adaptations/consolidations.
- [ ] Verify selectable class mappings/forms and unlocks against the existing20-name object catalog.
- [ ] Finish mode eligibility/dependency and early XP/level-input inventory; identify what P02–P04 must implement, rather than exhaustively tracing unrelated internals.
- [ ] Review coverage for missing progression systems and close P01's acceptance checks.

Next concrete action: follow Proving completion/reward callbacks and the adjacent Narith/temple quest activation, then trace early Warrior talent-point grants and item acquisition. P02 remains unstarted until its first-boss dependency inputs are sufficient. Real Windows0.7 smoke testing can proceed independently using `qa-0.7.md`.

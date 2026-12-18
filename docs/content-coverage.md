# Content coverage — P01 planning inventory

Updated 2026-12-18. The initial P01 planning inventory is complete; gameplay remains incomplete. This is a working completion ledger for the [execution plan](COMPLETION_PLAN.md), not a claim of full source recovery. The target is a coherent standalone recreation of atmosphere, progression and challenging fights, not a1:1 engine port.

## Evidence and bounds

`data/source/v8e/content_inventory.json` reproducibly inventories **60 quest declarations** in BUO and **20 boss IDs** in GetBossName, with source lines, quest levels, giver symbols, callbacks, granted item IDs and literal offer-call sites. `tools/recover_content_inventory.py` verifies the exact map/script fingerprints and rejects skipped declaration syntax or unexpected ID sequences. Offer-call sites identify research leads; they do not prove prerequisites, because surrounding conditions and dynamic callbacks still matter.

The index is not exhaustive: source-side systems, tower encounters, named quest enemies and generated items may exist outside these two functions. Boss IDs are not travel order; `required_flag` is the source quest UI flag, not proof that a quest is essential to progression. Source titles are preserved, including untranslated text; final player-facing English will be reviewed separately.

A second reproducible catalog, `campaign_dependencies.json`, adds17 ordered story-challenge stages,19 story-counter milestones,20 class-selection entries (18 selectable),155 encounter templates (36 elite/quest,42 boss/variant,77 add/objective),28 region definitions (21 named),10 early Warrior talents and3 early supplies. It includes source hashes, reward overrides and unit inputs. `recover_campaign_dependencies.py` verifies source fingerprints and expected coverage. Region membership is not exit connectivity; templates are not separate boss counts.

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

The user's guidance is to use boss-item required levels as approximate encounter levels and add roughly1 for Legendary/2 for Heartcore. The map's recovered Broodmother epic templates and Proving reward equipment require level8. Therefore use **level8/9/10 as provisional N/L/HC preparation anchors**, not hard boss-entry gates or proof of balance. Current level8 cap must be extended before Legendary/Heartcore progression. The map's GetLevelScale also distinguishes these difficulty offsets; unit XP/level inputs are cataloged; their composition and the earned leveling budget are P03/P04 checks.

The reviewed [preparation contract](first-boss-preparation.md) specifies legal talent budgets, pre-boss tier0 acquisition, source shop supplies, the exact Warrior reward and the next-region boundary. Do not equip a first-kill character with the boss's own drops or Proving completion reward. Derive a lawful preparation set from earlier enemies/vendors/quests, rank available Warrior talents at the relevant levels, and compare relevant stat/rarity choices. Resolve unclear numerical details as explicit standalone design decisions, then test actual earned builds. No requirement remains to reproduce the ambiguous generated-item indexing bug.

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

## Reviewed route, branches and endgame

The17-stage **TXM story challenge**, in its required order, is:

Broodmother → Narith → Sand Golem → Lord Naztar → Karrix → **Karnos → Avnos** → Karavnos → Muarki → Vjaier → Crueltis → Tal'navi → M'Karsa → Ancient Hydra → Crypt Fiend → Ghoul → The Twins.

TXM requires the next stage and qualifying objective flag; out-of-order/nonqualifying kills fail that challenge. **This is not a mandatory three-difficulty travel gate or proof that ordinary players cannot explore branches.** It supplies the main development order for P07. The two elemental wings remain branches in ordinary exploration; their eventual encounter/travel implementation must preserve that distinction.

DOO advances a separate character story counter only when the old value matches. All19 call sites are in the catalog. The reviewed milestone graph is:

| Counter transition | Trigger / content | Source handler |
|---|---|---|
|0→1|Opening scroll/portal delivery|VHQ|
|1→2|Vormur Gardens arrival after Broodmother's next-quest offer|VZQ|
|2→3|Beyond Our Gates arrival after Narith|WAQ|
|3→4|Valley trials completion with Sand Golem defeated|XRQ|
|4→5|Corruption of the Tomb destination after Temple of Sanctity|ZFQ|
|5→6|Karavnos defeated|K1S|
|6→7|Muarki defeated|NZS|
|7→8|Tal'navi defeated|RVS|
|8→9|Traversing The Depths tablet delivery|FMR|
|9→10|Crypt Fiend defeated|B3T|
|10→11|Ghoul defeated|FJT|
|11→12|The Twins defeated|QAT|
|12→13|Labyrinth puzzle solved, onward to Emerith|U8Q|
|13→14|Parvin defeated|QJR|
|14→15|Villard defeated|RPR|
|15→16|Arkham defeated|SRR|
|16→17|Arthas defeated|TWR|
|17→18|Talus defeated|UYT|
|18→19|Ripper defeated|U7R|

These are progress milestones, not a complete list of keys or exit predicates. Some barriers additionally require VX: Parvin's and Arkham's callbacks explicitly distinguish qualification, while Villard opens Ommog access. P07 must trace each next region's local quest/key/puzzle conditions before implementing it; it must not replace them with a counter-only doorway.

| Coverage group | Dependencies / classification | Mode and solo work | Owner gate / status |
|---|---|---|---|
|Forest/cave named targets: Gnarlsnout, Watchman Harris, Crizzy, Haggart, Krix, Black Widow, Sludge Mutant, Razzick|J6A templates1–7/19; supporting quests/preparation; not invented main-boss prerequisites|N/L/HC encounter scaling and optional rewards; solo numbers tested|P04 ordinary preparation, remaining named side content P07; not implemented|
|Gardens corruption targets, centaur/naga lords, Valley of Trials|J6A8–18/20–26; quest and travel challenges leading to Sanctity/tomb|Keep objectives and combat; consolidate repeated scenery if useful|P07; not implemented|
|Main17-stage story|TXM sequence above; quest/travel prerequisites from60-quest ledger|Each boss N→L→HC; applicable VX retained; UVX later|P05/P06 then P07; fixture only for Broodmother|
|Muarki council, Vjaier elemental guardians, Crueltis harbingers, Twins Grak/Krit|J7A12–19/22–23/33–34 are encounter components; not extra main story IDs|Multi-actor mechanics and cleanup; explicit solo adaptations when needed|Parent boss gates in P07; not implemented|
|Ortakna and light/dark aspects|J7A27–29; outside TXM story challenge; retain branch encounter and associated items|Source help describes always-VX; exact entry/mode rules reviewed at its gate, no fabricated ordinary objective toggle|P07 branch, advanced variants P08/P10; not implemented|
|Zanatath|J7A32, GetBossName17; outside TXM sequence; retain side/endgame branch|Entry/key/teleport conditions reviewed before its gate; no silent exclusion|P07/P10; not implemented|
|Emerith, east road and Ommog|Post-Twins labyrinth → Parvin → Villard → Arkham → Arthas → Talus → Ripper, progress13–19|Ordinary N/L/HC first; Nightmare and Empowered Tower later; preserve qualified barrier conditions|P07, P08/P10; not implemented|
|Other elites/objectives and adds|All36 J6A and77 J8A entries cataloged, including Big Stone, Orc Catapult, Mystic Locke, Pandaren Adu|Review under owning quest/region; do not count summoned variants as new bosses|P07 region gates; not implemented|
|Regions/exits|28 region definitions plus opening graph; Gardens is not pre-Broodmother vendor access|Standalone connected layouts; collision, readable exits, persistent unlocks|P04 then P07; six compact areas currently|

The index retains distinct forms/adds so they cannot silently vanish, without promising155 standalone encounters. Later local key/skill/loot recovery is bounded work in each implementation gate, not a reason to postpone the opening indefinitely.

## Classes and forms

The selection table BFD54801–54820 maps18 selectable classes: Arcanist, Warrior, Cleric, Pyromancer, Hydromancer, Chronowarper, Phantom Stalker, Chaotic Knight, Shadowblade, Ranger, Barbarian, Paladin, Druid, Medicaster, Venomancer, Aeromancer, Earthquaker, Shadow Shaman.

CUP82029 rejects selection IDs≥19. Necromancer19 and Fighter20 are hidden placeholders (54821–54822), **not selectable original classes in this exact build**. They remain in the catalog as unavailable; they are not silently counted as finished or as two more classes to invent. WQM groups Druid H00E with H00O/H00P/H034, Chaotic Knight H00J with H045, and Chronowarper H044 with H054. These are forms, not extra classes. Transformation unlock mechanics are part of P11's class implementation audit. No source account/lobby restrictions become standalone unlock requirements. P11 covers all18 actual selectable classes after Warrior campaign/modes; only Warrior is partially implemented.

## Modes and progression systems

The existing fingerprinted `difficulties.json` and [mode ledger](difficulties.md) remain the authoritative source inventory. The dependency assignments are now explicit:

| System | Required inputs | Planned gate / current status |
|---|---|---|
|Normal / Legendary / Heartcore|Earned character, travel, encounter, loot, run/death policy|P05/P06 then each P07 boss; only Normal ordinary slices working|
|VX|Per-boss objectives and reward eligibility|Same boss gates; only internal Broodmother predicate working|
|Nightmare / UVX|Complete ordinary campaign and additional boss objective logic|P08; unimplemented|
|Champion|Selected boss, prescribed level/build/equipment, independent records; may support VX|P09; unimplemented|
|Empowered Heartcore2–6|Heartcore, World Level eligibility, scoped damage/rewards; UV is not UVX|P10; unimplemented|
|Task VX|Non-Champion Heartcore, ordered TXM kills, restricted travel and persistent failure|P10; unimplemented|
|Pioneer|World Level0, progress-dependent level limits, no Champion/UV option|P10; unimplemented|
|Empowered Tower|Nightmare/Ommog, World Level≥7 loading eligibility (CUP82040); contextual scaling|P10; unimplemented|
|Victorious General|Fresh Legendary character, own balance/restrictions, Twins VX completion|P10; unimplemented|
|Hero Test|Isolated build/equipment sandbox, no campaign rewards|P10; unimplemented|
|World Level / ascension, achievements, boss soul shards, relics, bounties, late item upgrades|Story/challenge completion and owning vendor/quest; separate persistent currencies/records|Cataloged as required later progression families; P07 ordinary introductions, P10 advanced paths; unimplemented|
|Inventory/equipment, purchases/sales, consumables, storage|Owned item IDs, gold, requirements, nonstacking derived stats and save transactions|P03 initial economy; extend source-supported crafting/upgrades at P07/P10; unimplemented|
|Exploration, puzzle/key/teleport progression|Owning region graph and quest flags; Task VX travel restrictions separate|P04/P07; opening only|

Public Practice remains removed by the user. Hero Test and internal fixtures must never share reward state with a campaign character. Mode combinations are checked from source, not a free cross-product of switches. Heartcore death policy and character continuity across difficulties remain deliberate P04/P06 decisions; no guessed penalty is shipped now.

## P01 acceptance and implementation handoff

- [x] Inventory60 quest declarations,20 boss-name IDs and the known opening graph.
- [x] Verify Broodmother reward/next-region boundary and classify early named targets as optional standalone preparation.
- [x] Establish actual early Warrior talent gates/budgets, pre-boss equipment policy and source shop consumables; [preparation contract](first-boss-preparation.md).
- [x] Recover separate story-challenge and progress-counter sequences; inventory side/tower encounters, regions and variants beyond the original index.
- [x] Verify18 selectable classes, hidden placeholders and grouped forms.
- [x] Connect existing mode evidence and XP/level inputs to implementation gates.
- [x] Track later progression families and explicitly bound further source recovery to the gate that consumes it.

**P01 is complete at planning/inventory depth.** Exact later exit predicates, encounter formulas, loot sets, class transformation conditions and advanced economy numbers remain implementation tasks, not recovered facts. No boss, class or mode is marked gameplay-complete by this milestone. The first-boss inputs are sufficient to start **P02 shared contracts**, followed by P03's legal build/economy and P04's earned approach. Real Windows0.7 QA remains independent in `qa-0.7.md`.

# Broodmother rewards — recovered source paths

Updated 2026-12-04. Map SHA-256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. References below are lines in this map's `war3map.j`. These are source findings, not original-runtime observations.

## Death dispatch and reward eligibility

L6O registers hostile-player death events with L4O (67451–67454). L4O records the dying unit's coordinates in A1/B1 and dispatches a boss's K8H trigger (67407–67443). Broodmother's template has K9H=true (97122–97129); WKR assigns that template to GQE, puts WAR on HHE, and connects HHE to K8H (132245, 132249, 132284). WAR snapshots A1/B1 into local x/y before creating rewards. This connects the reward code to the actual death event.

HLE starts true (4915) and resets true after a wipe (132193). WKR attaches V8R to HIE, then assigns HIE as the J8A[3] egg template's K6H death callback (132262, 132282). An ordinary egg death reaches L4O → RKM(1) → K1L[1] → O0U → T0P → K6H → V8R, which sets HLE=false. Dispatch evidence: 26866–26870, 175262–175265, 189045–189047, 94974–95002, 132056–132058.

The phase-2 wrapper CXV creates eggs from J8A[3] (182275). Phase 3 consumes survivors with L5O (182321); L5O sets Y0 before KillUnit, and L4O consumes that flag without dispatching the ordinary death callback (67424–67426, 67444–67449). Thus **ordinary egg deaths invalidate HLE; the scripted consumption path suppresses that callback**. Native death-event ordering and reentrancy still need observation.

WAR grants named epic rewards below Nightmare only when HLE remains true (132117–132125). On Nightmare it requires HME: at death, HME is assigned `HOE > 1 and HLE` (132103–132107). CXV increments HOE on phase-2 entry (182260); the relevant add leaving the arena on Nightmare sets HOE=-1 (132162–132165). Do not simplify HME to a permanent “two cycles completed” achievement: the counter can be changed afterward.

## Named epic pool

The reproducible artifact is [broodmother_epics.json](../data/source/v8e/broodmother_epics.json). `tools/recover_broodmother_rewards.py` checks the extraction manifest/script fingerprint and reads the initial VIM definitions. It is intentionally limited to this four-item pool, retaining stat IDs, rawcodes, and source locations. It does not interpret arbitrary JASS or reconstruct the ordinary generated-item pool.

VHM defines OD[1]=4 (28570); VIM fills BBL[1*50+1..4] at 28681–28722. Names/descriptions are JE[12..19] at 37277–37284. All four have required level 8, rarity ID 4, and price field 232. Their **base template contributions**, before item quality or attribute-derived effects, are:

| Pool slot | Item / rawcode | Contributions |
| --- | --- | --- |
| 1 | Broodmother's Web / I04K | Mana 14, AP 9, spell power 7, mana regeneration 0.25, intelligence 6 |
| 2 | Broodmother's Mandible / I04L | Block chance 3.88, armor 10, strength 6, HP 14 |
| 3 | Vormur Archmage Signet / I04M | Mana 14, spell power 10, mana regeneration 0.25 |
| 4 | Vormur Fighter Signet / I04N | HP 16, AP 12, agility 6 |

KUM → HEL/BGU stores the template fields; K4M adds stats directly (24495–24543); KUM dispatch and field mapping are at 24482–24494, 170301–170326, and 187675–187676. In the used stat subset: 0=strength, 1=agility, 2=intelligence, 4=armor, 6=HP, 8=mana, 9=AP, 10=spell power, 12=mana regeneration, 19=block chance. TJO's setters provide the stat-to-runtime connection (71814–71853). RJG is checked against hero level on equip (73097, 73125).

WAR calls SLM(0,0,WDR,WER), selecting the epic pool at SRM=1. Outside General Mode, each requested epic independently draws `GetRandomInt(1,4)` into U (27219–27240). Sorting afterward groups duplicates for display; it does not reroll them. Under a uniform native integer draw, each slot has 1/4 conditional probability **per epic roll**, not per boss kill.

STM(1) creates every selected U entry through K7M → HDL/BIU → CreateItem (27313–27319, 24586–24592, 170380–170391, 187679–187680). The first ten VIM allocations keep A8 and template IDs aligned: A8 begins at 1, QUG at 0, and K6M increments once per template (883, 7293, 24544–24584). Consequently the B8 indirection in STM resolves this early pool. Do not assume that identity for the later generated pools, where A8 is reassigned/capped.

## Number of epic rolls

CalculateBossEpicDrops supplies an intermediate budget (45964–45985), using live BTD rather than IDE's pull-time snapshot:

| BVD | Initial budget |
| --- | --- |
| 1 | 0.18 + 0.02*BTD |
| 2 | 1 + 0.1*BTD |
| 3 | 1 + 0.5*BTD; multiply by 0.5 + 0.5*czLevel when UV is true |
| 4 | 1.5 + 0.5*BTD |

Then multiply by Z8M, add GetTotalLuckBonus, and add 2*BVD if both Pioneer conditions hold. Z8M sums account-tier bonuses across slots 0..6: 0.1 for BFL≥6, another 0.05 for ≥11, another 0.05 for ≥13, plus baseline 1 (41219–41244). Luck also sums across all seven slots: QJ, aAccountLuck, and 35 for the specified equipped item; divide by 3000/600/250/750 for BVD 1/2/3/4 (41246–41268). These loops do not independently test whether each slot is active.

RYO draws one real roll, optionally multiplies the budget by 1.25 for boss buff KJD, then returns `R2I(budget) + (roll < fractional_part ? 1 : 0) + HK` and resets HK (70686–70710). Its separate boss-19 adjustment does not apply to Broodmother. WAR then adds AQN(0): BVD when CDL[0] is true, otherwise zero (132095, 41602–41611). Clearing the HLE/HME gate can still prevent these precomputed rolls from being dropped.

Example with BTD=1, no account/luck/Pioneer/buff/extra modifiers and CDL[0]=false: the Normal budget is 0.2. Under a uniform real draw, eligible kills have a 20% chance of one epic, and the Mandible's unconditional chance is 5% per eligible kill. The strict comparison is `<`: an exact roll of 0.2 does not award it. Legendary has budget 1.1; Heart has 1.5; Nightmare has 2 before its eligibility gate. These are mathematical probabilities under stated assumptions, not sampled Warcraft rates.

General Mode is a different branch: RYO returns OD[1]*GetGeneralMultiplier; SLM fills the pool exhaustively that many times rather than sampling. SWM assigns QRG=6 to created items in General Mode; UV otherwise uses SVM's quality roll (27359–27395). A later AQN increment to WDR can exceed the locally filled SOM count in SLM's General branch; do not claim that combination is resolved. Nightmare uses STM directly, including its relic path. Relic identity and special/global extra-roll sources remain outside this recovered subset.

## Ordinary drops remain a separate unresolved path

Below Nightmare, WAR loops inclusively from 0 through F5N(IDE), so attempts equal `BVD + 2 + R2I(0.35*IDE)` (44349–44353, 132110–132116). Normal with IDE=1 attempts three drops; Legendary with IDE=3 attempts five. Nightmare skips this loop.

Each attempt draws category c=3 or 4, then evaluates:

```text
B8[MNL(MYL(C8L[1*5+c]) + GetRandomInt(0,M5L(C8L[1*5+c])) - 1)]
```

KBM initializes list count to zero and allocates its flat region; XHO appends at `base+count`, then increments count (24273–24325, 76385–76398). For a populated count n, the read therefore spans offsets **-1 through n-1**, including the cell before the list. This is not a conventional uniform draw of n valid entries. The read also uses B8 around a stored template ID; later initialization changes A8 (76546, XIO at 76400–76405). Reconstruct the actual flat storage and ID mapping before assigning ordinary item names/probabilities. Do not silently change the lower draw bound to 1 or remove the B8 lookup.

## Candidate slice reward and equip effects

Use the **Mandible** as the first source-defined reward to exercise equipment and a defensive build. This is a slice selection, not a change to the original random pool or a guaranteed drop.

New item instances start QRG=0 (24593–24611). J4N initializes `SK[q]=1+0.02778*q` for q=0..50 (46861–46866); TJO multiplies contributions by signed SK on equip/unequip (71809–71812). Rarity ID 4 and quality QRG are separate values. A normal STM-created Mandible therefore starts with factor 1, whereas SWM's General item uses factor 1.16668.

For a Warrior at quality 0, the Mandible's strength also contributes 4.8 AP and 0.15 raw block through TJO (71888–71907), on top of its direct 3.88 raw block. The combined raw block increment is 4.03; exposed block then follows the soft threshold, not an unconditional +4.03 displayed points. Talent refresh can replace an additional strength-based AP contribution. Native attribute rounding, derived HP, equip eligibility and refresh interactions still prevent this from being a complete final-character-stat calculation.

The numerical suite checks budget/order arithmetic, inclusive ordinary attempt counts, strict rounding boundaries, quality factors and the critical-power threshold. It does not validate native RNG, item pickup, multiplayer ownership or Windows execution.

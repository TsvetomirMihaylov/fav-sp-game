# Warrior preparation and the first campaign loop

Reviewed 2026-12-18 for P01; consumed by P02–P06 in [the completion plan](COMPLETION_PLAN.md). This specifies implementation inputs and deliberate standalone choices. It does **not** claim the builds are playable or balanced yet.

Evidence is reproducible with `tools/recover_campaign_dependencies.py`; its output is `data/source/v8e/campaign_dependencies.json`. Script references below are to the exact 8e map identified in that file. Object/shop evidence comes from fingerprint-checked `Units/HumanUnitFunc.txt`, `Units/ItemFunc.txt` and `Units/ItemData.slk`.

## Opening dependency and reward boundaries

The existing opening route establishes Village Elder → Vormur Temple acceptance → portal/mail offers → sealed-scroll delivery → Proving Your Worth offer → cave mission acceptance/key. Medicinal Purposes, Eggtastic and the other forest/cave work provide preparation; their completion is not an extra boss-entry prerequisite.

Crizzy, Razzick and Krix are named quest encounters (J6A templates3,19,5), distinct from Broodmother's main-boss record. Quest dialogue describes them as bounties or assistance on the journey. B7O opens cave-side quests on Proving acceptance, rather than requiring their kills first. **Standalone choice:** retain these as optional preparation encounters; preserve the Broodmother-first main-boss development order. P04 implements the ordinary approach, exploration/collection and repeatable enemy groups first. Named side encounters remain tracked for P07 if they are unnecessary for a viable opening. Do not count unimplemented bounties toward the earned preparation budget.

Broodmother's death handler WAR132065 completes quest12 and offers quest16, Vormur Gardens. These are separate from claiming the quest reward. B6O → HWO → HVO resolves Warrior H003 to **class reward index2**, and H0O63733 maps that to **C9L[5], Vormur Storm Shield**, required level8. VIM28665–28669 defines it. The similarly named Vormur Battle Shield is C9L[2], selected by a different class. Neither is pre-first-kill equipment.

Gardens arrival VZQ113686 claims quest16 and advances the story counter0-based stage1. InitGardensQuests opens barriers and creates four corruption targets. Later Narith death AAS completes The Betrayal21 and offers Beyond Our Gates22; WAQ arrival advances stage2. P05 must save boss victory, quest completion, next-region offer, loot ownership and completion records together. Claiming the class reward is a separate idempotent transaction. Full inventory sends it to a persistent pending-reward bag, a deliberate replacement for dropping it at the hero's feet.

## Legal early talents

CIP81841–81843 gives a new character one point; CNP81893–81900 grants one at every even level, with later extra grants starting at45. The ordinary first-character budget is therefore five points at8/9 and six at10. World/account bonuses are excluded. The current automatically learned Shield Slam consumes the first point when talents are introduced; migration must not grant an extra point.

| Talent | Slot | Level | Maximum rank | Constraint |
|---|---:|---:|---:|---|
|Shield Slam|0|1|1|None|
|Charge|1|1|1|None|
|Intimidating Bellow|2|1|1|None|
|Aggressive Stance|6|2|1|Excludes Defensive Stance|
|Defensive Stance|8|2|1|Excludes Aggressive Stance|
|Improved Shield Slam|3|4|3|Shield Slam at maximum|
|Whirlslash|7|4|1|None|
|Mitigation|17|6|2|Defensive Stance at maximum|
|Improved Charge|4|8|1|Charge at maximum|
|Battle Veteran|20|8|3|None|

MPN supplies the table; A6U170129–170138 enforces level, points, maximum prerequisite rank and stance exclusion. Battle Orders12 and Heroic Shout18 are unavailable at the provisional first-boss anchors8/9/10. No build may quietly depend on them.

Two lawful five-point candidates for evaluation, **not two demonstrated viable builds**:

- Defensive: Shield Slam1, Defensive Stance1, Mitigation2, Bellow1. Spend at levels1,2,4,6,8 in that order except Bellow at4 and the two Mitigation ranks at6/8. This retains block and reduces enemy attack damage.
- Aggressive: Shield Slam1, Aggressive Stance1, Improved Shield Slam3. Spend at1,2,4,6,8. This trades all blocking for offense and stronger boss Slam hits.

Whirlslash can replace the final Mitigation rank or third Improved Slam rank for an add-focused alternative. Charge and Battle Veteran remain real available choices. At10 the extra point can improve the selected plan. Test these tradeoffs; do not make every skill free to force a win.

Mitigation's actual H9O64158–64164 contribution is6 block points per rank. Battle Veteran adds0.1 × rank × strength to AP; Aggressive adds hero level in that AP path. Both stances supply the documented5% damage reduction; Aggressive disables blocking. P03 follow-up confirms H9O also removes3×hero-level max HP below30; the implementation includes this tradeoff. Improved Slam increases damage against Broodmother by16% per rank. Rank3 has stance-specific temporary effects, not a generic AP buff; use the lifecycle evidence in [warrior-v8e.md](warrior-v8e.md). The P03 audit and solo adaptations are recorded in [warrior-build.md](warrior-build.md), including the user-confirmed removal of threat/taunts from pure solo. Native object rank-clamping and shared-global quirks are replaced with explicit ranks and per-cast state.

## Equipment and purchases

The generated equipment initializers have required-level tiers1,8,16,24. V6O's heavy armor uses Bronze/Iron/Steel/Mithril. XJO computes base armor by truncating `base + coefficient × required_level`; prefix/suffix stat IDs0–10 are also truncated. The complete inherited-array generator is not needed to define a safe standalone catalog.

ZLO78511–78563 stocks Tol'Calm equipment vendor PMC/n00L from **tier0** categories, including heavy armor. Its tier1 vendor OXC/n04R is explicitly labeled **Vormur Gardens** in HumanUnitFunc. Consequently the existence of level8 Iron equipment does **not** prove it can be bought before Broodmother.

**Standalone acquisition policy for P03:** a deterministic selection of tier0 equipment at Tol'Calm, using reviewed source templates/affixes and prices; ordinary forest/cave enemies can drop tier0 alternatives. Use explicit item IDs and source pools, no out-of-range generated indexes. Keep tier1 vendor equipment behind Gardens unless a separately reviewed earlier drop source justifies an item. Repeatable pre-boss income and a guaranteed purchasable baseline prevent rare-drop luck from becoming a progression lock. Do not require epic gear or award boss loot ahead of time.

A checked example is Striker's Bronze Chainmail — Guardian: required level1, armor5, AP2, max health8; source-derived template price `int((1×5.75+20)×1.45×(1+.1+.1)) = 44`. This is a template example, not a promise of source shop RNG or final sale price. Its Iron version is level8, armor8/AP4/health12, template price114, and is excluded from the initial vendor set. P03 must recover/curate the other relevant slots, class restrictions and price/quality modifiers before choosing the full benchmark loadout. Treat the Warrior's existing visual shield as part of the class until an equippable shield is earned; do not attach an invented reward's stats to it.

| Supply | Early shop evidence | Source cost | Effect evidence |
|---|---|---:|---|
|Small health potion|Tol'Calm merchant n00K sells I0HA, usable counterpart I03V|15 gold|Tooltip125 HP,15s cooldown|
|Small mana potion|Same merchant sells I0HE, counterpart I03U|22 gold|Tooltip65 MP,24s cooldown|
|Elixir of Spirit|Tol'Calm elixir merchant n02J sells I0H4, counterpart I05A|60 gold|Tooltip2 +2% max mana every3s,600s duration; one active elixir|

These are object/shop/tooltip facts; P03 closes effect/consumption dispatch before shipping them. Both potion objects use the **same AIhe cooldown group**. Planned standalone rule: one shared potion timer, set to the used potion's cooldown; elixirs replace the existing elixir and preserve their remaining duration through saving. Purchases, stack depletion and cooldowns are transactional. Save/reload/rest must not replenish purchases or reset an active potion lock. Free fixture potions never enter the campaign.

## Leveling and readiness

Use8/9/10 as Normal/Legendary/Heartcore preparation anchors per the user's guidance, without level gates. Early unit defaults, explicit XP/gold overrides and difficulty formulas are separate inputs: Broodmother U0P specifies60XP/50gold before TYP/TWP adjustments; the map's unit level is not its recommended player level. The catalog retains unit levels and overrides without flattening them into final rewards.

The current standalone level1–8 XP floors `[0,30,115,228,369,538,735,961]` remain an explicit adaptation based on EMA. P03 extends the curve through10 and budgets real opening quest/enemy XP and purchase costs. Four allocated substat points per level remain separate from talents. An earned-route test must start from a fresh character, buy/loot all equipment and supplies, record kills and repeat farming, and end with enough resources to attempt the boss. Balance may adjust the curve, enemy population or source-inspired equipment while preserving visible progression; it must not insert hidden training multipliers.

## Consumers and stopping boundary

P01 establishes the legal choices, reward/travel boundaries and acquisition policy. It does not need every later item or native cooldown quirk. Remaining executable effect/gear details are bounded implementation work in P03, followed by an earned route in P04 and actual boss attempts in P05/P06.

P02 now has concrete required interfaces: canonical character inputs; composed stats; actor IDs and target ownership; physical damage/block/dodge/crit and timed effects; shared potion cooldown group; multi-target attacks/adds; persistent encounter transactions. Keep fixture2600HP/180AP entirely outside those inputs. The first migration must leave existing Normal combat and schema6 saves working before adding new public gameplay.

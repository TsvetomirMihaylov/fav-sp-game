# Equipment and early economy — P03 active

The development build now has owned item instances, equip/swap/unequip, a Tol'Calm outfitter, purchases/sales, ordinary enemy drops and a persistent overflow reserve. Owned [consumable stacks and potion/elixir use](supplies.md) are implemented. An [earned preparation audit](preparation-ledger.md) now records acquisition and legal alternatives, but pacing/readiness remains unfinished. This is a functional acquisition contract, not proof that the full pre-Broodmother economy is balanced.

## Source-backed curated catalog

The exact8e script is identified in `first-boss-preparation.md`. V6O74129–74246 defines seven Bronze heavy-armor slots, required level1: Full Helm, Pauldron, Chainmail, Gauntlets, Plated Belt, Leg Plates and Greaves. Each truncates to armor5 at level1; Striker's adds2AP and Guardian adds8HP. Slot price multipliers are1.2/1.1/1.45/1.05/.95/1.3/1.0; the reviewed prefix/suffix add.1/.1. XJO76406+ computes `int((level*5.75+20)*slot_multiplier*(1+prefix_cost+suffix_cost))`. Chainmail therefore costs44 gold in the curated shop.

V8O74289+ supplies the Bronze Long Sword (level1, base weapon damage2), Defensive prefix armor3/cost.2 and Killer suffix AP5/cost.25. We offer a Striker's/Killer sword (7AP,2 weapon damage,38gold) and Defensive/Killer sword (5AP,3armor,2 weapon damage,41gold). Weapon damage adds to the basic strike; it is not also counted as AP.

WDO/WEO74540–74682 supply Worn Ring/Amulet, level1 and price multiplier1.2. The curated Powerful/Killer ring gives3STR/8AP for41gold; the Powerful/Jackal amulet gives7STR/20HP for46gold. The affix values and cost increments come from those initializers. TMO71983+ permits Warrior mail, swords and accessories; I7/K7 at76324+ supplies slot/type names. Offhand and soul slots exist but this catalog grants no shield or soul item; the existing visible shield is the class baseline.

**Standalone acquisition policy:** manually select these explicit template/affix combinations instead of reproducing inherited arrays and out-of-range generator indices. This is not a claim that the original shop randomly produced every listed combination. The Tol'Calm shop offers unlimited quality0 stock at the formula-derived template prices. Tier1 Iron/Polished gear stays behind the reviewed Gardens boundary. Broodmother drops and Proving's Vormur Storm Shield are absent, so they cannot appear early.

Quality follows the source SK46864 multiplier `1 + .02778*quality`. The current standalone drop pool uses grades0,3,6; native attributes/HP/MP truncate each item's scaled contribution, while other ratings remain fractional. The UI shows the grade and actual bonuses. These are quality grades, not invented epic/legendary rarity claims. Strength from equipment enters native-attribute-derived AP/HP/block and Battle Veteran once, followed by direct item bonuses and stance adjustments.

## Ownership, transactions and persistence

Schema9 adds `progression.inventory`: monotonically increasing instance IDs, owned item definitions/grades, equipped slot-to-instance IDs and pending instances. Definitions, prices and derived bonuses are not serialized into player ownership. Validation checks known definitions, legal grade, unique IDs, owned equipment, slot/type/level requirements and bounds. JSON numbers are validated before normalization; schema1–8 migration grants no gear and preserves earlier progression/encounters/talents/cooldowns as applicable.

The32-instance bag includes equipped gear. Buying requires proximity to the outfitter, enough gold and bag space. Equipping automatically replaces that slot's prior item but keeps both instances owned. Unequipping reverses bonuses. All build changes preserve missing resources; changes that would kill the hero from reducing maxima are rejected until rest. Repeated equip/load/respec cannot stack or heal. Selling requires proximity and an unequipped item, removes that instance and pays half its quality-adjusted purchase price (standalone resale rule). A repeated sale cannot pay twice. Purchase/equip/unequip/sale commits before replacing live state; failures leave money, gear and stats unchanged.

Ordinary enemies have an explicit standalone20% equipment-drop chance. Choose uniformly among the curated tier0 catalog, then grade0/3/6 with probabilities50%/35%/15%. These rates are balance inputs, not recovered map probabilities. A separate seeded loot RNG leaves hit and XP/gold streams independent. Loot ownership is part of the existing area/cycle/actor kill receipt transaction; duplicate or stale events cannot reroll it.

When the bag is full, drops enter a64-instance reserve shown in inventory. Collecting transfers the same instance into a free bag slot. If both bag and reserve are full, the drop converts at its visible resale value, saved with the kill; this finite-overflow rule is a standalone adaptation. Purchases never silently spill into reserve. Active combat/effects still block saving; pending kill rewards stay together in memory and process loss before commit rolls back to the prior disk record.

I opens inventory; the outfitter is in northern Tol'Calm. The panels list ownership, slots, actual bonuses, equipped status, buy/sell prices and reserve collection. The level-one catalog provides a guaranteed baseline; better grades are optional drops. Storage beyond the overflow reserve is not required for this early slice.

## Verification and remaining P03 work

`test_equipment.gd` begins with a fresh Warrior, completes the Elder quest and35 real ordinary fights, then buys/equips a chainmail and sword using earned gold. That sequence proves legal acquisition and transactional behavior; **it is not the final preparation pacing target**. It also checks duplicate kill loot, failed purchase/unequip, ownership/slot/quality validation, JSON round-trip, canonical equipment-plus-talent composition, no-healing swaps, Continue, sales, full bag/reserve and migration. Rendered shop/inventory panels are inspected.

The [earned ledger](preparation-ledger.md) records real route acquisition, purchases/reserves and legal talent comparisons. Still required: replace the excessive repeated fights with an acceptable progression budget and demonstrate relevant build viability. P04 expands the real opening population/quests; P05 validates the equipped character against the public Normal boss. Do not equate this shop or a fixture loadout with those completed gates.

# Warrior dependencies — source reconstruction

Updated 2026-12-03. Map SHA-256: `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. All line references are to its `war3map.j`. This extends [initial mechanics](mechanics-v8e.md), distinguishes executable source paths from tooltips, and supplies arithmetic studies for the future Windows game. It is not a complete class port or runtime validation.

## Identity and update paths

Warrior is H003 / decimal 1211117619. CHP at 81512–81528 assigns class index XVG=1 and attribute group B4=1, registers the hero's spell-effect events, and dispatches J6L[120] when FMD is false. The registered callback P7U (175743–175754; binding 189174–189176) sets FMD, installs the Warrior block hook, and dispatches further ability-hook registration.

Talent recalculation follows R5O (70752–70793) → QUM(14, unit) → J9L[14] → I9U → H9O. Ability recalculation follows R7O (70794–70844) → RCM(16, unit, player) → KSL[16] → I8U → H8O. QUM and RCM are argument-through-globals dispatch wrappers at 26722–26725 and 26817–26821. Bindings are at 188424–188429. Their shared argument globals matter if a callback reenters another dispatcher.

The talent-spend callback A6U (170116–170271) calls R5O and then R7O after a successful purchase. Equipment changes through TJO (71804–71912) also invoke talent and ability recalculation. This establishes concrete refresh paths; it is not an exhaustive audit of every stat writer, buff, loading path, or level-up event.

## Relevant talent definitions and gates

MPN (49730–49904) builds the Warrior talent table and is called as MPN(1) at 52711. MNN maps field 3 to maximum rank and field 5 to required level (49720–49729); MHN sets a prerequisite slot. The purchase callback requires that prerequisite's **maximum rank**, not merely one point (170120–170131). It also checks available points, minimum level, ascension constraints, and mutual exclusions before incrementing a rank (170209–170212).

| Slot | Source name | Max rank | Required level | Prerequisite |
| --- | --- | --- | --- | --- |
| 0 | Shield Slam | 1 | 1 | None |
| 3 | Improved Shield Slam | 3 | 4 | Slot 0 at max rank |
| 6 | Aggressive Stance | 1 | 2 | Excludes slot 8 |
| 8 | Defensive Stance | 1 | 2 | Excludes slot 6 |
| 20 | Battle Veteran | 3 | 8 | None |
| 21 | Shield Spike | 2 | 22 | Slot 3 at max rank |
| 26 | Indomitable | 3 | 40 | Slot 4 (Improved Charge) at max rank |

Names come from KE assignments at 38237–38276 and 38970–38971; table fields come from MPN. Warrior stance exclusion is enforced in A6U at 170133–170141, not just displayed in a tooltip.

A6U also increments the associated native ability level for CQG-marked talents after a point is spent (170255–170256). MPN marks Improved Shield Slam this way (49786). Because the object declares two levels while the talent allows three points, actual native clamping and rank availability require runtime confirmation. Do not equate talent rank directly with an arbitrary object rank or delete the source's extra fields.

## Attack power contributions

**Attribute baseline:** S5O (71489–71566) samples native strength and agility with bonuses, then for B4=1 assigns `AP = 0.8*strength + 0.4*agility` (71520–71521). Warrior's group assignment is verified above. This is one recalculation path, not the complete final AP formula.

**Talent contribution:** H9O (64188–64198) removes its previous JXG contribution, computes `0.1 * BattleVeteranRank * GetHeroStr(unit,true)`, adds the hero's level if Aggressive Stance is learned, then adds and tracks the replacement contribution. Repeating an unchanged refresh must not accumulate this bonus. Even with Battle Veteran rank zero, Aggressive Stance adds the level term in this path.

**Equipment contribution:** TJO uses a signed multiplier `TSM = (+1 on equip, -1 on unequip) * SK[item_quality]`. It adds direct R8G item AP (71838) and, for B4=1, `TSM*(0.8*RWG + 0.4*RXG)` from item strength/agility (71888–71890), alongside other stat updates. The item quality table, item effects, integer/native attribute handling, and refresh order remain necessary for a complete equipment model. Do not count these contributions twice when reconstructing total AP from already-bonused native attributes.

**Other updates:** R8O/R9O (70845–70873) add AP for explicit strength/agility changes. Numerous class/buff/card and item-effect paths also call VEN/VFN. VEN is the only non-initialization direct HeroAttackPower writer found (57233–57246). It sets AP and refreshes the hybrid calculation through U4N; it does not itself call H8O. Complete snapshot/recalculation timing remains open.

Arithmetic examples: strength=100 and agility=50 give attribute AP=100. With level=20, Battle Veteran=3 adds 30 without Aggressive Stance or 50 with it. These are isolated contributions; summing them into a final character value is only valid after accounting for the actual update path and equipment/buffs.

## Shield Slam registration, targeting, and timing

H6C binds A3Q/A2Q at 164967–164969 and is registered for Warrior spell-effect events at 81518. This closes the cast-event path to the previously documented `(20+1.6*AP)*(1+0.15*ShieldSpikeRank)` expression. A2Q adds `1+0.16*ImprovedShieldSlamRank` when FGN is true.

FGN's ambient GetFilterUnit hero check remains an anomaly, but the Broodmother target is now resolved independently of that check: her J7A[1] template sets K9H=true at 97122–97126. WKR sets FJA[BroodmotherUserData]=J7A[1] at 132245. Therefore the K9H arm of FGN is true for the initialized encounter boss. Shield Slam takes the bonus-damage branch and its on-add callback does not call LDO to disable that boss. This does not generalize every FGN target to a boss.

Target buff FND is registered at 164965 with callback IDs 339/340/341. The actual registered bodies are P9U/QAU/QBU (175771–175795), bound at 189180–189188. The registration supplies interval=0 and periodic=false. ECO stores these in K5G/K6G (60215–60226); FFO applies them to LSG (60578–60618); E6O invokes the periodic callback only when LSG is true (60499–60518). UnitApplyBuff → KUL[1] → H9U → FFO is registered at 188319–188321.

Consequently the default FND timer **does not schedule QAU periodic damage**, even though QAU contains a damage expression and P9U can store 2× Shield Slam damage in MJG. Do not invent a periodic damage effect from the callback's name alone. An external dispatch or mutation would require separate evidence. Natural expiry calls the on-end path, which disables LDO only when FGN is false. LDO itself includes immunity/resistance branches (66740–66819), so nominal buff duration is not proof of actual control duration.

Self buff FOD uses callback 342/P8U. It conditionally sets armor from an item, MXG=1 under Defensive Stance at Improved Shield Slam rank≥3, or MBG=100 under Aggressive Stance. Those generic buff fields still need full effect-hook tracing.

Indomitable rank≥2 enables the double-cast path. FPD[0..6] starts true (164970–164976). A2Q toggles it false on the first enabled cast and schedules A1Q after 0.001 seconds, then true on the second cast without a reset. A1Q subtracts 5 mana and removes/re-adds A01M at its prior level. This is a timed ability reset, not a fully modeled charge system. Whether it resets cooldown and how it interacts with the native 10-mana cost require Windows Warcraft observation. FQD is a shared global, so simultaneous casts are an additional timing dependency.

## Defensive stance, block, and soft thresholds

L7O/L8O (67456–67461) apply S3N(0.05) when the damage target is a Warrior with either stance. They are in the LU stage through M9O (67776–67778), before the preliminary reduction is consumed.

P7U installs A0Q/AYQ in LU. A0Q requires attacker owner DU=11, target type Warrior, and damage category 1. AYQ (101759–101770) rolls against G5G/100 and requires Aggressive Stance to be absent. Its default block fraction is 0.5, overridden by the FWD buff's M0G value. On success it adds threat based on WT and calls S3N(block_fraction).

Both reductions therefore combine in ST. With the default 50% block and 5% stance reduction, ST=0.525: 100 damage becomes 47.5 before later modifiers, truncation, and native armor. This does not establish final HP loss or cover every source of damage.

V2N (57453–57468) maintains an uncapped HBG accumulator and exposes G5G through URN when above its threshold. Default threshold is 70; Warrior Indomitable rank≥3 changes it to 80. URN (57091–57104) gives:

- Above 70: `70 + 30*(raw-70)/(raw+28)`.
- Above 80: `80 + 20*(raw-80)/(raw+32)`.

These are diminishing-return thresholds, **not hard caps**. A raw value of 100 gives 77.03125 or approximately 83.030303 respectively. V4N uses the 70 branch for attack crit chance. Setter bookkeeping uses the difference from the current exposed value to update the hidden accumulator, so a sequence of updates must preserve both values rather than repeatedly applying URN to an already-diminished result.

Shield Slam's explicit reflection condition A4Q reads talents via XS[DU], the attacker's player, while checking the FOD buff on MT, the target (101873–101875). Its action reverses source and target through UnitDamageUnit in IU. This ownership mismatch and nested global damage state require investigation; do not silently substitute BU or assume it proves all FOD reflection is broken, because generic buff-effect hooks remain separate.

## Numerical studies and remaining work

`tools/reference_math.py` implements only isolated, source-backed arithmetic: scaling, random bounds, Shield Slam, AP contributions, diminishing returns, reduction stacking, and the S6N arithmetic block. Thirty-five manually calculated fixtures are in `tests/fixtures/source_math_v8e.json`; an additional test covers replacement of the prior talent AP contribution.

The studies use Python binary64 and do not claim JASS float precision, RNG sequences, native armor, event semantics, cooldown behavior, or a full character simulation. They are developer-only verification tools and will not be a prerequisite for installing the Windows game.

Next resolve native armor/attack interaction, complete generic buff effects and damage reentrancy, close the stat initialization/load paths, and obtain runtime traces for the flagged scheduling/ownership issues. The Windows build pipeline should be established with the first runnable combat prototype; full game implementation remains separate from these arithmetic studies.

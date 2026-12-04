# Warrior initialization and the Broodmother approach

Source: English Version 8e, map SHA-256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. JASS references below refer to that extraction's `raw/war3map.j`. These are source findings, not measurements from Warcraft. [slice_units.json](../data/source/v8e/slice_units.json) preserves selected original SLK rows, field-level line references, CWL literals and rectangles, with file fingerprints.

## Warrior object records

H003 is the Warrior. Its UnitBalance row (23904–23936) declares STR=4, AGI=2, INT=1, primary STR, HP=175, HP regeneration=0.25, maximum mana=105, initial mana=750, mana regeneration=0.75, speed=300 and collision=32. The initial/max mana mismatch is preserved. `level=5` is an object-table field, not evidence that a selected hero starts at level 5. `STRplus`, `AGIplus`, `INTplus` and `def` are absent from this row; missing native defaults are not replaced with zero.

UnitWeapons (23693–23729) declares a melee attack with range=125, cooldown=2, one four-sided die plus 1, damage point=0.55 and backswing=0.85. This gives a raw dice basis of 2–5, before primary-attribute bonuses, script modifiers and interception. Acquisition range is 300. Cast point and backswing are both 0.25. UnitData specifies foot movement and turn rate 0.5. UnitAbilities lists `A02S,A0LN,AInv,A01M,A09W,A01W,A01Z,A01U,A00H`.

The source's native attribute coefficients in war3mapMisc.txt include STR HP=3, STR attack=1, INT mana=1, AGI defense=0.22, AGI attack speed=0.01 and base AGI defense=1. STR/INT native regeneration bonuses are zero. These coexist with script changes; adding all coefficients to a final snapshot without tracing the initialization order would double-count some effects.

## CWL automatic growth and fractional attributes

NCO maps H003 to A7D=14 (3750, 67840–67841). S8O stores base values at `CWL[heroType*200+100+offset]` and growth at `CWL[heroType*200+offset]` (71625–71647). S9O's Warrior calls are at 71663–71664. Order and dispatch are established by STO (70995–71028).

| Source key | Base | Growth per effective level | New hero count |
|---|---:|---:|---:|
| sStr | 10 | 1 | 11 |
| sCon | 9 | 2 | 11 |
| sEnd | 9 | 2 | 11 |
| sDex | 1 | 0 | 1 |
| sRef | 2 | 0 | 2 |
| sInt | 1 | 0 | 1 |
| sWis | 1 | 0 | 1 |
| sSpi | 2 | 0 | 2 |
| sDur | 1 | 0 | 1 |

S5O's new-character branch stores **base + growth**, then applies the substats in order through SJO…SRO (71489–71566). These nine substats are distinct from the three native attributes. SZO's reset target is `base + SYO(level)*growth`; SYO returns level through 50, `2*level-50` through 70, and `3*level-120` afterward (71323–71389). At level 80, automatic sStr/sCon/sEnd counts are 130/249/249. Allocation, account, ascension, equipment and buff contributions are separate.

S7O (71567–71624) grants 4/8/12 unspent points and adds 1/2/3 to each native-attribute fraction accumulator at levels ≤50 / 51–70 / >70. It applies the CWL growth vector one/two/three times. In the higher-level branches, extra STO calls occur before the explicit SBO call; each STO substat application can itself call SBO. Preserve this order when implementing stateful recalculation. SZO's unspent-point reset additionally includes conditional account and ascension terms; its total is not simply `(level-1)*4`.

Each applied substat amount `w` changes the following state before SBO converts fractions. Fraction columns refer to HTG/HUG/HVG. Values in the last column are requested additions to their respective setters, not necessarily final exposed values after soft thresholds.

| Function / key | STR fraction | AGI fraction | INT fraction | Other contributions per w |
|---|---:|---:|---:|---|
| SJO / sStr | .15 | 0 | 0 | Warrior AP .775 |
| SKO / sCon | .15 | 0 | 0 | Max HP 3 |
| SLO / sEnd | .20 | 0 | 0 | Armor .35; block .125 |
| SMO / sDex | 0 | .15 | 0 | Warrior AP .5 |
| SNO / sRef | 0 | .30 | 0 | Attack critical power .3; dodge .1 |
| SOO / sInt | 0 | 0 | .05 | Attack/spell crit chance .09 each; attack/spell critical power .3 each |
| SPO / sWis | 0 | 0 | .15 | Spell power .7 |
| SQO / sSpi | .20 | .20 | .20 | HP regen .015; mana regen .005; max mana 1 |
| SRO / sDur | .30 | 0 | .15 | G6G resistance accumulator .05; armor .35; HP regen .07 |

Sources: SJO…SRO 70906–70988. R4O clears Warrior spell power (70742–70751), including at the end of S5O and SZO. Thus the spell-power contributions above do not establish persistent Warrior spell power.

SBO (70880–70905) computes `whole=R2I(fraction+0.001)`, applies that integer through R8O/R9O/SAO, and retains `fraction-whole`. **R2I truncates toward zero**, not toward negative infinity. Input 0.999 produces whole=1 and remainder=-0.001; input -1 produces whole=0 and remainder=-1. Negative removal/reset updates must not be implemented using floor or symmetric rounding. Python studies use binary64; exact JASS float boundaries still require runtime comparison.

With zero initial fraction accumulators, the new-character substat sequence contributes six STR, one AGI and zero INT, leaving fractions .20/.15/.75. These are isolated contributions, not a final character snapshot. R8O adds Warrior AP .8, block .025 and HP regen .02 per applied STR; R9O adds AP .4, attack crit .022 and dodge .015 per AGI; SAO adds spell power .5, spell crit .045 and mana regen .005 per INT (70845–70879). Native attribute changes may independently change HP, mana, defense, attack damage and speed.

S5O's reload branch depends on preexisting state and CXL. A further anomaly at 71561–71563 takes HSG, clears it with WJN, then calls **SRO**, although SZO clears HSG through SSO. New-character HSG is zero, but reload behavior must be checked before translating this into a general initializer. Do not silently substitute SSO.

## Ordinary Spider and spawn region 2

The selected approach enemy is n00C (decimal 1848651843), called Spider by T7P's quest callback (95083–95116). U6P registers it as template index 5 in region 2, base XP=3 and gold=2, with T7P as its death callback (95440–95450). These are reward inputs, not final awards; see [progression](progression-v8e.md). UYP sets the template respawn flag LCH=true (95387–95394).

The SLK source declares level=5, HP=75, HP regeneration=.5, mana=50, mana regeneration=1, defense=13, defense upgrade=2, defense type `large`, speed=275 and collision=34 (UnitBalance 24161–24192). UnitWeapons (23932–23960) declares acquisition=600, range=100, cooldown=1.4, one three-sided die plus 7, damage point=.5 and backswing=.3. The raw dice basis is 8–10. UnitAbilities contains `_`; it is not evidence that initialization never adds an ability.

Region 2's template range is 5…9: n00C, n00B, n00A, n00D, n01W (95440–95479). IWP draws a template uniformly from that range and IQP draws one of 11 spawn rectangles uniformly (88099–88175, 88290–88302). It creates the unit for Player(11), registers it in FMA[2], and applies K8N with regular type BL=0. **FNA[2]=12, but IWP loops from i=0 while i≤FNA, producing 13 initial units**, unless the configured count is zero. It does not place 13 Spiders specifically.

Initial movement orders use rectangle centers. IVP issues order ID `$D0016` immediately via a timer and every 15 seconds for region 2; region 9 uses 35 seconds. Order ID semantics and actual pathing have not been runtime-tested. I0P schedules zone cleanup after 15 seconds without heroes; IXP checks the zone is still empty before dispatching RFM(4) over the group (88176–88208). Reentry can repopulate through IWP. Cleanup must not be treated as an ordinary rewarded kill without tracing RFM.

TIP's respawn path (94541–94566) also draws from the regional pool and rectangles, rather than guaranteeing the same type. Initial IWP stores `FJA[unit]=templateIndex`; TIP instead stores `FJA[unit]=J9A[templateIndex]`. This indirection difference is unresolved and must not be silently normalized.

The two eastern spawn rectangles nearest the entrance are:

| Name | Bounds (minX, minY, maxX, maxY) | Center |
|---|---|---|
| NBB | 20928, 1888, 21216, 2144 | 21072, 2016 |
| NAB | 21664, 3232, 21952, 3488 | 21808, 3360 |
| MKA, Broodmother entrance | 22464, 2656, 22656, 2848 | 22560, 2752 |
| MBA, inside entry | 22848, 2656, 23040, 2848 | 22944, 2752 |

Rect assignments: NAB/NBB at 163562–163563; MKA/MBA at 162576/162567. NBB→NAB→MKA is a geometric candidate for the slice approach, **not a verified walkable route**. The preserved arena rectangle MAA and all 11 region spawn rectangles support later terrain/pathing checks.

## Normal-region scaling boundary

K8N's non-advanced branch applies when zone<9 (48361–48440). For Normal difficulty BVD=1, regular type BL, let `scale=BSD + (0.3 if BTD==1 else 0.5)`. BSD and BTD are separate counters; LGN recomputes BSD from qualifying player slots plus EGD (48501–48511). Do not substitute a single count everywhere.

- Requested max HP = `currentMaxHP * scale * .985 + unitLevel * 6.25`.
- Attack-speed accumulator increment = `scale * .4 * 1.35 + unitLevel * .4`.
- Damage accumulator increment = `scale * .7 * 1.6 + unitLevel * .4`.

BL coefficients come from LHN (48514–48516). MAM/MBM resolve through GLL/GML→CBU/CCU to GPG/WWN; MDM/MEM through GIL/GJL→CEU/CFU to GOG/WSN (25195–25219, 170596–170615, 187740–187748). WWN and WSN retain real accumulator values, then R2I their values for binary ability updates (58027 onward, 57861 onward). Those are **bonus accumulators**, not total attack speed or the native dice damage.

For Spider with current max HP=75, level=5, BSD=BTD=1: requested HP=127.2875, attack-speed bonus addition=2.702, damage bonus addition=3.456. L8M→GRL→B7U→WZN truncates the HP request to 127 before applying native abilities (25185–25189, 170580–170583, 187732, 58151–58195). This assumes the ordinary positive-HP path without prior negative HHG debt. Native ability effects, current-life changes, attack cadence and final damage still require verification. Higher difficulties use additional branches and are outside this narrow numerical study.

## Remaining slice dependencies

The selected enemy, literal stats, automatic substat growth, regional placement and Normal scaling inputs are now source-backed. Remaining work includes native attribute defaults and hero loading, attack interception/armor, spawn bookkeeping and cleanup dispatch, terrain/pathing, boss aggro/reset helpers, and the original-runtime anomalies already tracked in the mechanics and reward documents. A Windows export/installer still requires the runnable combat prototype and clean-Windows validation.

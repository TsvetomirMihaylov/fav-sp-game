# Progression and hero refresh — 8e

Updated 2026-12-04. Map SHA-256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. All references are to its `war3map.j`. These source paths do not establish native Warcraft XP thresholds or event timing.

## Separate XP representations

UGM adds the award to QB, caps QB only above 90,749, and calls native AddHeroXP with the **original award** (28127–28133). A negative award is not clamped in UGM. With QB=90,740 and award=19, QB becomes 90,749 while the native call receives 19. With QB=10 and award=-20, QB becomes -10 and the native call receives -20. Native clamping/level changes are outside that expression.

GC is initialized and reset to zero (75, 28196); no nonzero assignment was found. New QB entries start at -GC (28203). Thus the examined source does not resolve the ten-point discrepancy through a constant offset. Display/save consumers use QB+GC (56054, 83301, 83332, 85664).

The literal EMA table is preserved in [progression.json](../data/source/v8e/progression.json), with all 81 entries and source fingerprint. Its intended use is a save-data lookup, not a proven replacement for the engine's progression curve. EJP (83035–83047) and GZP (85559–85571) both:

1. Return level 1 for XP below 0 or above 90,759.
2. Return level 80 exactly at 90,759.
3. Otherwise scan from index 2 until XP < EMA[index], then return index-1.

Save/load consumers include 83301, 83629, 85667 and 86509. Preserve the literal irregularities: EMA[15]=3321, EMA[16]=3370, EMA[17]=4247. For these functions, 90,749 maps to level 79; 90,759 maps to 80; 90,760 maps back to 1. This is not a recommendation to implement that behavior as a new standalone design, nor proof that native Warcraft uses those same transitions.

**The source also samples a native table.** At startup it creates a hero, loops i=1..80, stores `C9D[i]=GetHeroXP(u)`, then advances it with `SetHeroLevel(u,NDO(u)+1,false)` (97854–97869). C9D's numerical results depend on the engine and are not literal values recoverable from this loop. This is the table used as a level floor in the examined death-penalty path (82471–82476).

Before that penalty, the code compares QB+GC to GetHeroXP. On mismatch it sets QB=0 and returns (82467–82469). Loading also has a path that calls AddHeroXP directly while CKD is true (87836, 87886); do not assume every native XP change passes through UGM or that loading equals repeated ordinary level-up events.

## Kill and Broodmother XP award paths

Normal enemy deaths reach TWP; Broodmother's WAR calls TYP(J7A[1],GQE,HLE) only if CDL[0] is false (132096–132098). The boss template calls U0P with 60 and 50 (97125), which stores base XP K5H=60 and base gold K4H=50 (95395–95398).

Both TWP (94804–94865) and TYP (94890–94973) draw **one shared** RWM in [0.8,1.2] before looping player slots 0..6. Eligible recipients need a nonnull, NAO-valid hero within JHA=2000 of the death coordinates (1241, 94819–94820, 94904–94905). Each eligible hero gets a separately calculated award; these functions do not divide base XP by the number of nearby heroes.

For each recipient, the base XP stage is:

```text
delta = min(3, GetLevelScale(enemy_level) - hero_level)
level_factor = 1 + 0.18*delta
bonus = max(-1, G7G/100)
XP = max(0, R2I(base_XP * OV * RWM * level_factor * (1+bonus) + 0.4999))
```

The upper delta clamp is 3; no lower delta clamp is present. R2I plus 0.4999 is the source operation, not a general language round-to-nearest function. Gold has its own bonus G8G and no level_factor in the initial calculation.

GetLevelScale is a mode-dependent helper (12087–12118), not just enemy level: BVD 2/3/4 adds 1/2/3, a later condition subtracts one, General Mode replaces the result with tiered offsets, then Pioneer overrides with level-2 or Champion with 1. UV (Empowered Heartcore) and bChampionMode are distinct flags. Ordinary difficulty setup assigns OV=1/1.25/1.4/1.8; Champion setup assigns OV=0 (59077–59174). Do not combine named mode flags because they share BVD=3.

TYP adds HLE-dependent XP only when initial XP>0, using `R2I((20+TZP+0.33*enemy_level)*RWM*(1+bonus)+0.4999)`; TZP is zero for Broodmother (94896, 94918–94922). It also adds bonus gold. Later stages include each recipient's double-award roll, event/account multipliers, a party-level penalty from TXP, and mode/level restrictions. TXP considers all nonnull heroes in slots 0..6 and clamps its accumulated penalty to 0.5 (94866–94889); it does not repeat the proximity check.

Both routines replace XP≥500 with a new **random integer from 450 through 550** (94845–94847, 94947–94949). This is not a hard cap at 500. TYP then applies General/Pioneer and specific-boss restrictions before UGM. Complete values for YTM, HEN, event/account flags and all loading paths remain dependencies; do not present the base expression as a complete final award.

## Hero initialization and registered level-up behavior

CJP starts CIP on a repeating 0.001-second timer (81862–81869). CIP advances through stages (81810–81861): allocates per-hero ability state; registers events; invokes CHP for class registration; creates inventory and talents; calls S5O; then refreshes talents with R5O and abilities with R7O. For the new-hero branch it supplies one initial talent point at 81841–81843. The boolean XWG selects initialization/load branches; its full producer graph remains open.

S5O consumes the one-time CXL guard (71499–71503). It samples native attributes, initializes baseline AP/chances and critical power, reapplies stored substats through the corresponding helpers, resets HWG, and invokes R4O (71489–71566). It is not safe to rerun this as an arbitrary “recalculate all stats” operation. Baseline attack critical power is 20 (71532), making the isolated default critical multiplier 1.2 before later stats and wrapper conditions.

D1P registers A8A for hero-level events, condition DXP, action CNP (82852, 82862, 82876). DXP suppresses the event when CKD is true (82830–82832). CNP applies its work only when the event hero equals DWD[player] (81877–81926). It first fills life and mana to their current maxima, then adds armor and talent points, updates substats, and refreshes talent/ability calculations. Do not promise full HP/mana after every subsequent stat increase; the refill occurs first.

Per processed level-up event:

| New level | Armor increment | Talent points |
| --- | --- | --- |
| 2..44 | 1 | 1 on even levels, 0 on odd levels |
| 45..49 | 1 | 1 every level |
| 50 | 1 | 3 |
| 51..70 | 5 | 1 every level |
| 71..80 | 25 | 1 every level |

Source: 81886–81901. CFP's initialization armor formula is l through 50, 5*l-200 through 70, and 25*l-1600 thereafter (81499–81506); CIP adds it at 81857.

CNP calls S7O, whose substat grants change at levels 51 and 71 and whose CWL/STO application repeats accordingly (71567–71624). S7O already calls R5O/R7O, and CNP calls them again afterward (81915–81917). The previously recovered replacement bookkeeping in H9O matters here: refreshing twice must not accumulate the old talent AP contribution.

## Remaining validation

Capture native C9D and actual GetHeroXP/GetHeroLevel alongside QB during awards, negative death penalties, save/load, and level 79→80. Test EMA irregular boundaries around 15/16/17 as well as the cap. Record how many level events a multi-level award emits and when CKD suppresses them. Recover Warrior CWL defaults, full substat application and native attribute growth before claiming complete level-derived stats.

The Python checks cover source arithmetic and 16 saved-level boundaries. They intentionally distinguish the save lookup from the unmeasured native level curve. The Windows game remains a future implementation of the resolved slice, with explicit treatment of these unresolved behaviors.

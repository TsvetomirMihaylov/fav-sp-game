# Initial mechanical findings — English Version 8e

Status: **partial source specification**, 2026-12-02. All JASS locations refer to `war3map.j` in map SHA-256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. Line numbers are one-based. These records establish local expressions/control flow; they do not imply that every caller, native dependency, or game mode has been resolved. No runtime measurements have been made.

Follow-up analysis (2026-12-03): [Warrior dependency records](warrior-v8e.md) resolve talent names/gates, AP contributions, class dispatch, Broodmother's FGN branch, default buff scheduling, and block diminishing returns. The [damage callback inventory](damage-hooks-v8e.md) covers registration sites and ordering constraints. These follow-up records supersede the corresponding open questions below without implying full runtime fidelity.

## DMG-01 — difficulty and party scaling

**Verified source:** `BMN`, lines 42398–42436. Input `d` is an ability-supplied damage value; this helper does not scale every damage event automatically. `BVD` selects difficulty, `bChampionMode` overrides its non-Normal multiplier, and `BTD`/`BSD` supply separate party-state inputs.

| Input interval | Normal BVD=1 | Legendary BVD=2 | Heartcore BVD=3 | Nightmare BVD=4 | Champion override |
| --- | --- | --- | --- | --- | --- |
| d ≤ 200 | 1 | 1.35 | 1.50 | 1.65 | 1.55 |
| 200 < d ≤ 400 | 1 | 1.28 | 1.41 | 1.54 | 1.46 |
| d > 400 | 1 | 1.22 | 1.39 | 1.56 | 1.44 |

After that multiplier, if `BTD != 1`, multiply by `0.9 + 0.07*BSD`. Finally multiply by **0.8**, including Normal. Champion's override is inside the `BVD != 1` branch. Do not smooth the discontinuities at 200 and 400.

Difficulty names and setup: lines 59077–59176, with IE labels at 39585–39587 and 39994. Empowered Heartcore has BVD=3 plus UV; Champion has BVD=3 plus bChampionMode. Difficulty alone is therefore insufficient to identify mode behavior.

`AVN` (41629–41641) counts eligible active human slots into BTD, stores nTruePlayerCount, then adds EGD. `LGN` (48498–48512) computes BSD using a different predicate before adding EGD. Other writers exist. **Do not assume BTD=BSD or replace either with the number of AI companions.** EGD and update timing remain dependencies.

Arithmetic comparison examples (real-number expectations before RNG/mitigation, not bit-exact JASS fixtures):

| d | BVD | Champion | BTD | BSD | BMN output |
| --- | --- | --- | --- | --- | --- |
| 20 | 1 | false | 1 | 1 | 16 |
| 100 | 2 | false | 1 | 1 | 108 |
| 200 | 2 | false | 1 | 1 | 216 |
| 201 | 2 | false | 1 | 1 | 205.824 |
| 400 | 4 | false | 1 | 1 | 492.8 |
| 401 | 4 | false | 1 | 1 | 500.448 |
| 100 | 3 | true | 3 | 3 | 137.64 |

## DMG-02 — damage variation and critical wrapper

**Verified source:** `BNN` (42453–42460), boolean-to-integer helper YNM (40387–40392).

For input d, choose spread `s = 0.045` for d≤125, `0.03` for 125<d≤600, otherwise `0.01`. Draw `GetRandomReal(d*(1-s), d*(1+s))`, then clamp the result to at least 1. There is no integer rounding in this helper. Examples: d=100 gives bounds 95.5–104.5; d=200 gives 194–206; d=1000 gives 990–1010. Endpoint distribution and floating-point behavior remain engine dependencies.

`MEO` (67519–67536), used by the examined boss abilities, first handles type-8 bypass and spell-dodge buffs, then passes BNN's output into RBM. `UnitDamageUnit` (67537–67568), used by Shield Slam, applies BNN, optional critical logic, and then RBM. Their behavior is not interchangeable.

Critical chance selection: SZN (56284–56301) draws 0–100, checks NT, consumes the forced-next-crit flag where applicable, then selects hybrid/spell/attack chance by class and damage category. The chance comparison is `<=`, not `<`. UnitDamageUnit has separate forced/prevented buff branches and target exclusions. Its multiplier is `max(1, 1 + selected_critical_power/100)`; it sets XT and VT. Source arrays and special class paths still need full stat provenance. There is no universal hard-coded 2× crit.

## DMG-03 — core damage processing

**Verified source:** RBM (26807–26816) dispatches KQL; KQL[1] binds HVU (188280–188282), which calls S6N (172962–172965). S6N is at 56327–56480.

The damage categories in named predicates (56266–56283) are: attack 1; spell 2/3/4; physical 1/5/6/7; AoE 3/6; DoT 4/7; pure 8. Category flags are custom and are distinct from native attacktype/damagetype arguments.

Processing outline:

1. Invoke IU callbacks; for eligible player targets, attacks can dodge and return zero.
2. Save non-attack target life, then invoke LU callbacks.
3. Apply preliminary reduction: `p = PT - PT*ST`.
4. For spell categories, fold `M0M(target)/100` into RT through DecreaseDamageMultiplicative.
5. Compute `bonus = p*QT + TT`; `reduction = (p+bonus)*RT + UT`; assign `PT = p + bonus - reduction`.
6. Invoke OU callbacks, then handle full absorb YT or subtract ZT.
7. Convert PT using `R2I`; only enter the native damage branch when this integer is ≥1. Bookkeeping and threat calls occur around this branch.
8. For pure category 8, the native call uses saved BJN rather than the post-callback/absorb integer PT. Otherwise choose DAMAGE_TYPE_NORMAL only when S9N is true and category is not attack; remaining cases use DAMAGE_TYPE_UNIVERSAL.
9. Reset global damage state through SSN and store/return the computed TDN. This is not automatically measured target HP loss.

Accumulator operations: RT combines reduction as `RT + (1-RT)*r`, clamped only above 1 (56305–56310). ST uses the same combination/clamp (56311–56316). QT combines amplification as `QT + r + QT*r` (56502–56504). Two reductions of 20% and 30% yield 44%; two amplifications of 20% and 30% yield 56%. The source does not add reduction percentages directly.

**Open dependencies:** all callback priorities and side effects; AU/NT/FB flags; reentrant damage and shared globals; resistance stat formation; native armor/attacktype interactions; native event order. In particular, OU callbacks run after step 5: an RT change there cannot be assumed to reapply mitigation in the same event. Native attack interception QHN (54360–54381) restores/intercepts life before redispatch, so an isolated S6N port is insufficient.

The [native damage follow-up](native-damage-v8e.md) resolves QHN's immediate/deferred branches, QFN's shared health snapshot reads, the category-8 integer gate, and local Warrior registration order. Native event timing, armor effects, actual HP loss, and shared-state changes during native dispatch remain unmeasured. The isolated dispatch study exposes the pre-native PT value, not a predicted S6N return.

## ABILITY-01 — Warrior Shield Slam

**Verified source:** Warrior object H003; ability A01M (decimal 1093677389). Ability object starts at byte 176875 in `war3map.w3a`; H8O (64061–64130) calculates values, A2Q (101830–101869) handles casting, A3Q (101870–101872) checks the ability ID.

Let AP be the current `HeroAttackPower` value for the unit, and `t21` and `t3` be the relevant S8G talent entries at offsets 21 and 3. H8O stores:

- Base damage: `(20 + 1.6*AP) * (1 + 0.15*t21)`.
- Conditional bonus coefficient: `0.16*t3`.
- If t3>0, base stun duration parameter: `1.99 + 0.01*level`.

A2Q reads the stored damage. When FGN(target) is true it multiplies damage by `1 + stored_bonus`. It passes damage to `UnitDamageUnit` as category **5**, native ATTACK_TYPE_NORMAL, native-normal-damage flag true. The cast can apply a target buff with duration `stored_stun + 2*t6`, self buffs depending on equipment/talents, and a double-cast reset path. The FGN predicate and complete buff/stance interactions remain to be resolved before assigning a semantic label to that condition.

Example with AP=50 and t21=2: stored damage is 130. With t3=1 and the FGN branch true, it is 150.8 before variation, critical logic, mitigation, and native armor. These examples validate expression interpretation only.

FGN (44230–44236) checks `IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO)` before consulting `K9H/J9A/FJA`, `LAH`, and `LGH` for the supplied unit. The hero check uses the ambient filter unit, not argument u. Do not simplify this predicate to “target is a boss” or “target is a hero”; classifier meanings and filter-context behavior remain open. H8O is reached through I8U (173232–173235), registered at KSL[16] (188424–188426); update callers still need tracing.

Explicit object fields for levels 1 and 2: cooldown acdn=3.5 seconds, mana cost amcs=10, range aran=140; declared alev=2. These are baseline object fields, not guaranteed final runtime costs/cooldowns. The alternate-cast callback A1Q subtracts 5 mana and removes/re-adds the ability at a 0.001 timer delay. Data also contains level-3 fireball-like remnants; do not treat them as a valid third rank.

**Implementation gate:** resolve AP construction, t3/t6/t21/t26 names and allowed ranks, learning requirements, all H8O callers/updates, FGN, buff dispatch, resource/cooldown event timing, and native armor. Source tooltips support intent but cannot substitute for these paths.

## PROG-01 — XP and leveling

**Verified configuration:** `war3mapMisc.txt` sets MaxHeroLevel=80, NeedHeroXP=30, NeedHeroXPFormulaB=28, NeedHeroXPFormulaC=1.2, and disables several native XP grants. Do not infer omitted native defaults or the full engine recurrence from these entries alone.

**Verified source:** UGM (28127–28133) adds the integer award to QB[p], clamps QB only above 90,749, then calls AddHeroXP with the original award. The native hero XP and QB accumulator can therefore differ. No lower clamp is present here.

The EMA table at 87215–87295 records values for indices 0–80. Examples: 1=0, 2=30, 3=115, 4=228, 15=3321, 16=3370, 17=4247, 79=88518, 80=90759. These are literal source values, not a confirmed smooth level curve. Other code uses EMA when adding XP (e.g. 99913,99926). The level-80 entry differs by 10 from the QB cap; irregular steps require tracing table consumers and actual native level transitions. The [progression follow-up](progression-v8e.md) now traces kill-award range/order, registered level events, save-table consumers, and the separately sampled native C9D table. The cap discrepancy and native thresholds remain unresolved.

## BOSS-00 — Broodmother encounter

**Verified source entry points:** WKR start 132223–132304; phase transition V0R 131981–132000; death WAR 132065–132156; wipe/reset WIR 132189–132219. GQE is assigned TLC and GVE assigned MAA at 166405–166406. Entry condition WJR tests Q0O(G1E)>0, owner≤6, inactive GTE, and incomplete GUE.

Constants (4929–4932): HZE=35, acid H0E=10, web H1E=11, add H2E=6. GZE is phase, GTE active, GUE completed. IDE snapshots BTD at start.

Initial geometry: MAA is Rect(22624,1760,24480,3712) at 162566; TLC is created at (23908.3,2723.9), facing 180 degrees, rawcode integer 1848651853 at 98660. These establish source coordinates, not collision/pathing equivalence in the port. Arena center initialization sets both GWE and GXE from GetRectCenterX at 166407–166408; the apparent Y-coordinate discrepancy also needs runtime observation.

### Phase schedule

| Phase | Script behavior | Nominal transition |
| --- | --- | --- |
| 1 | Boss active; acid projectiles every 10 seconds, web spray every 11 seconds | After 35 seconds → 2 |
| 2 | Boss invulnerable, travels through 8 egg locations with 0.75-second sleeps; then hidden/paused; add callback every 6 seconds | After 35 seconds → 3 |
| 3 | Reappears, consumes surviving eggs into adds, sprays nearby targets | After 5 seconds → 1 |

At initial pull, the first web timer is H1E+4=15 seconds; subsequent phase-1 entries use 11 seconds. The nominal repeating cycle is 75 seconds, subject to engine timer scheduling and encounter termination. It is timer-driven in the traced dispatcher, not a health-percentage phase switch.

Crucially V0R dispatches J6L[641..643]. The registered callbacks are CWV/CXV/CYV (182249–182366; registration 190536–190544), which duplicate the meaningful `Broodmother__Phase*` bodies. These registered bodies, not merely named function matches, establish the execution path.

### Eggs, adds, and hazards

- Phase 2 assigns each egg life `12600*(0.1+0.3*IDE)` (CXV:182275–182276). For IDE=1 this assigns 5,040; for IDE=3 it assigns 12,600. Native max-life clamping and IMP unit initialization must be checked before interpreting these as actual egg HP.
- CYV processes each surviving egg using its current/max life ratio, spawns an add, and normally spawns a second below Nightmare. Nightmare uses a 1–100 roll ≤34 for that second add. If HLE is false it adds another. Nightmare also adjusts stats from the surviving egg ratio. Full IMP/stat setter and HLE lifecycle tracing is pending.
- Web tick damage starts at BMN(24), reduced by 80% in phase 3. The buff roots/unroots through LIO; FGO registration gives it a 1-second periodic parameter. Confirm actual buff scheduling and duration through the buff/projectile framework.
- Acid periodic payload starts at BMN(23). VNR targets through RKO and projectile helper OMM. Do not replace these with arbitrary nearest-target or instant-hit behavior.
- Poison pools: radius 150, timer 0.25 seconds, payload BMN(20) while active (VHR/VIR, 131619–131646). They therefore are not simply a flat 20-DPS effect.
- Lurker hazard: radius 200, every 2 seconds, payload BMN(100) plus a 1-second LFP control effect (VKR/VLR). Baneling completion can hit targets within 400 with BMN(1000). Buff ending flags control which outcome occurs.
- Most examined payloads call MEO(category 2), so apply its dodge/RNG/core-damage behavior before claiming HP loss.

### Source anomalies and callback ordering

VVR (131835–131865) initializes r2=0 and calls VOR(r2) before the optional second spawn selects a location. WKR initializes HWE[1..4]; no HWE[0] assignment was found. The first spawn therefore depends on native behavior for an uninitialized rectangle. Preserve this as an open issue; do not silently change the call to VOR(r).

Nightmare callbacks V2R and V7R are registered through SYN into the OU stage. Their calls to DecreaseDamageMultiplicative happen after S6N's reduction arithmetic, so a textual `.75` or `.47` here is **not proof** of 75% or 47% effective reduction. Reflection, delayed actions, and nested damage require event-order testing. V7R also includes mixed `or`/`and` conditions; preserve operator grouping rather than generalizing all add attacks.

### Victory, reset, and rewards

WAR sets inactive/completed state, disables triggers, updates quests and achievements, removes encounter units, and branches on difficulty and HLE/HME flags. The [reward follow-up](rewards-v8e.md) resolves the named epic pool, eligibility, rounding, quality and Mandible contributions. Its standard item loop begins at i=0 and exits when i>F5N(IDE): the loop is inclusive. F5N returns `BVD+1+R2I(IDE*0.35)`; do not miscount drops as F5N rather than F5N+1 iterations. Each iteration then selects category/index through other helpers. Ordinary generated-item identity and probabilities, relics, and some special-mode combinations remain unresolved; iteration count alone is not a loot table.

WIR clears phase/active flags, resets counters, pauses timers, removes adds, restores visibility/state, and calls reset helpers before a five-second pause ends. Initialization at 166410–166419 connects WJR/WKR to region entry and WGR/WIR to region exit. Resolve the reset helpers, death dispatch, and all WGR branches before claiming a complete reset state machine.

### Solo and companion implications — proposed, not source mechanics

The eight egg locations, target-based attacks, root windows, and hazard timings make this a useful coordination/positioning case. A Warrior-only solution has not been proven feasible. First reproduce the original encounter and threat/target rules; then test travel time, achievable damage, cleanses/interrupts, and simultaneous obligations. Any replacement for a multi-actor requirement must be separately recorded as an adaptation. No blanket HP/damage reduction or companion-count substitution is approved.

## Remaining gate before a playable prototype

The initial source findings and candidate slice are established. To close Phase 1 for that slice, complete the stat/skill graph, damage hooks/native boundary, encounter geometry and helpers, a route enemy, one reward path, XP transitions, and numerical/event traces from the original runtime. Keep full-game classes, loot, endgame, and the two adaptations outside the implementation claim until their records are recovered.

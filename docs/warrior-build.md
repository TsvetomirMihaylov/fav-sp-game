# Pre-Broodmother Warrior build — P03 active

The first implementation slice adds legal early talents and skills, schema8, and growth through level10. [Equipment/vendors](equipment-economy.md) and [consumables](supplies.md) are also implemented; the [earned preparation audit](preparation-ledger.md) records acquisition and legal alternatives; final pacing/readiness remains P03 work. The original source is the fingerprinted8e script identified in `first-boss-preparation.md`; these are source-informed standalone mechanics, not a1:1 port.

## Reviewed rules and deliberate adaptations

CIP/CNP and TUO grant `1 + floor(level/2)` early points: five at8/9, six at10. A new Warrior begins with the first point spent on Shield Slam. Schema1–7 migration does the same and preserves XP, gold, allocated attributes, quests, pickups and encounter receipts. No extra starting point is created. MPN/A6U provide required levels, maximum ranks, prerequisites and stance exclusion; the reviewed early table is in `first-boss-preparation.md`.

Canonical ranks live in `progression.talents`; `character_build.gd` rebuilds from them once. H9O64158–64213 supplies +6 block points per Mitigation rank, +0.1×rank×Strength AP from Battle Veteran, and +hero level AP for Aggressive Stance. **H9O also removes3×level maximum HP below level30** (W3N updates max life); this penalty was missing from the P01 summary and is now implemented. Aggressive disables blocking. Both stances reduce received damage by5%. The70-point block soft threshold remains a diminishing return, not a hard cap.

The next EMA floors1214 and1495 extend the adopted curve to9/10; the earlier eight floors are unchanged. This continues the explicitly chosen standalone use of the save-level lookup, not a measured native XP curve. Four allocated attributes per level remain separate from talents. Public Legendary/Heartcore entry still awaits its campaign gates.

Source respec TUO/TOO72024–72138 charges150×level below21 and returns the ordinary talent budget, with account/mode extras outside this scope. **Standalone adaptation:** early solo characters may reset talents free at a campfire outside combat. This supports evaluating builds while the economy is being completed. Reset returns all points, including Slam's point; it neither grants abilities nor clears paid skill cooldowns. Build changes preserve missing HP/mana symmetrically and reject a maximum reduction that would kill the hero. Learn/reset commits before altering the live character; disk failure spends nothing.

## Skills

Costs/cooldowns come from decoded8e ability objects; damage expressions from H8O64060–64105 and cast paths A2Q/BFQ/B1Q/B6Q101825–102291.

| Skill | Cost / cooldown | Implemented behavior |
|---|---|---|
|Shield Slam, A01M|10MP /3.5s|20+1.6×AP;140 range. Improved ranks stun ordinary targets for1.99+level×.01 seconds, plus2 seconds in Aggressive. Bosses instead take16% additional Slam damage per rank.|
|Charge, A09W|20MP /15s|40+2.2×AP primary damage;45% once to bystanders along the route.750 cast range, routed movement at1120 units/s, bounded knockback and short interruption. Ground/WASD/target change cancels movement without refund.|
|Intimidating Bellow, A01W|10MP /12s|14+1.25×AP.200 range;15s of12% less basic damage,15% less movement and20% less attack speed (Cri3/Cri1/Cri2). Refresh replaces the record.|
|Whirlslash, A01Z|15MP /5s|14+1.4×AP to every nearby enemy after0.25s. No target required.|

**Screen-space adaptations:** Whirlslash's source375 radius is175 in the compact standalone areas. Charge uses100-unit bystander reach and70-unit knockback, collision-safe routed movement and one hit per bystander, avoiding the native repeated proximity callback/global-owner issue. Ordinary Charge interrupts for0.25s. No actor is teleported through blockers.

**User-confirmed solo rule2026-12-20:** threat and taunts have no role in pure solo. Improved Charge requires Charge and level8, works in either stance, and adds25% Charge damage plus one second of ordinary-target stun. Bosses receive the damage bonus only. This replaces the source early Defensive taunt and the later level30 Aggressive bonus; the numbers are deliberate solo tuning, not source values. All future threat-only skills/item modifiers need useful solo replacements. Companion roles remain P12.

Improved Slam rank3 applies the source Aggressive +100 critical-power window for1s. The Defensive1.5s window reflects the final received basic-hit amount back through the attacker's armor, without crit or recursive reflection. This is an explicit solo interpretation of the ambiguous source ownership predicate, not a generic source reflection fact. Ordinary stun/reflection/crit effects use the shared effect lifecycle and never mutate base stats. Broodmother's internal earned path consumes canonical Slam talents and stance defense; the other skills' boss controls are integrated at P05 with the arena, not exposed as a new practice mode.

## Persistence and UI

Schema8 adds the canonical talent ranks and Charge/Bellow/Whirlslash cooldowns. Cooldowns continue while playing, freeze with pause and survive Save/Continue and talent changes. Existing camp rest resets combat skill cooldowns as before; purchased potion cooldowns persist through rest under the [supplies contract](supplies.md). Active control/buffs/charge/Whirlslash windup prevent saving; no temporary effect is silently dropped. Enemy death, retreat, player death and reset clean up state.

T opens a scrollable talent panel with costs, unlocks, constraints and effects. Q/1/2/3 activate Slam/Charge/Bellow/Whirlslash; the action bar shows learned/locked state and remaining cooldown. C continues to allocate attributes. Rendered panels and eight-button action bar have been inspected at the current window size.

`test_talents.gd` checks budgets, level gates, prerequisites/exclusions, malformed saves, rebuild nonaccumulation, stance tradeoffs, Bellow isolation, Whirlslash timing/multiple hits, routed Charge/cancel, Improved Charge's solo effect, Improved Slam control/reflection, migration, group Continue, failed spending and no-healing reset cycles. Durable-target/lethal lifecycle fixtures are labeled; these are not boss viability claims. Remaining P03 gates: economic pacing and earned build preparation ledger, including meaningful build comparisons.

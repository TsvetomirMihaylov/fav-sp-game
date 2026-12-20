# Early Warrior supplies

P03 provides owned health/mana potion stacks and Elixir of Spirit at the Tol'Calm outfitter. Keys 4/5/6 use them; I also provides use buttons and effect tooltips. Each type holds at most 99. New and migrated characters receive no free supplies.

| Supply | Price | Effect | Cooldown |
|---|---:|---|---|
| Small health potion | 15 gold | Restore up to 125 HP | 15 seconds, shared with mana |
| Small mana potion | 22 gold | Restore up to 65 MP | 24 seconds, shared with health |
| Elixir of Spirit | 60 gold | Restore 2 + 2% current maximum MP every 3 seconds for 600 seconds | 15 seconds, separate elixir group |

## Evidence and adaptations

The exact 8e source fingerprint is recorded in [first-boss-preparation.md](first-boss-preparation.md). ItemData entries I03V/I03U/I05A provide the prices, one-use charges and cooldown groups AIhe/AIhe/AIva. Decoded A03S:AIh1 and A03R:AIm1 provide Ihpg125, Impg65 and acdn15/24. A05P:AIsa has acdn15 and zero native regeneration; its actual Spirit effect is scripted. The cast path at war3map.j85091 applies CWA for600 seconds. CWA85401 has a3-second periodic interval; callback150 is registered to K7U at188634–188636. K7U174186–174190 adds current maximum mana*.02+2. The ItemFunc tooltips corroborate these values.

The 99-stack limit, fixed shop availability, no consumption at full HP/MP, pause behavior and refresh policy are explicit standalone choices. Spirit refresh replaces its duration and next tick; it never stacks. Its last scheduled tick occurs before expiry. No other elixirs are implemented yet; later additions must respect source mutual exclusion rather than stacking every elixir.

## Persistence and failure behavior

Schema10 adds canonical `progression.supplies` counts and `combat.supplies` timers. Schema1–9 migration preserves earned state and adds empty stacks/inactive timers. Validation rejects malformed counts, unknown fields, nonfinite/out-of-range times and active buffs without a next tick.

Buying requires enough gold, stack space and proximity to the outfitter outside combat. At a safe save point, using a supply commits the changed count, HP/MP and timer together before applying them live. A failed write neither consumes nor heals. In combat, use joins the pending encounter transaction; the prior complete disk state remains intact. A crash before commit rolls back that whole uncommitted interval. This is a local-save limitation, not an anti-cheat guarantee.

Rest, travel, ordinary defeat/recovery and Continue retain consumed stock, shared cooldowns and remaining Spirit duration. Timers advance only during live simulation and freeze on pause. Changing maximum mana changes subsequent Spirit ticks; the effect does not modify base stats. Ordinary recovery restores HP/MP under the current Normal camp policy but does not restore spent items.

Internal earned boss sessions use these owned supplies and cannot access training potions. Victory returns depleted stacks and timers once. Internal defeat/abandon still rolls back the entry snapshot under the P02 adapter contract; the public boss/run consequences belong to P04/P05. This is not a completed campaign boss feature.

## Checks and remaining work

`test_supplies.gd` checks amounts, shared/independent cooldowns, periodic timing/refresh/expiry, current-max-mana sampling, invalid records, atomic purchase/use failures, pause/rest/death/Continue, schema9 migration and earned boss ownership. Rendered shop and maximum-stack HUD were inspected. All15 game suites and48 Python tests pass after integration.

Prices and mechanics are implemented. The [earned preparation audit](preparation-ledger.md) now measures purchases and resource/build comparisons; its pacing/readiness gate remains open. The 200-gold supply test is explicitly a transaction fixture, not evidence that a fresh player can afford the final loadout.

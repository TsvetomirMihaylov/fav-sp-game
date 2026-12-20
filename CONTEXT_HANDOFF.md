# TKoK context handoff — 2026-12-20

## Objective and instructions

User requested **finish P02**, then said continue during final verification. **P02 is complete**; next implementation task is P03 in `docs/COMPLETION_PLAN.md`. Read AGENTS.md and the active plan before work. Warrior pure solo through full campaign/required modes first; other classes next; companions last. Finish each boss Normal → Legendary → Heartcore before the next, Broodmother first. UVX then Champion later; all other listed advanced modes remain required. No public practice menu.

Recreate atmosphere, leveling/item progression and challenging fights; not a1:1 port. Use map/talent/droplist evidence and explicit standalone adaptations. Boss item levels are approximate preparation anchors (Legendary+1, HC+2), not hard gates. User can supply recollections, possibly original saves and Windows QA; no pending memory question. Real Windows QA remains needed, independently of automated work.

## Repository and current publication

Root `/home/vibehacker/My_stuff/vibe_coding/tkok`, branch `main`, remote `https://github.com/TsvetomirMihaylov/fav-sp-game.git`. Resumed clean at pushed04993e3. This milestone commit contains all P02 completion changes; no preexisting user changes. No agents or processes running. Check git status/log for publication state; commit/push is the final action for this checkpoint. Standing commit/push authorization. `github-local-auth` skill read; push with:
`python3 /home/vibehacker/.codex/skills/github-local-auth/scripts/git-auth.py push origin HEAD:main`
Never print credentials. Check actual git status/log before publication.

Previous checkpoints:55f8be4 baseline0.7/plan; fe2b43b+a5e6177 P01 inventory; e93cda4 shared stats/damage;1f85cfa actors;04993e3 navigation/effects.

## P02 complete

- `character_build.gd`: canonical progression rebuild used by campaign/load/level/allocation/save and earned boss entry. `damage_rules.gd`: shared physical rounding plus fractional spell resistance.
- `enemy_actor.gd`, `combat_session.gd`: stable IDs/locked targets, independent timers/events, swept collisions, separate reward RNG. `local_navigation.gd`: bounded visibility routes around live actors/alternate attack endpoints/retreat. Small-encounter approximation, no static terrain mesh.
- `timed_effects.gd`: copied modifiers, refresh/expiry, actor cleanup; blocks saves while active. Persistent purchased buffs and actual talents/items are P03.
- `campaign.gd`, `save_store.gd`: schema7 `campaign.encounters[area]={cycle,actors:{id:defeated}}`. Defeat is reward receipt, committed with XP/gold. Aggregate legacy flags validated. Schema1–6 migration preserves old state; a schema6 cleared glade migrates both actors cleared without extra rewards.
- `main.gd`: generic render/select/damage UI; herb glade has two Gnolls (explicit standalone population). Kill receipts validate area/cycle/actor/kind/death. Partial clears survive Continue. Rest/recovery writes new cycle before changing world; failed writes retain prior playable state or defeat screen. Pending reward survives in memory exactly once; process loss before commit rolls back to prior disk state.
- `broodmother_session.gd`, new `encounter_run.gd`: internal Normal earned-character entry uses canonical stats/current resources/cooldown, no training potions. Attack damage/defenses/timing use stats; scheduling RNG separated. Victory/defeat/abandon cleanup, one terminal outcome and one character return. No boss loot/XP granted. Defeat/abandon internally roll back entry snapshot; public rules P04/P05. Training defaults remain only for old isolated fixtures.
- New `test_encounters.gd`: real starter attacks/Slam win both guards, partial escape/save/Continue, full clear, rest/death recovery, duplicate/stale/foreign events, failures, migration, earned boss boundaries/damage/RNG. Lethal fixtures only test transaction/outcome edge cases; not boss balance evidence.

Docs: `shared-combat-contract.md` rewritten for final contracts; `qa-0.8.md` short Windows checklist; README/campaign/roadmap/build/player docs updated. Project0.8.0-encounters. Plan section and register mark P02 complete; P03 not started and next. No campaign boss completion claim.

## Checks and artifacts

All12 Godot headless suites and48 Python tests pass. Editor UID import and diff check pass. Rendered encounter suite passes; `/home/vibehacker/.cache/tkok-campaign-group.png` inspected. Additional earned boss basic-damage/RNG assertions pass. Source data unchanged.

0.8 build finished successfully. SHA sidecars, ZIP CRC, exact-five-file payload and export equality pass:
- `build/TKoK-0.8.0-windows-x64-setup.exe`: `3d9564393d311334f22444473344807dab142ec6db56aa9afb6193f3a5e3bb10`
- `build/TKoK-0.8.0-windows-x64.zip`: `6fea454d09ba0fac603b8d3f59cb9c6df8905c5ac272f7849cce48a26ef976d3`
- Build log `build/windows-build-0.8.log` (ignored).

Installed Wine verification exited0: all12 suites including rendered encounter/boss/campaign tests passed; install/payload/shortcuts/registry, reinstall, downgrade rejection and save-preserving uninstall all passed. Wine group screenshot inspected at `.tools/wine/test-prefix/drive_c/users/vibehacker/AppData/Local/tkok-campaign-group.png`. Log `build/windows-check-0.8.log`. No running process. Real Windows10/11 QA remains pending in `docs/qa-0.8.md`; it does not block P03.

## Next actions

1. If publication has not completed, commit/push this verified P02 milestone and confirm clean status. No need to rebuild/retest unchanged code.
2. Start P03: implement legal pre-Broodmother Warrior talent/skill choices using `docs/first-boss-preparation.md` and targeted source evidence. Then canonical inventory/equipment, lawful pre-boss gear/vendor/reward sources, consumables/economy and earned build viability. Keep all P03 exit checks in the plan.
3. P04 completes the real opening/run rules; P05 integrates Normal Broodmother and rewards; P06 Legendary then Heartcore. Do not expose training defaults or skip build progression.
4. User can run the short Windows0.8 checklist independently; no new question/approval pending.

## P01 references and scope retained

`docs/content-coverage.md`, `docs/first-boss-preparation.md`, `data/source/v8e/{content_inventory,campaign_dependencies}.json`; corresponding recoverers. P01 complete at planning depth:60 quests,20 boss IDs,17TXM challenge stages,19DOO travel/story counters,155 encounter templates,28regions,18 selectable classes plus2 hidden placeholders. Catalogs are not gameplay completion.

Karnos before Avnos in TXM; no forced three-difficulty travel gate. Late Ommog route Parvin→Villard→Arkham→Arthas→Talus→Ripper. Warrior quest reward is **Vormur Storm Shield**, level8, after Proving claim; not pre-boss gear. Tier1 vendor in Gardens is post-Brood; pre-boss curated tier0 Tol'Calm. Potion vendor prices15HP/22MP/60Spirit elixir; confirm executable behavior when implementing P03. Early Warrior talent points5 at8/9,6 at10; no Battle Orders before12. First-boss preparation8/9/10 provisional, not validated builds.

Current public world: six compact areas, four opening quests plus herbs/eggs and Proving acceptance/key only, Normal Warrior levels1–8, no equipment/talents/vendors yet. Gathered samples never respawn and support partial delivery. XP floors `[0,30,115,228,369,538,735,961]` deliberately adopt EMA lookup, not measured native XP;4attributes/level. No campaign boss win yet.

Exact8e map: `extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a/raw/war3map.j` (191441lines); scriptSHA `3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920`. Avoid ambiguous glob selecting older map.

Godot command: `.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_encounters.gd` (omit headless to render). Python: `python3 -m unittest discover -s tests -q`. Build: `bash tools/build_windows_installer.sh`. No raw maps/assets/build binaries in commits.


## Active P03 continuation — 2026-12-20 (supersedes prior next actions)
P02 is pushed asd766476; this turn started clean. User now requests continued P03 work. All new edits ours. User explicitly confirmed **no taunts or threat in pure solo**: replace threat-only mechanics with useful solo effects. Recorded in plan/standalone-decisions; future companion work remains P12.

Implemented first P03 slice (uncommitted at this checkpoint): `warrior_talents.gd`, progression talents and level10 floors1214/1495, canonical stance/AP/block/maxHP composition, schema8 talents/cooldown migration, new Q/1/2/3 skills and T panel, free early camp respec with missing-resource preservation. Aggressive additionally loses3×level HP (new source finding). Solo Improved Charge gives25% extra damage and +1s ordinary stun in either stance; source taunt omitted. `test_talents.gd` passes; rendered talent/HUD images in OS cache inspected. All13 Godot headless suites and editor UID import pass after the final changes; diff check passes. Boss internal Slam now consumes talents/stance defense/reflection/control and ticks saved cooldowns; new actives' arena controls remain P05. See `docs/warrior-build.md` for exact adaptations and source locations. No0.9 Windows package yet;0.8 artifacts remain released. Game version0.9.0-development.

Next active inventory/equipment: sourceV6O74129–74246 gives seven Bronze heavy slots(head/shoulders/chest/hands/belt/legs/feet) with armor5, Striker AP2 + Guardian HP8 at requiredlevel1. Price formulaXJO76406: int((level×5.75+20)×slot_multiplier×(1+prefix_cost+suffix_cost)); slots multipliers1.2,1.1,1.45,1.05,.95,1.3,1.0; Striker/Guardian costs.1/.1. V8O74289+ Bronze Long Sword base damage2, Defensive prefix armor3 cost.2, Killer suffix AP5 cost.25; deliberate curated combinations can avoid inherited-array index bugs, label them adaptations. WDO ring/WEO amulet templates74540–74682; full slots table76320+ includes neck1/ring8/mainhand9/offhand10/soul11. Warrior TMO permits Mail3/Sword7/shield12/accessories0. Shield remains a class visual until earned; do not grant Proving's Vormur Storm Shield before boss.

Needed next: finish13 regressions and checkpoint talent slice; implement canonical item instances/slots with validation, atomically buy/equip/sell, missing-resource preservation, curatedtier0 shop and drop records, then source-backed purchased consumables and pacing ledger. P03 must not be marked complete from talents alone. No pending question or running process.


## P03 equipment checkpoint — 2026-12-20
Talent slice committed locally asdda1c6b (not yet pushed). User said continue with next steps during implementation; continue P03. Equipment slice now implemented, uncommitted: `equipment.gd` owns curated11 tier0 definitions, slots, unique instances, qualities0/3/6,32-item bag +64 pending reserve. Main I/outfitter UI buys/equips/unequips/sells and collects reserve atomically; resource deficits preserved. Main loot uses independent loot_rng and existing area/cycle/actor receipt;20% drop chance, uniformly catalog, quality50/35/15%, overflow-resale policy explicitly standalone. Schema9 migrates1–8 without free gear. Warrior stats compose equipment attributes before derived stats/talents, then direct bonuses once; weapon damage separate from AP. Owned item JSON quality validation converts valid numeric values before membership tests (fixed a float/int round-trip bug).

All14 headless Godot suites pass; import passed. `test_equipment.gd` earns Elder reward+35 actual Spider kills, buys/equips sword+chainmail; checks failures, UID/slot/quality validation, talent+gear stat composition, no-healing swaps, Continue/sales, full bag+pending collection. Rendered shop/inventory images inspected: OS cache tkok-outfitter.png/tkok-inventory.png. Those35 fights prove acquisition, NOT final preparation pacing. `docs/equipment-economy.md` has evidence/adaptations/remaining gates. No0.9 package; do not mark P03 complete.

Next: finalize documentation/checkpoint equipment, then supplies. Initial consumable audit: ItemData rows I03V health (A03S, AIhe,1use,15gold), I03U mana (A03R, AIhe,1use,22gold), I05A Spirit (A05P, AIva,1use,60gold). ItemFunc tooltips125HP/15s,65MP/24s,Spirit2+2%maxMP every3s600s. Need inspect A03S/A03R/A05P decoded fields and matching script handlers before implementation. Proposed persistent shared potion timer, separate Spirit timer/tick, owned stacks, no rest/reload refill; use outsidecombat commits first, in-combat depletion stays pending with whole encounter until save/recovery. No changes implemented for supplies yet. No running process, no pending question. All new changes ours; source map unchanged.


## Active supplies checkpoint — 2026-12-20 (supersedes prior next actions)
Equipment committed as cac9208; talents dda1c6b. Both local, not yet pushed. Current uncommitted changes are ours: new supplies.gd/test_supplies.gd and integration in main, progression, save_store, combat_session, broodmother_session, encounter_run. Schema10 adds owned stacks plus persistent shared potion cooldown and Spirit timer. Health125/15s, mana65/24s, Spirit2+2%maxMP every3s for600s; source prices15/22/60. Outside-combat use saves before applying; combat use stays pending with encounter; rest/travel/recovery preserve timers and depletion. Internal earned boss returns consumed stacks on victory; defeat/abandon still restore entry snapshot pending P04/P05 public rules.
Targeted rendered supplies test passes; equipment test also passes after integration. Supplies screenshots in OS cache tkok-supplies-shop.png and tkok-supplies-hud.png still need inspection. Full15 Godot suites, UID import, documentation and checkpoint remain. No0.9 package yet, P03 incomplete. Need inspect source callback K7U at174186 (Spirit registration), then preparation pacing/build comparison/ledger. /tmp/tkok_budget.gd is arithmetic-only, not play evidence; its result has not been reviewed. No pacing change or pending question. No agents; check processes before rerunning budget. Next: verify supplies, document/commit; audit earned preparation pacing and legal alternative builds; package at completed playable gate; push verified checkpoints using existing authorization. Do not equate transaction fixtures with viable progression or boss completion.


## Supplies verified — 2026-12-20
All15 headless Godot suites,48 Python tests, editor UID import and diff check pass. Shop/max-stack HUD screenshots inspected. K7U174186 confirms Spirit formula. docs/supplies.md and current player/campaign/build/plan docs updated; installed-Wine render list now includes talents/equipment/supplies (not yet run for0.9). Supplies ready to commit. Arithmetic audit of unchanged curve:296 Spider-equivalent kills plus six opening quest rewards to level8. Asked optional user pacing preference (45–60 /20–30 /90+minutes); no answer yet. Do not equate arithmetic with real route. Next implement/measure earned route and alternatives, then decide pacing from evidence/user answer. P03 remains active; public P04/P05 untouched.

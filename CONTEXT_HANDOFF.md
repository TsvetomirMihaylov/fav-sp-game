# TKoK context handoff — 2026-12-20

## Objective and decisions

Continue P03 and the completion plan step by step. Read `AGENTS.md` and `docs/COMPLETION_PLAN.md` before substantive work. Warrior pure solo through full campaign/required modes first; other classes next; companions last. Each main boss Normal → Legendary → Heartcore before next boss, Broodmother first. UVX then Champion later; all other listed advanced modes remain required. No public practice menu.

Source-informed atmosphere/progression/challenging fights, not a1:1 port. Boss-item levels are approximate8/9/10 preparation anchors, not hard gates. User explicitly said **no taunts or threat in pure solo**; replace them with useful solo effects. User can provide memory/saves and Windows QA. Latest answer: **about60 minutes from a fresh Warrior to the first serious Broodmother attempt**, including exploration/quests/gearing. No pending question or approval.

## Repository and publication

Root `/home/vibehacker/My_stuff/vibe_coding/tkok`, branch `main`, remote `https://github.com/TsvetomirMihaylov/fav-sp-game.git`. Started P03 clean at pushed d766476. All new changes ours; no preexisting user edits or agents.

Published implementation checkpoints: dda1c6b talents/skills; cac9208 equipment/outfitter/loot; cc6cd60 purchased supplies; e15d5b8 earned preparation audit, canonical equipment sum-order fix and verified0.9 package. All pushed to origin/main. Working tree was clean after publication; this handoff refresh is documentation only. The0.9 checkpoint is finished; **P03 remains active** for pacing/readiness. No agents or running processes.

Standing commit/push authorization. `github-local-auth` skill read; helper:
`python3 /home/vibehacker/.codex/skills/github-local-auth/scripts/git-auth.py push origin HEAD:main`
Never print credentials. Build binaries/raw map assets remain ignored.

## Completed foundations

P00/P01/P02 complete at stated plan boundaries.0.8 package: all12 Godot suites and48 Python tests; installed Wine tests/lifecycle/render/payload/hashes pass. Real Windows pending in `docs/qa-0.8.md`. Sources/coverage: `docs/content-coverage.md`, `docs/first-boss-preparation.md`, `data/source/v8e/{content_inventory,campaign_dependencies}.json`.18 playable classes,60 quests,20 boss IDs,17TXM stages,19DOO travel/story counters,155 encounter templates. Catalogs are not gameplay.

P02 canonical `character_build.gd`, shared damage/effects, stable actors/targets, navigation and groups, schema7 per-area/cycle/actor kill receipts, atomic reward/reset, independent RNG. Internal `encounter_run.gd` earned boss adapter with no training resources; no public boss or rewards yet. Defeat/abandon internally roll back entry state pending P04/P05 public rules.

## P03 systems implemented

- `warrior_talents.gd`:10 early talents; point budget1+floor(level/2); fresh/migrated Slam consumes initial point. Level10 cap/floors `[0,30,115,228,369,538,735,961,1214,1495]` from reviewed EMA lookup, explicit standalone curve (not measured native XP).4 attributes/level. Canonical talents/ranks/stance gates/exclusions. Aggressive +level AP, −3×level HP, no block; both stances5% incoming reduction. Mitigation+6 block/rank; Veteran .1×rank×STR AP. Q/1/2/3 Slam/Charge/Bellow/Whirlslash; T panel/free camp talent respec. Missing-resource-preserving, atomic build changes. Solo Improved Charge+25%damage/+1s ordinary stun in either stance, no threat. `docs/warrior-build.md`, `test_talents.gd`. Boss internal uses earned Slam/stance/reflection; new active skills' boss controls remain P05.
- `equipment.gd`:11 curated tier0 definitions; ten available equipment slots, shield/soul empty. Owned UID instances, grades0/3/6,32-item bag,64 pending reserve; atomic buy/equip/unequip/sell/collect. Source quality factor1+.02778×quality; native stats per-item truncate, other ratings fractional. Tol'Calm outfitter (580,190), I panel. Ordinary20%uniform catalog drop, quality50/35/15%, independent RNG; finite overflow-resale and half-price resale explicit adaptations. Schema9; no free gear on migration. Gear attributes enter derived/talent stats once; weapon damage separate from AP. `docs/equipment-economy.md`, `test_equipment.gd`.
- `supplies.gd`: owned health/mana/Spirit stacks,99 each. Prices15/22/60. Restore125HP (15s shared potion lock),65MP (24s shared lock); Spirit2+2%currentmaxMP every3s600s, separate15s elixir lock. Keys4/5/6 and inventory use buttons. Schema10 stacks+timers; migration grants none. Safe use saves before live heal/depletion; combat use stays pending with encounter, rest/recovery commits consumed stock. Rest/travel/Continue preserve cooldowns/Spirit; pause freezes. Internal earned boss uses owned stock, victory returns depletion; failed internal attempts still roll back entry. `docs/supplies.md`, `test_supplies.gd`.
- Source Spirit: ItemData I03V/I03U/I05A, A03S/A03R/A05P decoded fields; CWA85401 periodic3s, callback150→K7U188634–188636; K7U174186 adds .02×currentmaxMP+2. No native regeneration for A05P. Screenshot shop/max-stack HUD inspected in OS cache.

## Earned audit and open P03 gate

`game/tests/test_preparation.gd` is new. Starts fresh, actually walks/interacts/fights, completes all six implemented quest rewards, collects/delivers all samples, assigns14STR/14CON, legally learns Aggressive Slam and buys/equips supplies/gear; saves/Continues exactly. No XP/gold/item/damage/resource grants. Seeds311/719/2026, known-route automated driver, no reading/decision time. Reports OS cache `tkok-preparation-<seed>.json`.

Measured seed311:296kills/292rests,1111.8s (18.53min),815quest/killgold+657sales−187purchases=1285left; level8/962XP. Seeds719:294kills/290rests/20.80min;2026:290kills/286rests/20.26min. All zero deaths. Full guaranteed quality0 equipment370 + supplies149 =519gold, affordable even without drops/resale at these excessive kill counts. This **does not meet60-minute pacing**: many trivial camp repeats and surplus income. No XP change or artificial padding made. `docs/preparation-ledger.md` records route, budget, limitations and next work. P03 remains active, not complete.

Three legal camp respecs compare Aggressive Slam, Defensive/Bellow/Mitigation and Charge/Whirlslash with same earned gear, then restore original canonical build. Seed311 HP465/489/465; AP100.12/92.12/100.12; block0/18.33/0; noncrit boss-target Slam231/145/156. These are formula/resource comparisons, not boss wins.60s Slam-only probe16casts/3MP left; Spirit18casts/69MP left. Actual boss viability remains P05.

Seed719 exposed AP addition order drift after JSON load (100.20028 vs100.20027999999999). **Fixed** `Equipment.bonuses` to sum in `SLOTS` order. `test_equipment` reverses dictionary key order.719 re-run passes exact rebuild. All three route seeds pass;311/2026 were before only the summation-order fix (no material gameplay tuning).

## Verified0.9 checkpoint

Final16-suite Linux regression and48Python pass; log `/tmp/tkok-p03-final-suites.log`. Import/diff checks pass. Final0.9 build and installed Wine checker both exit0. All16 installed suites pass, including rendered talents/equipment/supplies and earned preparation. Install/payload/shortcuts/registry, reinstall, downgrade rejection and save-preserving uninstall pass. Wine talent/max-stack supply HUD inspected. No running process.

Hash/ZIP CRC/exact-five-file/payload equality checks pass. Installer `build/TKoK-0.9.0-windows-x64-setup.exe` SHA637af3ff9c2ecd28ed4aafe75f62a0b72c97c1966a93703c691fbc55ec065a85; ZIP `build/TKoK-0.9.0-windows-x64.zip` SHAabf3b76dac4dc2c6c39479f5ae41e6cae3c27a810e581699fc4df3680833a3fe. Logs `build/windows-build-0.9.log`, `build/windows-check-0.9.log`. Earlier pre-ordering-fix0.9 artifacts were superseded. Version0.9.0-builds/schema10. `docs/qa-0.9.md` has final evidence and a short user checklist. Real Windows remains pending; no request to grind unfinished pacing.

## Next actions

1. Confirm actual git status and read the active plan. The verified0.9 checkpoint is already published; do not rebuild/retest unchanged code.
2. Continue P03 pacing/readiness: budget source-informed forest/cave work, enemy tiers/groups, quest rewards/travel against60-minute target; adjust XP/income/drop tuning only against that concrete route. Preserve earned levels/ownership if curve changes. This is the next substantive unfinished action; P03 is not complete.
3. P04 later completes actual route/populations/run policy, without hundreds of placeholder rest kills. P05 public Normal Broodmother/rewards, then P06 L/HC. No new isolated arena feature or debug loadout as a shortcut. User Windows0.9 smoke testing can proceed independently.

## Essential source/commands

Exact map script: `extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a/raw/war3map.j` (191441lines), scriptSHA `3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920`. Avoid ambiguous globs. Warrior Vormur Storm Shield only after Proving claim/Brood; tier1 Gardens vendor postboss. Named Crizzy/Razzick/Krix optional side encounters, not current income.

Godot: `.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_preparation.gd` (optional `-- --route-seed=719`). Import: same engine `--headless --editor --path game --quit`. Python `python3 -m unittest discover -s tests -q`.
Build `bash tools/build_windows_installer.sh > build/windows-build-0.9.log 2>&1`.
Installed checks `python3 tools/check_windows_installer.py --wine .tools/wine/root/usr/lib/wine/wine64 --prefix .tools/wine/test-prefix --installer build/TKoK-0.9.0-windows-x64-setup.exe --render > build/windows-check-0.9.log 2>&1`. Use only the marked disposable prefix.

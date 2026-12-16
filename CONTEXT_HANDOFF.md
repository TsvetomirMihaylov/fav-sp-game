# TKoK continuation — 0.6.0 opening quests

Updated 2026-12-16. **0.6.0 opening-quest milestone complete, packaged and verified.** This checkpoint is included in the milestone commit; check git status/log for publication state. The broader RPG and Broodmother campaign are not complete.

## Objective and direction

Build exact TKoK3.5.15 English Version8e as offline Windows10/11 x64 standalone RPG, no Warcraft/dev tools/repo needed. Pure solo and later AI companions. Preserve meaningful builds and challenge. User priority: regular level-one gameplay; finish each boss Normal → Legendary → Heartcore before next boss, then UVX and Champion. Start with Broodmother. No public practice modes. Other modes remain in docs/difficulties.md and docs/roadmap.md. User authorized pushing previously. No pending question.

## Repository and current changes

Root `/home/vibehacker/My_stuff/vibe_coding/tkok`, main, remote `https://github.com/TsvetomirMihaylov/fav-sp-game.git`. Started clean at pushed `feef823`. All current edits are ours. Check status/log for publication state.

0.6.0 adds `game/scripts/campaign.gd`, four quests (Village Elder, Vormur Temple, Restoring the Portal, First Class Mail), NPC interaction/click approach/E, journal J, travel between Tol'Calm/forest/temple/existing cave approach, persistent restored portals and a Gnoll Fighter. Compact placeholder geometry, one repeatable enemy per hostile screen; not full original terrain/population. New characters start safely in Tol'Calm; legacy cave location remains `prototype_camp`.

Source evidence: `docs/opening-quests-v8e.md`, `data/source/v8e/opening_quests.json`, regeneration tool `tools/recover_opening_quests.py`. Elder/Temple region rewards use .4 factor; portal/mail require return to sender. Temple acceptance unlocks delivery offers; scroll delivery opens portal (not reward claim). Minimum level retained. Source Gnoll n005: HP40→57 solo Normal, armor11, level1, damage4–5 +1.856, interval1.45, windup.3, XP2/gold1. Existing ordinary combat approximations remain.

Save schema5: quests and per-area defeated flags; atomic quest/reward/travel saves, no free travel refill, no duplicated rewards. Versions1–4 migrate without rewrite/retroactive quests; v4 preserves earned progression. Fixed JSON float schema membership bug by explicit equality. Old tests use explicit cave fixtures. New `test_campaign.gd` completes four quests with actual earned level2 forest combat, resulting level3, and exercises failed save, duplicates, underlevel arrival, travel restrictions, persistent kills and v4 migration.

## Checks so far

Seven Godot suites pass headless (combat/saves/difficulties/shell/Broodmother/progression/campaign). Saves/progression rerun after fixing migration. 42 Python tests pass. git diff --check passes. Rendered campaign suite passes; `/home/vibehacker/.cache/tkok-opening-{town,journal}.png` inspected, readable. Test folders isolated from player saves.

Windows0.6.0 final build/checker exited0. All seven installed suites pass, including rendered shell/Broodmother/progression/campaign. Installation, payload/shortcuts/registry, reinstall, downgrade rejection and save-preserving uninstall pass. Artifact SHA256 sidecars, ZIP CRC and exact-five-file payload pass. Final payload includes updated player instructions. Source JSON reproduces exactly from fingerprinted extraction; Python compile and staged diff checks pass. No running task processes.

- Installer `build/TKoK-0.6.0-windows-x64-setup.exe`, SHA256 `995f6f766f4afba5b6b1ffaa02ebf2a6cde2780857fc6d10b432eca898d86215`.
- Portable `build/TKoK-0.6.0-windows-x64.zip`, SHA256 `a24ceef95c6ef7a6a16979587637ac8864ca8c8812acbfbc620ac9647692ccaa`.
- Logs `build/windows-build.log`, `build/windows-check.log` ignored. No clean Microsoft Windows run.

## Next actions

1. Gameplay next: remaining opening quests, gear/talents, actual cave route then earned-character Broodmother Normal integration/rewards; Legendary and Heartcore for same boss next. Portal source callback unlocks Proving Your Worth, not yet exposed in campaign. No fake boss completion or training loadout.
2. Do not repeat completed checks without new changes/failures. Clean Windows validation remains separate unfinished work.
3. Publication if interrupted at boundary: check status/log first, then use previously authorized helper. Skill read this turn: `/home/vibehacker/.codex/skills/github-local-auth/SKILL.md`. `python3 /home/vibehacker/.codex/skills/github-local-auth/scripts/git-auth.py push origin HEAD:main`. Never print secrets.

## Essential prior context

Godot4.5.1 `.tools/godot/Godot_v4.5.1-stable_linux.x86_64`; `--headless --path game --script res://tests/test_campaign.gd` (omit headless for render). Python `python3 -m unittest discover -s tests -q`. Windows binaries ignored in build/. No clean Microsoft Windows run; realGPU/input/interactive installer/Unicode locked paths/real upgrades remain unverified.

Level1–8 standalone XP floors `[0,30,115,228,369,538,735,961]` adopt EMA save lookup, not verified native XP curve. Four attributes/level, source Warrior growth, level-up refills, points preserve missing resources, gold no spending yet. No talents/gear/shops. Internal Broodmother phase/spells/egg fixture remains tested and off public menu. Read docs/broodmother-prototype.md before integration; Normal boss4097HP armor15. No campaign boss reward yet.

Exact map hash `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`; source `extracted/<hash>/raw/war3map.j` 191441 lines, script hash `3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920`. Avoid ambiguous globs (older map exists). Source studies in docs/*-v8e.md. Community links and short cross-check notes in docs/community-references.md (user supplied droplist and miscellaneous Pastebins). Native XP curve, full terrain and some callbacks remain unresolved. Cave Infestation needs five species, not eight Spiders alone. Broodmother Mandible is one of four possible epics; no guaranteed drop or post-boss equipment before boss. UV means Empowered Heartcore, not UVX.

# TKoK continuation — 0.5.0 campaign foundation, RPG active

Updated 2026-12-08. The0.5.0 character-progression milestone, removal of public practice mode, Windows packaging and verification are complete. This handoff is saved in the milestone commit; check git status/log for publication state. The full opening campaign and Broodmother progression are NOT complete. Read this file before resuming; reconcile with git status/log.

## Objective and authoritative user direction

Build TKoK3.5.15 **English Version8e** as an offline standalone RPG for Windows10/11 x64, with no development tools/Warcraft/repository required on the player's computer. Intended pure solo and one hero with AI companions; both single-player.

User permits removing Warcraft-specific lobby/event plumbing, loading codes, host/player-slot/network/account constraints. Preserve meaningful builds, defenses, progression and challenge; make deliberate solo adaptations instead of blanket enemy nerfs.

**Latest priority, explicitly clarified2026-12-07:** regular gameplay, NOT a separate practice mode. Complete **each boss on Normal, then Legendary, then Heartcore before moving to the next boss**. After that boss-by-boss campaign work, implement UVX and Champion. This is NOT all bosses on Normal followed by all on Legendary. Start at level1 and earn real progression/gear/quest progress. Do not spend the next turns making more isolated training modes. Internal encounter fixtures may remain to preserve tested code.

All other previously requested original difficulties/modifiers remain later work: Nightmare, VX, Empowered Heartcore, Task VX, Pioneer, Empowered Tower, Victorious General. User has played VX/UVX/Champion/Emp HC; existence is established, never ask for proof. `docs/difficulties.md#required-implementation-plan` and `docs/roadmap.md` record the updated order; public Practice is now removed from requested scope, Hero Test deferred. A guide entry or objective test does not complete a playable mode.

User invited clarifying questions when they arise. No current question/approval pending. We explained raw map data exists for skills/attributes/units/items but not every mechanic is decoded/verified. Suggested optional help: boss/quest prerequisites and typical Warrior level/talent/gear for Broodmother N/L/HC. This is not a blocker or a request for the user to recreate all data.

## New user-supplied references

On2026-12-08 the user supplied:
- https://pastebin.com/93Q7pjQJ — TKoK3.5.15 Droplist, AngelSpirit, identifies3.5.15-8 ENG.
- https://pastebin.com/nnKThi4K — Miscellaneous Data, same author/version, updated2023-06-18.

Both were read with web tools. Short sourced notes/cross-checks are in **`docs/community-references.md`**; no full copies. Item/quest definitions and boss/variant rewards are useful, as are spell scaling/soft limits and later challenge rules. Spot checks: Vormur Battle Shield and Broodmother's Mandible stats match the exact map. Guides are not proof of exact8e identity. Pioneer boss list is a progression cross-check, not an exhaustive dependency graph; Pioneer level caps are not ordinary recommended levels. Keep public-guide summaries short and linked; source word limits apply.

## Repository and publication

- Root `/home/vibehacker/My_stuff/vibe_coding/tkok`, branch `main`, remote `https://github.com/TsvetomirMihaylov/fav-sp-game.git`.
- Current continuation began clean at pushed `f9c2eea` (Broodmother spells0.4.1). Previous `1a17de8` (Normal Broodmother fixture0.4.0), `fb57a0f` (required mode plan), `5e64ef9` (difficulties/installer), `ccabfe0` (combat/export). All milestone changes belong to this continuation; no preexisting user edits. The implementation and this handoff are committed together; use git log/status to identify final commit/upstream state.
- User previously authorized pushing. Skill already read `/home/vibehacker/.codex/skills/github-local-auth/SKILL.md`; use `python3 /home/vibehacker/.codex/skills/github-local-auth/scripts/git-auth.py push origin HEAD:main`. Never print credentials.
- `.tools/`, `build/`, `.godot/`, maps/raw extraction remain ignored. Source code/docs/reviewed artifacts tracked; Windows binaries stay local, not in Git.

## Current implementation — new0.5.0 work

Godot4.5.1 standard, GDScript compatibility renderer. Editor `.tools/godot/Godot_v4.5.1-stable_linux.x86_64`; `game/project.godot` version `0.5.0-progression`; entry `game/main.tscn`.

- `main.gd`: public Broodmother practice entry and difficulty selector removed. New Warrior always Normal/level1. Continue explicitly preserves/refuses older non-Normal journeys pending campaign support; never silently changes difficulty. Character panel C has nine allocation choices/tooltips. Existing targeting/basic attacks/Q Slam/R camp rest/pause/focus/death/save work. World remains a placeholder area with one ordinary Spider, not a complete opening route.
- New `progression.gd`: XP, gold, Spider kill count, nine allocated substats. Level1–8 floors `[0,30,115,228,369,538,735,961]`;4points per level. This is an explicit standalone adoption of early EMA **save-table** values, not verified native XP thresholds. Source Spider base XP3/gold2, level5; variation[.8,1.2], `.18*min(3,5-heroLevel)`, +.4999/truncate, no account/event/party modifiers. Current XP caps at961/level8; gold/count cap1e9. Gold has no spending UI yet.
- `warrior_stats.gd`: `starting(level=1, allocated=[])` derives source CWL automatic growth and allocated substats once; +1each primary attribute and+1armor per additional level. Level1 remains238HP; level2 unallocated STR12/AGI4/INT2,250HP,8.78armor. No2600HP training build used in campaign. Existing explicit armor/stat conversion remains. Level-up refills to new maxima (standalone choice); allocating points preserves missing resources.
- `combat_session.gd`: one kill event per actual Spider death; refuses hits on dead Spider. Main awards XP/gold, recalculates on level-up and autosaves reward+dead enemy together. Repeat event drains/Continue do not grant duplicate rewards. Rest repopulates the encounter; camp recovery retains growth. This temporary Normal recovery rule must NOT be copied into Heartcore/challenges.
- `save_store.gd` schema4 adds progression. Validates finite/integer/nonnegative counts, cap, nine entries and no overspending; normalizes JSON numeric counters to ints after validation. Versions1–3 add fresh progression, preserve prior identity/location/resources/dead enemy and v3 difficulty; no retroactive practice rewards. Reads never rewrite. Existing verified temporary write/previous valid backup/future-schema protections remain. Saves only alive/outside combat. Point spending is transactional: failed save spends nothing. Reward-save failure keeps earned in-memory state/error visible; old disk save preserved.
- New contract `docs/campaign.md`, updated README/game README/player README/mode guide/roadmap/decisions/Windows docs. Important: quests, equipment, shops, full route and campaign Broodmother entry/rewards remain unfinished. Do not describe this foundation as a complete Normal campaign or first-boss implementation.

## Preserved internal boss work

`broodmother_phase.gd`, `broodmother_session.gd`, `broodmother_spells.gd` and `broodmother_practice.gd` remain internally tested. The last is now a developer fixture, not launched from Main. Test preloads it directly. It still uses a temporary Warrior; replace with the earned campaign character before exposing boss entry.

Source35/35/5 phases, acid10/firstweb15/subsequent11, eggs.75×8/addwaves6; Normal intact-egg VX predicate; Nightmare objective layer (`HOE>1 and HLE`, hatchling death failure/exit score=-1) tested but no full Nightmare combat. Normal boss4097HP/armor15; spawned-unit120/165/139HP provisional. Ordinary hatching2perliveegg,3aftereggdeath; scripted consumption/cleanup suppresses ordinary-death objectives.

Spells:1200-speed homing acid (7×18.4 over7s, no solo splash) and web (32impact+5×19.2,5sroot), return2000-radius web phase3 .2factor. Normal cone1200range/55degrees fullwidth. Added1s locked-facing windup with boss movement/melee suspended is explicit solo adaptation; planar travel instead of native arc. Refresh replaces/restarts; final tick before expiry; root allows attacks/potions. All cleanup/pause paths tested. Read `docs/broodmother-prototype.md` for fidelity limits.

## Source evidence and priority gaps

Target map `maps/TKoK_Eastern-3515-8e.w3x`, SHA256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. Extraction `extracted/<hash>/raw/war3map.j` (191441lines), script SHA256 `3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920`. Avoid ambiguous globs (older map also exists).

Research: `docs/{mechanics,warrior,damage-hooks,rewards,progression,slice-units,native-damage}-v8e.md` plus recovery tools and `data/source/v8e`. Exact map is authority for8e; community references guide targeted tracing. Missile handlers dispatch AQG596/597 (D3U/D4U), NOT J6L at same indices. Native XP table is not save lookup; Mandible is one of four possible epics, not guaranteed. `UV` means Empowered Heartcore, NOT UVX; Champion differs despite BVD3.

Useful freshly inspected source:
- T7P95083–95116: Tol'Calm Cave Infestation needs8Spiders,10Barbtail Scorpions,8Scorpions,8Black Spiders,8Poisonous Spiders, then Soldier Tomas. Merely killing8Spiders does NOT finish this quest.
- Quest definitions59420–59442: Eggtastic level6, Proving Your Worth level8 (Broodmother), Cave Infestation level7, Radiation Poisoning level6. Trace prerequisites and reward callbacks before implementing.
- VIM28642 onward: level8 Vormur Battle Shield armor5/life8/block2.24, associated quest reward pool. Do not grant it before the quest or use a post-boss reward as a pre-boss build.
- Warrior CWL/growth and4attribute points per level recovered in `slice-units-v8e.md`; full talents and gear still needed. Native/derived stat composition remains an explicit standalone approximation.

## Checks and packaging checkpoint

- All six Godot suites pass headless: combat/saves/difficulties/shell/Broodmother/progression.42Python tests pass; py_compile installer checker and git diff --check pass.
- New progression suite earns level2 via actual fights, checks source fixtures, reward persistence/no duplicates, attributes/Continue recomputation, failed-save atomicity, overspending and v3migration without rewrite. Earlier wrong level2armor fixture was corrected7.78→8.78. JSON int/float array equality exposed canonical-count normalization, now fixed in read path.
- Rendered Linux shell and progression pass. Previews `/home/vibehacker/.cache/tkok-shell-{title,create,challenges,combat,world}.png` and `tkok-character-growth.png`; character screen inspected and readable. Broodmother fixture headless passes after removal from title.
- Final Windows0.5.0 build and installer checker exited successfully. All six installed suites pass, including rendered shell/Broodmother fixture/progression. Character screen inspected under Wine. Install/payload/Start menu/registry/save checks, reinstall, simulated downgrade rejection and save-preserving uninstall pass. Sidecar checksums/x64PE/ZIPCRC+exact-five-file checks pass. Logs: ignored `build/windows-build.log` and `build/windows-check.log`.
- Installer `build/TKoK-0.5.0-windows-x64-setup.exe`, SHA256 `376830e3cf4deb61930c1959f230a155ac0fcabfce02e3b70d4fd858a291ef24`.
- Portable `build/TKoK-0.5.0-windows-x64.zip`, SHA256 `e924f6bfd91ba31a3dabf4a3da769e97e5899dab82cea46b24d5f024062d414c`.
- No running task processes, pending questions or approvals. Publication uses the already authorized helper above; verify status/upstream if resuming around the commit/push boundary.

Windows tools: local NSIS `.tools/nsis/root/usr/bin/makensis`, Wine `.tools/wine/root/usr/lib/wine/wine64`, marked disposable prefix `.tools/wine/test-prefix`. Checker isolates host shortcuts and uses in-place `_?=` uninstall; leaves app uninstalled with sentinel saves/unrelated file. Never personal prefixes. Build outputs ignored/unsigned/local only. **No clean Microsoft Windows run.** Remaining: interactive setup, realGPU/input, Unicode/read-only/locked paths, real version upgrade and normal Windows uninstaller self-removal.

## Next concrete actions

1. Gameplay next: recover/build the true opening quests, gear/build choices and route needed before Broodmother. Integrate the earned character into the existing boss mechanics and source rewards/records; validate a playable Normal path. Do not substitute the training fixture for campaign balance.
2. Complete Legendary and Heartcore for that boss before moving on. Defer UVX/Champion until the requested sequence reaches them; preserve other requested modes in the later plan.
3. Clean-Windows validation remains open. Do not repeat completed Linux/Wine checks without a new change or failure.

Commands:
```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --path game
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_progression.gd
python3 -m unittest discover -s tests -q
bash tools/build_windows_installer.sh
python3 tools/check_windows_installer.py --wine .tools/wine/root/usr/lib/wine/wine64 --prefix .tools/wine/test-prefix --installer build/TKoK-0.5.0-windows-x64-setup.exe --render
```

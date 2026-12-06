# TKoK continuation — version0.3.0 milestone complete, RPG active

Updated2026-12-06. The **base-difficulty/Windows-installer milestone is complete**. The larger standalone RPG and full mode system remain active and unfinished. Read this file before resuming; reconcile with git status/log. Do not restart old research or packaging work already completed.

## Objective and latest user direction

Build TKoK3.5.15 **English Version8e** as an offline standalone RPG for another Windows10/11 x64 computer, with no Godot/Python/Node/Warcraft/repository prerequisites. Intended modes: pure solo and one controlled hero with AI companions; both single-player.

User authorized removing Warcraft lobby/platform limitations: damage-type/native-event plumbing, loading codes, host/player-slot logic, network/server/account checks and analogous workarounds. Preserve meaningful builds, defenses, progression and challenge; make deliberate solo adaptations instead of globally nerfing difficulty. See `docs/standalone-decisions.md`.

**Latest user request:** “continue work and dont forget to add all difficultiez and modifierz like vx, uvx, champion, nomral, legendary, heartcore, nightmare etc”. The complete mode scope is now catalogued in `docs/difficulties.md` and `data/source/v8e/difficulties.json`. Only the four base difficulties are playable so far. Champion, Empowered Heartcore, VX/UVX, Task VX, Pioneer, Empowered Tower, Victorious General and build-test modes are NOT complete; do not treat the guide/catalog as their gameplay implementation.

**Subsequent clarification2026-12-06:** the user has personally played VX, UVX, Champion and Empowered Heartcore. Their existence in original TKoK is established; never ask the user to prove it or confuse “not ported yet” with “does not exist”. User explicitly permits deferring them while requiring a written eventual implementation plan. `docs/difficulties.md#required-implementation-plan` now contains that mandatory checklist and completion criteria, linked from the roadmap. Deeper web research found Broodmother VX/UVX and Empowered Heartcore guides plus indexed Champion Hydra/Tal'navi recordings; links and version limits are recorded there. Champion+VX is an observed named combination. Video metadata was inspected, not playback. Do not remove meaningful death/failure rules under the banner of removing Warcraft limitations. This research/planning clarification is complete; game code and0.3.0 artifacts are unchanged, full mode implementation remains active future work.

## Repository and publication

- Root `/home/vibehacker/My_stuff/vibe_coding/tkok`, branch `main`, remote `https://github.com/TsvetomirMihaylov/fav-sp-game.git`.
- This continuation began clean at pushed `ccabfe0` (Warrior/Spider combat + portable export). No preexisting user changes. The current milestone changes difficulty/session/save/UI/tests, source catalog/recovery tool, installer/build/check tools and docs. Check git status/log for final commit/push state; this handoff is saved with the milestone before publication.
- User previously authorized pushing. Already-read skill `/home/vibehacker/.codex/skills/github-local-auth/SKILL.md`; use `python3 /home/vibehacker/.codex/skills/github-local-auth/scripts/git-auth.py push origin HEAD:main`. Never print credentials.
- `.tools/`, `build/`, `.godot/`, maps/raw extraction stay ignored. Source code/docs/reviewed source artifacts are tracked. Windows binaries are local artifacts, not in Git.

## Current playable implementation

- Godot4.5.1 standard, GDScript compatibility renderer. Editor `.tools/godot/Godot_v4.5.1-stable_linux.x86_64`; `game/project.godot` version `0.3.0-difficulty`; main `game/main.tscn`.
- `game/scripts/main.gd`: offline title/new Warrior/Continue, base difficulty selector with enemy preview, scrollable challenge guide explicitly marking unfinished modes. WASD/arrows/ground click movement, click Spider to approach/autoattack, Q/button Shield Slam, R/button camp rest, HP/mana/stats/healthbars, orange windup telegraph, damage text. Escape/focus loss pauses all simulation. Fixed60Hz steps, maximum.25s catchup/frame. Defeat/retry menu, save-on-close with visible failure/quit-without-saving choice.
- `warrior_stats.gd`: level1 fixed Warrior build. Recovered substats `[11,11,11,1,2,1,1,2,1]`, native4/2/1 + derived6/1/0 => STR10/AGI3/INT1; HP238/mana108/AP18.225/armor6.86. Composition and `raw/(1+.01*armor)` are explicit standalone choices, not measured Warcraft snapshots. Crit/block/dodge present; final nonnegative damage truncation.
- `combat_session.gd`: one practice Spider, spawn(890,330), camp(230,340); speed275/range100/interval1.4/windup.5, acquire250/leash350; retreat is invulnerable and refills at home. Basic Warrior attack2…5+STR/range125/interval2/windup.55. Slam20+1.6AP, ±4.5% variance,10mana/3.5s cooldown/range140. Starting talent point assigned to Slam; no stun/stance/equipment/other talents. Moving cancels windup/autoattack but keeps target for Q. Rest within110 camp outside combat resets practice; retry has no reward/penalty.
- `difficulty_rules.gd`: Normal/Legendary/Heartcore/Nightmare Spider HP127/195/310/493. Source K8N bonus3.456/8.848/12.968/17.304; explicit A00L outgoing factors1/1.09/1.15/1.23. Two separate integer HP setters preserved. Hero stats unchanged. Difficulty survives Continue/rest/retry/leash. Source attack-speed bonus is not converted into cadence yet; keep this limitation explicit. Full details/provenance in `docs/difficulties.md` and `docs/combat-prototype.md`.
- `save_store.gd` schema3: identity/class/solo/location, stable difficulty ID, current health/mana/Slam cooldown/Spider-defeated. v1 migrates to Normal with fresh combat; v2 migrates to Normal retaining combat. Reads do not rewrite old files. Use `schema==1 or schema==2`, not `schema in [1,2]`: JSON numbers are floats and GDScript Array membership is type-sensitive (caught/fixed by tests). Unknown mode IDs rejected, not silently Normal. Derived stats rebuild once. Saves only alive/outside fight/no windup; autosave defers. Validated temp write/readback and previous valid backup, corruption recovery, future-version protection. `user://saves` = Windows `%APPDATA%\TKoK\saves`, Linux normally `~/.local/share/TKoK/saves`.
- Still NO campaign, boss, XP, loot, equipment, build choices, companions or collision/navigation. Placeholder scenery and actors have no physical collision. Do not treat practice retry/balance as final campaign rules.

## Windows delivery — completed milestone

- `game/export_presets.cfg`: Windows x64 release, separate PCK, no console wrapper, excludes tests/README. Unsigned; resource modification disabled. Custom templates in `.tools/godot/templates/`.
- `tools/export_windows.sh` creates explicit-five-file ZIP; `tools/build_windows_installer.sh` first exports fresh, then NSIS compiles with warnings as errors. `tools/windows_version.py` derives version from project config. `packaging/` includes player README/Godot MIT + third-party notices and `windows-installer.nsi`.
- NSIS per-user x64 setup defaults `%LOCALAPPDATA%\Programs\TKoK`, configurable directory, Start menu shortcuts, optional desktop shortcut, Windows Apps uninstall entry. Downgrade guard and executable-write preflight. Uninstaller removes explicit owned files/empty directories only, leaves saves and unrelated files. No system runtime download or administrator requirement.
- Current artifact `build/TKoK-0.3.0-windows-x64-setup.exe` (~24MB), SHA256 `5b9a11d4f7ffa8b6d2257218cce6262c0949c9409fb80718ce51aa416f5b696f`.
- Portable `build/TKoK-0.3.0-windows-x64.zip` (~33MB), SHA256 `1087d95ad697b3c685920eeee94398bc094181a7cf6a6588c7eb52623f50da38`. Both have SHA256 sidecars. Rebuild can change timestamps/digests.
- Official4.5.1 template archive `.tools/godot/export-templates-4.5.1.tpz` verified SHA256 `1998af37f1387684e2c211cdb483daf492fc64dc6b12096bddcdca25b6910c86`; selected Windows debug/release and Linux release binaries extracted.
- Local NSIS3.09 packages extracted `.tools/nsis/root`; compiler needs `NSISDIR=$PWD/.tools/nsis/root/usr/share/nsis` (build script handles fallback).
- Local Wine9 packages extracted `.tools/wine/root`. Relocation needed wineserver symlink→wineserver64, x64 zlib DLL beside x64 Wine DLLs, x86_64-{windows,unix} symlinks in usr/lib/wine, and copying x86_64-windows DLLs into disposable prefix/system32 before direct wineboot --update. Runtime details in `docs/windows-build.md`.
- Disposable Wine prefix `.tools/wine/test-prefix`, marked `.tkok-installer-test`. Never use personal prefix. Test disables winemenubuilder and replaces Wine Desktop→host symlink with local directory before removal tests. Final test leaves app uninstalled, sentinel saves/unrelated file inside prefix. No running task processes or pending approvals/questions.

## Checks performed

-42 Python source tests pass. New recovery tool checks exact map/script/ability fingerprints and reproduces reviewed difficulty setup/VX help/A00L fields.
- Godot import/parse passes. `test_combat.gd`, `test_saves.gd`, `test_difficulties.gd`, `test_shell.gd` pass. Tests cover damage/casts/windups/retreat/retry/seeded replay, v1/v2 migration and future-version/recovery/write failures, independent four-difficulty health/damage fixtures, actual hits and scaled reset, UI selection/Continue/retry.
- Linux rendered UI inspected: `/home/vibehacker/.cache/tkok-shell-{title,create,challenges,combat,world}.png`.
- **Installed Windows EXE/PCK executes under Wine9**, passes all four Godot suites, including rendered scene run. Corresponding screenshots under `.tools/wine/test-prefix/drive_c/users/vibehacker/AppData/Local/`. Wine emits Unicode NUL-conversion and screen_keep_on warnings, no test failure.
- `tools/check_windows_installer.py` completed install/payload/Start menu/registry checks, existing save+backup preservation, same-version reinstall, simulated-newer-version downgrade rejection, uninstall keeping saves/unrelated files. It uses in-place `_?=` uninstall and manually removes its own in-use EXE; normal temporary-copy/self-removal is NOT tested. PE x64 headers/ZIP CRC/exact file list passed; shell/Python syntax and `git diff --check` passed.
- **No clean Microsoft Windows10/11 run.** Remaining: interactive setup/desktop option, real Windows input/GPU/drivers, read-only/Unicode paths, locked-file errors, actual old-to-new upgrade, Windows Apps normal uninstaller self-removal. No code signing or external release upload yet.

## Difficulty source findings that must guide next work

- `UV` = Empowered Heartcore, NOT Ultra VX. Champion also uses BVD3 but is distinct. `VX` is an unrelated numeric constant elsewhere; do not use name matching as evidence.
- Base initializers59077–59176; K8N early-zone scaling48317–48440. Source abilityA00L (ACac) Cac1 ranks1…4=.09/.15/.23/.27, self targets.
- Champion: fixed hero level + boss selection, special balance/rewards. Empowered Heartcore UI levels2…6; GetEmpHCMultiplier1.70/2.30/2.80/3.30/3.80. Initial defaults WV1.8/XV.444 differ from explicit level2 selection; resolve deliberately. A5O/A6O scope damage by unit categories, not every hit.
- Task VX is non-Champion Heartcore story order/travel/World Level challenge. Tower is Nightmare with advanced eligibility and contextual multipliers. Pioneer is WL0 with progress-dependent level limits. Victorious General is a fresh-character run through The Twins VX. Setup ordering matters; do not allow arbitrary modifier combinations.
- VX/UVX are boss-specific objectives. Broodmother source help: preserve eggs; Nightmare Ultra VX also preserve hatchlings. Actual reward eligibility is more specific: HLE resets true, ordinary egg death invalidates it, scripted consumption suppresses that callback. At boss death Nightmare HME=`HOE>1 and HLE`; phase2 increments HOE, relevant add leaving arena setsHOE=-1. See `docs/rewards-v8e.md`; do not substitute help prose for the full state machine.

## Next concrete actions

1. **Gameplay first:** build the route/Broodmother encounter with source phases, eggs/hatchlings, aggro/reset and clear solo interactions. Add collision/navigation as needed while keeping current fight runnable.
2. Implement VX/UVX objective tracking and HUD with reset/abandon/kill/phase/arena events; apply source-defined reward eligibility only after victory. No achievements for merely selecting a difficulty.
3. Add build choices and Champion fixed-build boss selection, then Empowered Heartcore level rules; add equipment/reward/progression and canonical-save migrations needed by Task VX/Pioneer/Tower/General. Keep all catalogued modes in scope; do not treat their guide entries as finished.
4. Clean-Windows validation when an appropriate machine/VM is available; Wine success is useful but not that release gate. Improve/test installer failure behavior alongside real upgrade cases.
5. Add AI companions later with explicit role/party scaling. Multiplayer-dependent boss objectives need meaningful solo/companion adaptations, not copied human-slot gates.

## Source references and commands

Target map `maps/TKoK_Eastern-3515-8e.w3x`, SHA256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. Exact extraction `extracted/<hash>/raw/war3map.j` (191441 lines), script SHA256 `3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920`. An older release also exists; never use an ambiguous glob. Raw maps/assets ignored, reviewed `data/source/v8e` tracked.

Earlier research is preserved in `docs/mechanics-v8e.md`, `warrior-v8e.md`, `damage-hooks-v8e.md`, `rewards-v8e.md`, `progression-v8e.md`, `slice-units-v8e.md`, `native-damage-v8e.md` and their recovery tools/artifacts. Important limits: native XP table is not the save lookup curve; growth/fractional conversion order matters; Mandible is one of four possible Broodmother epics, not guaranteed; source event-global bugs/save-code loaders are no longer implementation gates. Pick explicit standalone rules where required and document them.

```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --path game
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_combat.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_saves.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_difficulties.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_shell.gd
python3 -m unittest discover -s tests -q
bash tools/build_windows_installer.sh
python3 tools/check_windows_installer.py --wine .tools/wine/root/usr/lib/wine/wine64 --prefix .tools/wine/test-prefix --installer build/TKoK-0.3.0-windows-x64-setup.exe --render
```

# TKoK continuation — 0.4.1 Broodmother spells, RPG active

Updated 2026-12-07. The Normal Broodmother spell milestone0.4.1, packaging and verification are complete. This handoff is saved in the milestone commit; check git status/log for publication state. The larger standalone RPG and full mode system remain unfinished. Read this file before resuming, then reconcile with actual git status/log; do not repeat completed research.

## Objective and decisions

Build TKoK 3.5.15 **English Version8e** as an offline standalone RPG for Windows 10/11 x64, requiring no development tools, Warcraft or repository on the player's computer. Intended modes are pure solo and one controlled hero with AI companions; both single-player.

User permits removing Warcraft-specific lobby/native damage-event plumbing, loading codes, host/player-slot/network/account constraints. Preserve meaningful builds, defenses, progression and challenge; make deliberate solo adaptations instead of blanket enemy nerfs. See `docs/standalone-decisions.md`.

**All original difficulties/modifiers remain required:** Normal, Legendary, Heartcore, Nightmare, VX, UVX, Champion, Empowered Heartcore, Task VX, Pioneer, Empowered Tower, Victorious General and build-test modes. User has played VX/UVX/Champion/Emp HC; existence is established, never ask for proof. User explicitly allows deferral provided there is a written mandatory implementation plan. `docs/difficulties.md#required-implementation-plan` contains the checklist, completion criteria and community references. A guide entry or objective-unit test does not complete a playable mode. Latest request: continue current work.

## Repository and publication

- Root `/home/vibehacker/My_stuff/vibe_coding/tkok`, branch `main`, remote `https://github.com/TsvetomirMihaylov/fav-sp-game.git`.
- Current continuation began clean at pushed `1a17de8` (Normal Broodmother0.4.0). Earlier commits: `fb57a0f` (required mode plan), `5e64ef9` base difficulties/installer, `ccabfe0` combat/export. All milestone changes belong to this continuation; no preexisting user changes. The implementation and this handoff are committed together; use git log/status to identify the resulting commit and upstream state.
- User previously authorized pushing. Already-read skill `/home/vibehacker/.codex/skills/github-local-auth/SKILL.md`; use `python3 /home/vibehacker/.codex/skills/github-local-auth/scripts/git-auth.py push origin HEAD:main`. Never print credentials.
- `.tools/`, `build/`, `.godot/`, maps/raw extraction remain ignored. Source code/docs/reviewed source artifacts are tracked; Windows binaries stay local, not in Git.

## Current implementation

- Godot 4.5.1 standard, GDScript compatibility renderer. Editor `.tools/godot/Godot_v4.5.1-stable_linux.x86_64`; `game/project.godot` version `0.4.1-spells`; entry `game/main.tscn`.
- Existing Warrior/Spider practice: title/create/Continue, four base difficulties, challenge guide, movement/targeting/basic attack/Q Slam, R camp rest, retreat, pause/focus loss, defeat/retry, local saves. Fixed 60Hz, maximum .25s catchup. Details `docs/combat-prototype.md`.
- `warrior_stats.gd`: level-one Warrior HP238/mana108/AP18.225/armor6.86; explicit standalone stat composition and armor resolver, not measured Warcraft snapshots. `difficulty_rules.gd`: Spider HP127/195/310/493. Source attack-speed bonus is not converted into cadence yet.
- `save_store.gd` schema3: identity/class/solo/location/difficulty/resources/Slam cooldown/Spider-defeated. v1→Normal fresh resources; v2→Normal preserve combat. Reads do not rewrite. Unknown IDs rejected; valid previous backup and future-version protection. Use `schema == 1 or schema == 2`, NOT membership in integer arrays: JSON numeric floats caused a previously fixed migration bug. Saves only alive/outside combat. Windows `%APPDATA%\TKoK\saves`, Linux normally `~/.local/share/TKoK/saves`.
- New `broodmother_phase.gd`: chronological source 35/35/5 scheduler; initial acid10/web15 then web11; eight eggs every .75s; adds every6s. Objective state: Normal intact eggs; Nightmare predicate `HOE>1 and HLE`, hatchling-death failure and exit score=-1. Later egg-phase entries increment score. Nightmare objective layer is tested but **Nightmare combat is not playable**.
- New `broodmother_session.gd`: **Normal-only** rehearsal with temporary Warrior2600HP/400mana/35armor/AP180/basic82…85 and3 potions. Boss4097HP/armor15, invulnerable egg phase, egg/add waves, hatching, melee windups, following acid/web projectiles, periodic poison, five-second root, retry/pause/abandon/victory cleanup and VX practice result. No XP/loot/records or save dependency.
- `broodmother_spells.gd` (new0.4.1): source1200-speed homing missiles. Acid has no solo initial splash, seven18.4 ticks over7s. Web selects1200-range/55-degree full cone, does32 impact+five19.2 ticks and5s root; return selects2000-radius, phase3 impact6.4/ticks3.84. Damage snapshots at impact, buff refresh replaces/restarts, last tick precedes expiry. Visible1s locked-facing/origin windup and suspended boss melee/movement are explicit solo adaptations. Return web has no added windup. Root allows attacks/Slam/potions; potion does not cleanse. 2D straight pursuit/fixed60Hz instead of native3D arc.
- `broodmother_practice.gd`: title-launched separate arena, controls, objective/phase HUD, code-drawn placeholders. Main hides its UI while practice runs. HUD shows acid/web timers; clipped orange cone and colored missiles show spell delivery. Scene tests prove entering/retrying/returning leaves journey bytes and backups untouched, and pause freezes missiles/windups/status clocks.
- Critical fidelity limits: uniform spawned-unit scaling120egg/165add/139hatchling is provisional; source egg current-life request5040 is not a recovered max HP. Training loadout is not a recovered level-eight build. Acid/web targeting, payloads, durations and periodic scheduling now follow traced source; windup, planar flight and direct spell-damage application remain standalone choices. Gear resistances/control immunities and companion splash rules are still unfinished. No physical collision/navigation or boss egg-laying route animation. Read **`docs/broodmother-prototype.md`** before describing fidelity.
- Full campaign, progression, gear/build choices, companions, full boss effects and advanced modes remain unfinished. Do not copy rehearsal balance into campaign state or claim full VX/UVX completion.

## Source evidence

Target map `maps/TKoK_Eastern-3515-8e.w3x`, SHA256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. Extraction `extracted/<hash>/raw/war3map.j` (191441 lines), script SHA256 `3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920`. An older release also exists; avoid ambiguous globs.

`tools/recover_broodmother_encounter.py` reproduces `data/source/v8e/broodmother_encounter.json`: fingerprints, selected boss/egg/add/hatchling unit fields, arena rectangles, function ranges/body hashes (WKR/V0R/CWV/CXV/CYV/VMR/VNR/VOR/VVR/V8R/V9R/WGR/WIR/WAR). Expanded0.4.1 fingerprints include I9N/OLM/OMM/KGN/WQT/XIL/D3U/D4U/CRV/CSV/CTV/CUV/CVV/E6O/FFO/BMN. Missile handlers dispatch AQG596/597 (D3U/D4U), NOT unrelated J6L callbacks at the same indexes. WQT tracks target position via inherited ASG88; source traces and damage table are in the encounter contract. Source-shaped arena is translated by(22624,1760); rendering flips Y. Normal eggs hatch two each, three after any egg death; previous hatchlings are removed without ordinary death callbacks. Invalid/uninitialized source HWE[0] spawn is deliberately replaced with one of four valid points.

Other research remains in `docs/{mechanics,warrior,damage-hooks,rewards,progression,slice-units,native-damage}-v8e.md` and corresponding artifacts/recovery tools. Native XP table is not save lookup; Mandible is one of four possible Broodmother epics, not guaranteed. Warcraft event-global/save-loader bugs are not development blockers.

Mode facts: `UV` means Empowered Heartcore, NOT Ultra VX. Champion also uses BVD3 but differs. Empowered HC levels2–6 use1.70/2.30/2.80/3.30/3.80; initial defaults differ and need deliberate resolution. Damage scopes vary by unit categories. Task VX is non-Champion Heartcore story order/travel/World Level; Tower is Nightmare with eligibility; Pioneer is WL0 with level limits; Victorious General is a fresh character through Twins VX. Setup ordering matters; do not allow arbitrary combinations.

## Validation and Windows delivery

- Linux Godot import/parse and all five suites pass: combat, saves, difficulties, shell, Broodmother. All42 Python source tests pass. Recovery/installer-checker Python compilation and `git diff --check` pass.
- Broodmother tests cover exact timelines, partitioned scheduling, eggs/adds/invulnerability/hatch counts, objective success/failure/reset, scripted Normal VX training win, cone edges/range, homing, source damage/tick counts, refresh/expiry, web avoidance/root/potions, lethal periodic damage, cleanup and scene pause/focus/retry/return/save isolation.
- Rendered Linux previews `/home/vibehacker/.cache/tkok-broodmother-{eggs,hatch,web,status}.png`; Wine previews `.tools/wine/test-prefix/drive_c/users/vibehacker/AppData/Local/tkok-broodmother-{eggs,hatch,web,status}.png`. Inspected. Windows preview revealed unsupported arrow glyphs; changed phase separators to slashes before final rebuild.
- Final0.4.1 build passed x64 PE/ZIP CRC/exact-five-file validation, all five installed Windows Godot suites under Wine9, install/payload/Start menu/registry checks, save+backup preservation, same-version reinstall, simulated downgrade rejection and uninstall preserving saves/unrelated files. Windows web-cone and active-status previews were inspected; labels and timers render correctly.
- `tools/build_windows_installer.sh` first exports fresh, then NSIS compiles warnings-as-errors. `tools/check_windows_installer.py --render` renders both shell and Broodmother tests against installed resources.
- Current output `build/TKoK-0.4.1-windows-x64-setup.exe` (~24MB), portable `build/TKoK-0.4.1-windows-x64.zip` (~33MB), SHA256 sidecars. Final setup SHA256 `55f038b37a4d7cb1dcf55d5a003d11123d3e75e9367b7a42741917bd7f038636`; ZIP SHA256 `faf39ae909afba85b55d51825c6bca88069c174b6fca05d509286206db490f14`. Sidecars verified. Do not test before the build process exits; incomplete NSIS output can fail installation with exit2.
- Per-user NSIS install defaults LocalAppData/Programs/TKoK, explicit files, shortcuts, registry uninstall, downgrade guard; saves stay separate. No admin/runtime download. Build outputs ignored, unsigned, no external binary upload.
- Tools: local NSIS `.tools/nsis/root/usr/bin/makensis`, Wine `.tools/wine/root/usr/lib/wine/wine64`, disposable marked prefix `.tools/wine/test-prefix`. Host Desktop symlink removed; winemenubuilder disabled by checker. Use this disposable prefix, never personal prefixes. Bootstrap details in `docs/windows-build.md`.
- **No clean Microsoft Windows run.** Remaining gate: interactive setup/desktop option, real input/GPU/drivers, read-only/Unicode paths, locked files, actual version upgrade, Windows Apps normal uninstaller self-removal. Checker uses in-place `_?=` uninstall and manually removes its own EXE.

## Current checkpoint and next actions

**0.4.1 milestone complete:** new spell module, scene/session integration, expanded Broodmother tests, recovery artifact and docs are implemented. Linux rendered Broodmother tests and all four existing suites plus42 Python tests pass. First rendered run exposed a test assumption (window could begin unfocused, so toggling unpaused it); test now initializes pause state explicitly before checking the toggle. This was a fixture issue, not a gameplay pause bug. Updated cone/status previews inspected.

Final Windows build and installer checker exited successfully. Evidence logs: ignored `build/windows-build.log` and `build/windows-check.log`. All five installed suites and install/reinstall/downgrade/uninstall checks passed under Wine; real Windows validation remains open. No running task processes, questions or approvals. Publication uses the already authorized helper above; check git status/upstream if resuming around the commit/push boundary. Do not rerun completed packaging checks without a new change or failure.

Next gameplay: collision/navigation and route/arena/return flow, replace training loadout with level/build/equipment systems, connect campaign state and reward records. Finish remaining resistances/control interactions. Then implement Nightmare combat and end-to-end UVX before exposing it for Broodmother. Champion fixed builds and Empowered HC levels follow; preserve all campaign-dependent modes in the mandatory plan. Companions later with explicit role/party scaling and meaningful solo adaptations.

Useful commands:
```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --path game
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_broodmother.gd
python3 -m unittest discover -s tests -q
bash tools/build_windows_installer.sh
python3 tools/check_windows_installer.py --wine .tools/wine/root/usr/lib/wine/wine64 --prefix .tools/wine/test-prefix --installer build/TKoK-0.4.1-windows-x64-setup.exe --render
```

# Windows0.8 smoke test — group combat and saved encounters

Build: `build/TKoK-0.8.0-windows-x64-setup.exe`. No Warcraft or development tools required. This is the P02 foundation milestone; equipment/talents and the public Broodmother encounter follow later.

1. Install and launch from Start. Continue an existing Normal journey, or create a test Warrior. New Warrior replaces the current journey; use a separate Windows account or keep a copy of `%APPDATA%\TKoK\saves` if needed.
2. Travel from Tol'Calm to Vormur Forest, then enter the herb glade at the northwest exit. Confirm two Gnoll Fighters are visible. Click each and check that selection follows your click. Ground click/WASD cancels attack; Q uses Slam.
3. Defeat one guard, escape the other and save at camp. Quit/relaunch/Continue. The defeated guard should stay dead, the survivor alive, and XP/gold unchanged by loading.
4. Defeat the survivor, then rest at the campfire. Both guards should return; your earned XP/gold remains. Save/Continue again to check the reset persists.
5. Check Escape/focus-loss pause and window resizing. Report the Windows version, failing step, expected/actual result and reproducibility. A test save or screenshot can help.

Real Windows10/11 execution: pending user QA. All12 Godot suites pass on Linux and against the installed Windows package under Wine;48 Python tests pass. Linux and Wine rendered group views inspected. Install/payload/shortcuts/registry, reinstall, downgrade rejection and save-preserving uninstall pass. ZIP CRC, exact-five-file payload and checksums pass. This smoke test is not a request to grind levels or prove boss balance.

Artifacts verified2026-12-20:

- Installer SHA256: `3d9564393d311334f22444473344807dab142ec6db56aa9afb6193f3a5e3bb10`.
- Portable ZIP SHA256: `6fea454d09ba0fac603b8d3f59cb9c6df8905c5ac272f7849cce48a26ef976d3`.
- Local ignored logs: `build/windows-build-0.8.log`, `build/windows-check-0.8.log`.

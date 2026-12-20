# Windows x64 prototype delivery

Pinned engine: Godot4.5.1 standard. `game/export_presets.cfg` exports a release Windows x64 executable with a separate PCK, excludes developer tests/README, and disables code signing and executable-resource modification. Version0.9.0 provides both a per-user NSIS installer and a portable ZIP. Target is Windows10/11 x64. The installed Windows executable has been exercised through Wine9 on Linux; clean Windows validation remains outstanding.

## Reproduce from Linux

Download the standard editor and export templates from the [official4.5.1 archive](https://godotengine.org/download/archive/4.5.1-stable/). Current local engine is `.tools/godot/Godot_v4.5.1-stable_linux.x86_64`. You can override that executable path with `TKOK_GODOT`.

The official `Godot_v4.5.1-stable_export_templates.tpz` is a ZIP archive. Its SHA256 from the release asset metadata is:

```text
1998af37f1387684e2c211cdb483daf492fc64dc6b12096bddcdca25b6910c86
```

Verify the archive against that digest, then extract `templates/windows_release_x86_64.exe` and `templates/windows_debug_x86_64.exe` into `.tools/godot/templates/`. The preset uses those custom template paths; global editor settings are not required. The downloaded archive is currently `.tools/godot/export-templates-4.5.1.tpz` and its fingerprint was verified before extraction.

```sh
bash tools/export_windows.sh
```

Outputs: `build/windows/TKoK.exe`, `TKoK.pck`, player README and Godot notices; `build/TKoK-0.9.0-windows-x64.zip` and its SHA256 sidecar. Build output/dependencies are ignored by Git. The script packages an explicit file list so stale development files are not included. It fails on missing templates or the wrong engine version. Godot notices in `packaging/` come from the pinned upstream LICENSE.txt/COPYRIGHT.txt.

Godot's [Windows exporter](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_windows.html) bundles project data with an optimized executable; the [command-line export interface](https://docs.godotengine.org/en/4.5/tutorials/editor/command_line_tutorial.html) is used by this script. The pack remains separate rather than embedded. No raw Warcraft assets or Python/Node tools are packaged.

## Build the installer

Install NSIS3.09+ with its standard includes, plugins and amd64-unicode stubs. The script prefers `makensis` on PATH, accepts `TKOK_MAKENSIS`, or uses the local extracted compiler below. NSISDIR must point to the matching data directory when relocating the compiler.

This machine uses Ubuntu packages extracted locally, with no system installation:

```sh
mkdir -p .tools/nsis/packages
(cd .tools/nsis/packages && apt-get download nsis nsis-common)
for tkok_deb in .tools/nsis/packages/*.deb; do
  dpkg-deb -x "$tkok_deb" .tools/nsis/root
done
bash tools/build_windows_installer.sh
```

The build script exports a fresh package first, then compiles `packaging/windows-installer.nsi` with warnings treated as errors. It writes `build/TKoK-0.9.0-windows-x64-setup.exe` (~24MB) and its SHA256 sidecar. The ZIP is ~33MB. Both names and the installer's Windows version derive from `game/project.godot` via `tools/windows_version.py`. Build outputs stay ignored, not pushed to Git.

The installer uses [NSIS per-user execution](https://nsis.sourceforge.io/Reference/RequestExecutionLevel) and [current-user shell folders](https://nsis.sourceforge.io/Reference/SetShellVarContext). Default destination is `%LOCALAPPDATA%\Programs\TKoK`; the folder can be changed. It includes game/runtime/data/notices, Start menu shortcuts, an optional desktop shortcut, a Windows Apps uninstall entry and the uninstaller. No administrator account is required. Close TKoK before updating or removing it. Setup rejects older versions when a newer registered installation exists; it checks an existing executable for write access before replacement.

Saves remain in `%APPDATA%\TKoK\saves`. Installation, reinstall and uninstall never write/delete that directory. Uninstall deletes explicit owned files and shortcuts, then removes empty directories; it never recursively deletes the chosen install folder. Unknown files remain. Local JSON replaces Warcraft loading codes, and no account/network/runtime download is needed on the player's machine. This is an unsigned prototype; code signing remains a separate release task.

## Checks completed

0.9 build/economy checkpoint verified2026-12-20: all16 game suites pass on Linux and against the installed Windows executable/PCK under Wine, including the earned preparation audit and rendered talent/equipment/supply screens.48 Python tests, import, package hashes/payload/ZIP CRC, install/reinstall/downgrade/save-preserving uninstall pass. [0.9 QA](qa-0.9.md) records artifacts and the short real-Windows checklist. P03 pacing/readiness remains active; public Broodmother entry is still absent.

P02/0.8 verified2026-12-20: all12 game suites pass against the installed Windows executable/PCK under Wine, including rendered group combat and earned-character boss contract tests. Install, reinstall, downgrade rejection, save/backup preservation and uninstall pass. ZIP CRC/payload equality and checksums pass; [0.8 QA](qa-0.8.md) records artifacts and the pending real-Windows checklist. The checker discovers all `game/tests/test_*.gd` suites.

On2026-12-08, both EXEs identified as x64 PE; ZIP CRCs and the exact five-file list passed. NSIS3.09 compiled without warnings. The installed Windows EXE/PCK boots under Wine9, and the external Godot combat/save/difficulty/scene/Broodmother/progression tests run against those packaged resources. The scene test also renders title/create/guide/combat/world previews and verifies selection, combat, pause, defeat/retry, save/continue and retained difficulty. An internal Broodmother fixture checks timed phases, egg/hatch behavior, a VX training win, following projectiles, periodic poison/root and their HUD timers, pause/retry/abandon and unchanged campaign saves. The progression suite checks earned XP/gold, level growth, allocation, migration and save failures. The public practice entry is removed; only Normal character creation is exposed. Campaign bosses and advanced modes remain unfinished. Wine emits Unicode NUL-conversion and screen-keep-on warnings; they did not fail the tests. This is a compatibility check, not execution on Microsoft's Windows kernel/drivers.

`tools/check_windows_installer.py` tests install, payload equality, Start menu links, uninstall registry entry, existing save/backup preservation, same-version reinstall, rejection of a simulated newer registered version, and removal while preserving an unrelated file. It requires an explicitly marked **disposable** Wine prefix. It disables host shortcut integration and replaces Wine's Desktop-to-host symlink with a local directory before uninstalling. It runs the uninstaller in place using `_?=` so it can wait; the test removes that in-use uninstaller executable itself. Normal uninstaller temporary-copy/self-removal remains a clean-Windows test item. Same-version reinstall covers replacement, not every future upgrade migration.

Local invocation after building:

```sh
python3 tools/check_windows_installer.py \
  --wine .tools/wine/root/usr/lib/wine/wine64 \
  --prefix .tools/wine/test-prefix \
  --installer build/TKoK-0.9.0-windows-x64-setup.exe --render
```

The ignored local Wine runtime was extracted from Ubuntu `wine64`, `libwine` and `libz-mingw-w64` packages. Its relocated bootstrap needed the x64 zlib DLL beside the Wine DLLs, a direct wineserver64 link, and copying x86_64-windows DLLs into the disposable prefix's system32 before running wineboot --update. A normal Wine installation can use its own freshly initialized test prefix instead. Create `.tkok-installer-test` inside that prefix to opt into destructive test-data replacement; never mark a personal prefix. The test only uses the current Unix user's Wine profile and requires its app/save paths to stay inside the prefix.

## Remaining clean-Windows checks

On a separate Windows10/11 x64 machine or VM without Godot/Warcraft/dev tools, verify interactive setup (including optional desktop shortcut), launch/input/rendering, all difficulties, complete combat, pause, defeat/retry, save recovery and schema1/2 migration, read-only installation directory, Unicode/spaced paths, locked-file upgrade/uninstall handling, actual old-to-new version upgrade, Windows Apps removal and normal uninstaller self-removal. Confirm saves remain usable after reinstall. Cross-export, Linux tests and Wine do not satisfy this release gate. Signing and release distribution are also pending.

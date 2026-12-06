# Windows x64 prototype export

Pinned engine: Godot4.5.1 standard. `game/export_presets.cfg` exports a release Windows x64 executable with a separate PCK, excludes developer tests/README, and disables code signing and executable-resource modification. The current portable package is **not an installer** and has not been run on a clean Windows machine. Target remains Windows10/11 x64.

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

Outputs: `build/windows/TKoK.exe`, `TKoK.pck`, player README and Godot notices; `build/TKoK-0.2.0-windows-x64.zip` and its SHA256 sidecar. Build output/dependencies are ignored by Git. The script packages an explicit file list so stale development files are not included. It fails on missing templates or the wrong engine version. Godot notices in `packaging/` come from the pinned upstream LICENSE.txt/COPYRIGHT.txt.

Godot's [Windows exporter](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_windows.html) bundles project data with an optimized executable; the [command-line export interface](https://docs.godotengine.org/en/4.5/tutorials/editor/command_line_tutorial.html) is used by this script. The pack remains separate rather than embedded. No raw Warcraft assets or Python/Node tools are packaged.

## Checks completed

The export succeeded on2026-12-06. ZIP CRCs and exact contents passed; the executable header identifies Windows PE x64. The same exported PCK boots without errors under Godot4.5.1 Linux release runtime in an isolated user-data directory. These checks cover packaging and resource loading; they do not execute the Windows binary.

## Remaining delivery checks

Successful cross-export and Linux gameplay tests do not establish Windows compatibility. On clean Windows10/11 x64, verify boot without Godot/Warcraft/dev tools, input/rendering, complete combat, pause, defeat/retry, saves/backups and version1 migration, read-only installation directory, and preserving user data across replacement of the portable folder.

Then add an installer with shortcuts/uninstaller and validate installation, upgrade and removal. Preserve `%APPDATA%/TKoK` by default. Code signing and release distribution remain separate decisions. Do not describe the current ZIP as an installed or Windows-validated release.

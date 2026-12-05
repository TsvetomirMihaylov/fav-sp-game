# TKoK standalone shell

Godot **4.5.1 standard**, GDScript, compatibility renderer. Open `project.godot` and run, or from the repository root:

```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --path game
```

The engine in `.tools/` is a local development dependency, not tracked. Obtain the pinned standard build from the [official archive](https://godotengine.org/download/archive/4.5.1-stable/). On another development computer, substitute its Godot executable. Players will eventually receive a packaged Windows game; this source project is not that installer.

Create a Warrior, move with WASD/arrows or left-click, press Escape to pause and F5 to save. Continue resumes name and position. The shell autosaves every 30 active seconds and saves on returning to the title or closing the window. Losing focus pauses movement. Starting a new Warrior replaces the active journey, with an explicit notice on the creation screen. If a close-time save fails, the game stays open with the error and offers quitting without saving.

The staging ground and actor are placeholders. There are no attacks, enemies, boss, inventory, XP or companion mode yet. Movement speed uses the recovered H003 value of 300, but pixel scale and movement feel are not original-runtime validated. Scenery does not have collision; movement is constrained to the area's bounds.

## Saves

`scripts/save_store.gd` stores plain versioned JSON at `user://saves/journey.json`, with a previous valid copy at `journey.backup.json`. With the configured custom user directory, this is `%APPDATA%/TKoK/saves` on Windows and normally `~/.local/share/TKoK/saves` on Linux. No Warcraft installation, account, network or save code is involved. See the [standalone contract](../docs/standalone-decisions.md) and [Godot data path documentation](https://docs.godotengine.org/en/4.5/tutorials/io/data_paths.html).

Version 1 stores only implemented state: schema version, name/class, solo mode and area/position. Combat/progression additions will require an explicit migration. Derived stats and engine handles do not belong in this file. Recovery prefers a valid primary; missing/corrupt primary uses the backup. Newer schema files are never silently downgraded. Save errors are visible and do not claim success.

## Verification

From the repository root:

```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --editor --quit
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_saves.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_shell.gd
python3 -m unittest discover -s tests -q
```

Run the shell check without `--headless` to exercise rendering and write title/world previews to the OS cache directory. Tests use unique temporary save folders and remove them; they never overwrite the player's journey. The shell test exercises scene creation, movement, pause, Save and Continue. The save test also covers malformed data, backup recovery, future-version protection and a real failed write. Validation so far is Linux-only; Windows export, installation and clean-machine save/recovery validation remain outstanding.

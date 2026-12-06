# TKoK combat prototype

Godot **4.5.1 standard**, GDScript, compatibility renderer. Open `project.godot` and run, or from the repository root:

```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --path game
```

The engine in `.tools/` is a local development dependency, not tracked. Obtain the pinned standard build from the [official archive](https://godotengine.org/download/archive/4.5.1-stable/). On another development computer, substitute its Godot executable. A portable Windows x64 export is available via [the build instructions](../docs/windows-build.md); it is not yet a Windows-validated installer.

Create a Warrior or Continue. Click the Spider to approach and auto-attack; WASD/arrows or a ground click cancel your windup and move. Q/button uses Shield Slam (10 mana, 3.5-second cooldown). Move outside the orange circle before the Spider hits. Escape pauses; F5 saves outside combat. R/button near the campfire restores resources and resets the practice encounter. Defeat offers retry at camp or return to title. Losing focus pauses simulation.

This is a practice fight with a fixed starting Warrior build. There is no XP, loot, boss, equipment management or companion mode yet. Scenery and actors do not have physical collision; movement is bounded. See [source inputs and provisional combat rules](../docs/combat-prototype.md), including the explicit armor/starting-stat composition. Starting a new Warrior replaces the active journey with a notice on the creation screen.

## Saves

`scripts/save_store.gd` stores plain versioned JSON at `user://saves/journey.json`, with a previous valid copy at `journey.backup.json`. With the configured custom user directory, this is `%APPDATA%/TKoK/saves` on Windows and normally `~/.local/share/TKoK/saves` on Linux. No Warcraft installation, account, network or save code is involved. See the [standalone contract](../docs/standalone-decisions.md) and [Godot data path documentation](https://docs.godotengine.org/en/4.5/tutorials/io/data_paths.html).

Version2 stores name/class, solo mode, area/position, current HP/mana, remaining Shield Slam cooldown and the Spider-defeated flag. Version1 shell saves migrate in memory, retaining identity/position with fresh resources. Derived stats rebuild once and engine handles are never saved. Saving is blocked during an active/retreating fight or after defeat. Autosave waits until combat ends; closing with an unsuccessful save offers quitting without saving. Outside combat, resources and victory survive Continue, preventing a free refill/reset. Future progression additions will need migrations. Recovery prefers a valid primary; missing/corrupt primary uses the backup. Newer schema files are never silently downgraded. Save errors are visible and do not claim success.

## Verification

From the repository root:

```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --editor --quit
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_combat.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_saves.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_shell.gd
python3 -m unittest discover -s tests -q
```

Run the shell check without `--headless` to exercise rendering and write title/combat/world previews to the OS cache directory. Tests use unique temporary save folders and remove them; they never overwrite the player's journey. The scene test exercises creation, movement, a complete won fight, pause, Save and Continue. The combat test checks stats/formulas, windups, cast rejection, movement avoidance, leash/reset, death/retry and seeded determinism. The save test also covers malformed data, backup recovery, future-version protection and a real failed write. Gameplay validation so far is Linux-only. Windows cross-export succeeds and the exported PCK boots under the matching Linux release runtime; Windows execution, installation and clean-machine save/recovery validation remain outstanding.

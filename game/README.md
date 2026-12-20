# TKoK combat prototype

Godot **4.5.1 standard**, GDScript, compatibility renderer. Open `project.godot` and run, or from the repository root:

```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --path game
```

The engine in `.tools/` is a local development dependency, not tracked. Obtain the pinned standard build from the [official archive](https://godotengine.org/download/archive/4.5.1-stable/). On another development computer, substitute its Godot executable. Windows x64 installer and portable ZIP builds are available via [the build instructions](../docs/windows-build.md). Wine checks pass; clean Windows validation remains outstanding.

Create a level-one Warrior on Normal or Continue an existing Normal journey. Click an enemy to approach and auto-attack; WASD/arrows or ground click cancels your windup and moves. Q uses Shield Slam. R near the campfire restores resources and repopulates the encounter. C opens the character screen: spend the four attribute points earned each level outside combat. Hover an attribute for its effects. Escape pauses; F5 saves outside combat. Focus loss pauses simulation.

Ordinary kills grant XP and gold and autosave the reward with the defeated enemy. Current development growth ends at level10. T opens talents; Q/1/2/3 activate learned Slam/Charge/Bellow/Whirlslash. Early camp talent resets are free and preserve missing resources. Recovery at camp retains earned progression. Click people and exits to approach and interact, or press E nearby. J opens the quest journal. Start with the Royal Guard in Tol'Calm; the four opening quests lead through the forest to Vormur Temple and back. Priest Thadious offers six herb samples; after restoring the portal, accept the Cleric's Proving Your Worth mission to unlock the cave nursery and Priest Jarod's five-egg quest. Samples persist and support partial turn-ins; rewards require levels3/6. I opens equipment and supply inventory. Buy gear and supplies at the Tol'Calm outfitter; ordinary enemies can drop gear. Keys4/5/6 use health/mana potions and Spirit elixir. Rest and Continue preserve consumed supplies and their cooldowns. Preparation pacing, the full route and campaign Broodmother integration remain unfinished. See [the campaign contract](../docs/campaign.md).

The user does not want a separate practice mode. Its title entry has been removed. Development completes each boss on Normal, Legendary and Heartcore before moving to the next boss; UVX and Champion follow. Other difficulty saves are preserved and report that their campaign support is still unavailable.

## Saves

`scripts/save_store.gd` stores plain versioned JSON at `user://saves/journey.json`, with a previous valid copy at `journey.backup.json`. With the configured custom user directory, this is `%APPDATA%/TKoK/saves` on Windows and normally `~/.local/share/TKoK/saves` on Linux. No Warcraft installation, account, network or save code is involved. See the [standalone contract](../docs/standalone-decisions.md) and [Godot data path documentation](https://docs.godotengine.org/en/4.5/tutorials/io/data_paths.html).

Development schema10 adds owned supplies and persistent potion/elixir timers; schema9 adds equipment ownership. Schema8 adds talents and skill cooldowns; schema7 migration spends the initial point on the already-learned Slam. Pure solo has no threat or taunts; Improved Charge grants damage and ordinary-target control. See [Warrior build details](../docs/warrior-build.md).

Version7 adds per-actor defeat/reward receipts and spawn cycles. Partial group clears survive Continue; rest/recovery commits a new cycle before respawning. Schema6 cleared areas migrate as fully cleared without extra rewards. The herb glade now has two individually selectable Gnolls.

Version6 adds persistent pickup/delivery state, collection quests and two areas; version5 journeys retain their existing progress. Version5 adds saved quest stages and defeated enemies per area. Versions1–4 migrate without retroactive quest rewards; version4 preserves earned progression. Version4 stored name/class, solo mode, difficulty, area/position, HP/mana, Slam cooldown, the defeated enemy, XP, gold, kill count and allocated attributes. Versions1–3 receive fresh progression without retroactive rewards. Version3 difficulty and combat state are retained; unsupported non-Normal journeys are preserved until their campaign support is ready. Version1 shell saves migrate in memory to Normal, retaining identity/position with fresh resources. Version2 combat saves also become Normal and retain their resources/cooldown/victory. Derived stats rebuild once and engine handles are never saved. Saving is blocked during an active/retreating fight or after defeat. Autosave waits until combat ends; closing with an unsuccessful save offers quitting without saving. Outside combat, resources and victory survive Continue, preventing a free refill/reset. Future progression additions will need migrations. Recovery prefers a valid primary; missing/corrupt primary uses the backup. Newer schema files are never silently downgraded. Save errors are visible and do not claim success.

## Verification

From the repository root:

```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --editor --quit
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_combat.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_difficulties.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_saves.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_shell.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_broodmother.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_progression.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_campaign.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_gathering.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_actors.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_navigation.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_effects.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_encounters.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_talents.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_equipment.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_supplies.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_preparation.gd
python3 -m unittest discover -s tests -q
```

Run the shell check without `--headless` to exercise rendering and write title/combat/world previews to the OS cache directory. Tests use unique temporary save folders and remove them; they never overwrite the player's journey. The scene test exercises creation, movement, a complete won fight, pause, Save and Continue. The combat test checks stats/formulas, windups, cast rejection, movement avoidance, leash/reset, death/retry and seeded determinism. The save test also covers malformed data, backup recovery, future-version protection and a real failed write. The difficulty test checks independent health/damage fixtures and scaled camp/leash resets. The installed Windows executable/PCK also passes these tests under Wine, including a rendered scene run. Installation, reinstall, downgrade rejection and save-preserving removal are exercised by `tools/check_windows_installer.py`; this is not clean Windows10/11 validation.

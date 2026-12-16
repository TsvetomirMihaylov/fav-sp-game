extends SceneTree

const SaveStore = preload("res://scripts/save_store.gd")
var failures := 0
var folder: String
var store: RefCounted

func _initialize() -> void:
	folder = OS.get_cache_dir().path_join("tkok-save-tests-%s" % Time.get_ticks_usec())
	store = SaveStore.new(folder)
	check(not store.load_game().ok, "missing save")
	var state := SaveStore.new_character("  Ирина  ")
	check(store.save_game(state).ok, "first save")
	check(store.load_game().data.hero.name == "Ирина", "Unicode name round-trip")
	state.location.x = 700.0
	check(store.save_game(state).ok, "replace existing save")
	check(store.load_game().data.location.x == 700.0, "position round-trip")
	state.combat.health = 120.0
	state.combat.mana = 25.0
	state.combat.slam_remaining = 2.25
	state.combat.spider_defeated = true
	check(store.save_game(state).ok, "combat snapshot saves")
	check(store.load_game().data.combat == state.combat, "resources, cooldown and victory round-trip")
	# Reset the primary so the next backup expectation remains the initial location.
	state.location.x = 270.0
	check(store.save_game(state).ok, "reset backup fixture")
	state.location.x = 700.0
	check(store.save_game(state).ok, "rotate backup fixture")
	write_raw("journey.json", "{broken")
	var recovered: Dictionary = store.load_game()
	check(recovered.ok and recovered.recovered and recovered.data.location.x == 270.0, "corrupt primary recovers previous position")
	check(store.save_game(state).ok, "save after recovery")
	write_raw("journey.json", "{broken again")
	check(store.load_game().data.location.x == 270.0, "corruption never rotates over valid backup")
	DirAccess.remove_absolute(folder.path_join("journey.json"))
	check(store.load_game().recovered, "missing primary recovers backup")
	write_raw("journey.json", JSON.stringify({"schema_version": 99}))
	check(store.load_game().kind == "newer", "future schema does not fall back")
	check(not store.save_game(state).ok, "future schema cannot be overwritten")
	check(JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("journey.json"))).schema_version == 99, "future save preserved")
	DirAccess.remove_absolute(folder.path_join("journey.json"))
	check(store.save_game(state).ok, "restore valid save for validation checks")
	for broken in [null, [], {}, {"schema_version": true}, {"schema_version": 1, "hero": []}]:
		check(not SaveStore.validate(broken).is_empty(), "malformed structure rejected")
	for value in [INF, NAN, -1.0, 1200.0, "400"]:
		var invalid := state.duplicate(true)
		invalid.location.x = value
		check(not store.save_game(invalid).ok, "invalid coordinates rejected")
	check(store.load_game().data.location.x == 700.0, "rejected saves leave old state intact")
	var invalid_name := state.duplicate(true)
	invalid_name.hero.name = " "
	check(not store.save_game(invalid_name).ok, "empty name rejected")
	# A directory at the temporary-file path forces an actual write failure.
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	check(not store.save_game(state).ok, "write failure is reported")
	check(store.load_game().data.location.x == 700.0, "write failure preserves primary")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	var legacy := {"schema_version": 1, "hero": {"name": "Old Warrior", "class_id": "warrior"},
		"mode": "solo", "location": {"area_id": "prototype_camp", "x": 400, "y": 300}}
	write_raw("journey.json", JSON.stringify(legacy))
	var migrated: Dictionary = store.load_game()
	check(migrated.ok and migrated.data.schema_version == SaveStore.VERSION and migrated.data.difficulty == "normal", "version1 migrates to Normal")
	check(migrated.data.hero.name == "Old Warrior" and migrated.data.location.x == 400, "migration preserves identity and position")
	check(migrated.data.combat == SaveStore.fresh_combat(), "migration supplies fresh encounter only")
	check(JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("journey.json"))).schema_version == 1, "reading does not rewrite legacy file")
	var combat_save := state.duplicate(true)
	combat_save.schema_version = 2
	combat_save.erase("difficulty")
	write_raw("journey.json", JSON.stringify(combat_save))
	var upgraded: Dictionary = store.load_game()
	check(upgraded.ok and upgraded.data.difficulty == "normal" and upgraded.data.combat == state.combat, "version2 preserves combat progress and adds Normal")
	check(JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("journey.json"))).schema_version == 2, "reading does not rewrite version2")
	for difficulty in [null, "ultra_vx", "champion", "", 1]:
		var bad := state.duplicate(true)
		bad.difficulty = difficulty
		check(not store.save_game(bad).ok, "unsupported difficulty rejected without downgrading")
	for difficulty in ["normal", "legendary", "heartcore", "nightmare"]:
		state.difficulty = difficulty
		check(store.save_game(state).ok and store.load_game().data.difficulty == difficulty, "difficulty survives save/load")
	for key in ["health", "mana", "slam_remaining"]:
		var bad := state.duplicate(true)
		bad.combat[key] = INF
		check(not store.save_game(bad).ok, "nonfinite combat fields rejected")
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)
	if failures == 0:
		print("PASS: standalone save round-trip, recovery, validation, version and write-failure checks")
	quit(0 if failures == 0 else 1)

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error(description)

func write_raw(file_name: String, text: String) -> void:
	var file := FileAccess.open(folder.path_join(file_name), FileAccess.WRITE)
	file.store_string(text)
	file.close()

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

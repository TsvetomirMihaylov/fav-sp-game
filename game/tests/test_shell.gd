extends SceneTree

const MainScene = preload("res://main.tscn")
const SaveStore = preload("res://scripts/save_store.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var folder := OS.get_cache_dir().path_join("tkok-shell-tests-%s" % Time.get_ticks_usec())
	var game := MainScene.instantiate()
	game.store = SaveStore.new(folder)
	root.add_child(game)
	await process_frame
	check(game.menu.visible and not game.playing, "boots to offline title")
	await capture("title")
	game._create_menu()
	game.name_input.text = "Mira"
	game._begin_game()
	check(game.playing and not game.menu.visible, "create character enters world")
	game.destination = Vector2(700, 400)
	game._process(0.5)
	check(game.actor.distance_to(Vector2(270, 380)) > 100, "movement advances character")
	game._pause_game()
	var stopped: Vector2 = game.actor
	game._process(1.0)
	check(game.actor == stopped, "pause freezes movement")
	game._save_and_title()
	check(not game.playing, "save returns to title")
	game._continue_game()
	check(game.state.hero.name == "Mira" and game.actor == stopped, "continue restores character and position")
	game.set_process(false)
	await process_frame
	await capture("world")
	game.queue_free()
	await process_frame
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)
	if failures == 0:
		print("PASS: offline title, character creation, movement, pause, save and continue")
	quit(0 if failures == 0 else 1)

func capture(screen: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := OS.get_cache_dir().path_join("tkok-shell-%s.png" % screen)
		check(image.save_png(path) == OK, "rendered preview saved")
		print("Preview: ", path)

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error(description)

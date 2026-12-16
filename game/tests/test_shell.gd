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
	game.set_process(false) # Tests own simulation time, including rendered runs.
	check(game.menu.visible and not game.playing, "boots to offline title")
	check(not game.menu_items.get_children().any(func(node): return node is Button and node.text.to_lower().contains("practice")), "title has no practice entry")
	await capture("title")
	game._challenge_guide()
	await process_frame
	await capture("challenges")
	game._show_title()
	game._create_menu()
	game.name_input.text = "Mira"
	await process_frame
	await capture("create")
	game._begin_game()
	var fixture: Dictionary = game.state.duplicate(true)
	fixture.location.area_id = "prototype_camp"
	fixture.combat = SaveStore.fresh_combat()
	game._enter_game(fixture)
	check(game.playing and not game.menu.visible, "create character enters world")
	game.destination = Vector2(700, 400)
	for i in range(30):
		game._process(1.0 / 60.0)
	check(game.actor.distance_to(Vector2(270, 380)) > 100, "movement advances character")
	game._pause_game()
	var stopped: Vector2 = game.actor
	game._process(1.0)
	check(game.actor == stopped, "pause freezes movement")
	game._save_and_title()
	check(not game.playing, "save returns to title")
	game._continue_game()
	check(game.state.hero.name == "Mira" and game.actor == stopped, "continue restores character and position")
	# Exercise the UI commands against the actual session, with fixed test RNG.
	game.combat.rng.seed = 123
	game.combat.stats.crit_chance = 0
	game.actor = Vector2(780, 330)
	game.destination = game.actor
	game._command_click(game.combat.spider_position)
	game._cast_slam()
	check(game.combat.spider_health < 127 and game.combat.mana < 100, "Q command deals damage and spends mana")
	check(not game._save_game(), "active fight cannot be saved")
	game._pause_game()
	var cooldown: float = game.combat.slam_remaining
	var spider: Vector2 = game.combat.spider_position
	game._process(1)
	check(game.combat.slam_remaining == cooldown and game.combat.spider_position == spider, "pause freezes enemy and cooldown")
	game._resume_game()
	for i in range(12):
		game._process(1.0 / 60.0)
	await process_frame
	await capture("combat")
	for i in range(1500):
		if game.combat.spider_health <= 0:
			break
		game._process(1.0 / 60.0)
	check(game.combat.spider_health <= 0 and game.combat.health > 0, "player can defeat the opening enemy")
	game._save_and_title()
	game._continue_game()
	check(game.combat.spider_health == 0 and game.combat.health < game.combat.stats.max_health, "victory and resource damage survive save/load")
	game.set_process(false)
	await process_frame
	await capture("world")
	game._retry()
	game.actor = Vector2(800, 330)
	game.destination = game.actor
	game.combat.health = 1
	game.combat.stats.dodge_chance = 0
	game.combat.stats.block_chance = 0
	for i in range(60):
		game._process(1.0 / 60.0)
	check(game.paused and game.menu.visible and game.combat.health == 0, "defeat opens retry menu")
	game._retry()
	check(not game.paused and not game.menu.visible and game.combat.health == 238 and game.actor == Vector2(270, 380), "retry returns a living hero to camp")
	game._save_and_title()
	var old := SaveStore.new_character("Nightmare Warrior", "nightmare")
	check(game.store.save_game(old).ok, "legacy difficulty fixture")
	game._continue_game()
	check(not game.playing and game.status.text.contains("preserved"), "unsupported campaign difficulty is explicit and preserved")
	check(game.store.load_game().data.difficulty == "nightmare", "unsupported save is never silently downgraded")
	game.queue_free()
	await process_frame
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)
	if failures == 0:
		print("PASS: title, movement, combat, pause, victory and save/continue")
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

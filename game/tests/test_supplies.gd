extends SceneTree
const Supplies = preload("res://scripts/supplies.gd")
const Store = preload("res://scripts/save_store.gd")
const Build = preload("res://scripts/character_build.gd")
const Run = preload("res://scripts/encounter_run.gd")
const MainScene = preload("res://main.tscn")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var stats := {"max_health": 300.0, "max_mana": 100.0}
	var owned := {"health": 2, "mana": 2, "spirit": 2}
	var resources := {"health": 100.0, "mana": 0.0, "supplies": Supplies.timers()}
	check(Supplies.use("health", owned, resources, stats).is_empty() and resources.health == 225 and owned.health == 1, "health potion restores125 and consumes one")
	check(not Supplies.use("mana", owned, resources, stats).is_empty() and owned.mana == 2, "health locks mana potion too")
	resources.mana = Supplies.step(15, resources.supplies, resources.mana, 100)
	check(Supplies.use("mana", owned, resources, stats).is_empty() and resources.mana == 65 and resources.supplies.potion == 24, "mana restores65 with shared24s lock")
	check(Supplies.use("spirit", owned, resources, stats).is_empty(), "elixir has separate cooldown group")
	resources.mana = 0
	resources.mana = Supplies.step(2.9, resources.supplies, resources.mana, 100)
	check(resources.mana == 0, "elixir does not tick early")
	resources.mana = Supplies.step(.1, resources.supplies, resources.mana, 100)
	check(resources.mana == 4 and is_equal_approx(resources.supplies.spirit_remaining, 597), "Spirit ticks2 plus2percent current max mana every3s")
	check(not Supplies.use("spirit", owned, resources, stats).is_empty() and owned.spirit == 1, "elixir native15s cooldown respected")
	Supplies.step(12, resources.supplies, 0, 100)
	check(Supplies.use("spirit", owned, resources, stats).is_empty() and resources.supplies.spirit_remaining == 600, "refresh replaces duration without stacking")
	var boundary := Supplies.timers()
	boundary.spirit_remaining = 3.0
	boundary.spirit_tick = 3.0
	check(Supplies.step(3, boundary, 0, 200) == 6 and boundary.spirit_remaining == 0 and boundary.spirit_tick == 0, "last tick precedes expiry and samples current max mana")
	for bad in [-1, 1.5, INF, "1", 100]:
		var invalid := Supplies.stacks()
		invalid.health = bad
		check(not Supplies.valid_stacks(invalid), "invalid stack rejected")
	var invalid_time := Supplies.timers()
	invalid_time.spirit_remaining = 20
	check(not Supplies.valid_timers(invalid_time), "active elixir requires its next-tick timer")
	var folder := OS.get_cache_dir().path_join("tkok-supplies-%s" % Time.get_ticks_usec())
	var store := Store.new(folder)
	var game := MainScene.instantiate()
	game.store = store
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var data := Store.new_character("Supply transaction fixture")
	data.location.x = 580
	data.location.y = 190
	data.progression.gold = 200 # Fault/persistence fixture; earned gold acquisition is tested separately.
	data.combat.health = 100
	data.combat.mana = 10
	check(store.save_game(data).ok, "supply fixture saves")
	game._enter_game(data)
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._buy_supply("health")
	check(game.state.progression.supplies.health == 0 and game.state.progression.gold == 200, "failed supply purchase spends nothing")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	game._buy_supply("health")
	game._buy_supply("health")
	game._buy_supply("mana")
	game._buy_supply("spirit")
	check(game.state.progression.gold == 88 and game.state.progression.supplies == {"health": 2, "mana": 1, "spirit": 1}, "source prices and owned stacks")
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._use_supply("health")
	check(game.combat.health == 100 and game.state.progression.supplies.health == 2 and game.combat.supply_timers.potion == 0, "failed safe-area use neither heals nor consumes")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	game._use_supply("health")
	check(game.combat.health == 225 and game.state.progression.supplies.health == 1, "successful use commits resources and depletion")
	game._use_supply("spirit")
	game._save_and_title()
	game._continue_game()
	check(game.combat.supply_timers.potion == 15 and game.combat.supply_timers.spirit_remaining == 600 and game.state.progression.supplies.spirit == 0, "Continue preserves timers and consumed stack")
	game._pause_game()
	game._process(3)
	check(game.combat.supply_timers.spirit_remaining == 600, "pause freezes buff and cooldown time")
	game._resume_game()
	game.actor = game.combat.CAMP
	game._rest()
	check(game.combat.supply_timers.potion == 15 and game.combat.supply_timers.spirit_remaining == 600 and game.state.progression.supplies.health == 1, "rest neither resets potion lock nor replenishes supplies")
	game._use_supply("mana")
	check(game.state.progression.supplies.mana == 1, "rest cannot bypass shared potion lock")
	# Mid-combat consumption stays in the same pending transaction as outcomes.
	var combat_data: Dictionary = game.state.duplicate(true)
	combat_data.location.area_id = "prototype_camp"
	combat_data.combat.spider_defeated = false
	combat_data.combat.health = 100
	combat_data.combat.supplies.potion = 0
	check(store.save_game(combat_data).ok, "combat entry fixture saved")
	game._enter_game(combat_data)
	game.combat.primary.phase = "chasing"
	game.combat.apply_effect("hero", "save_gate", 5, {"physical_reduction": .1})
	game._use_supply("health")
	check(game.combat.health == 225 and game.state.progression.supplies.health == 0 and store.load_game().data.progression.supplies.health == 1, "combat use is pending with prior complete disk state intact")
	game._use_supply("health")
	check(game.state.progression.supplies.health == 0, "depleted stack cannot be reused")
	game.combat.health = 0
	game._defeat_menu()
	game._retry()
	check(game.state.progression.supplies.health == 0 and game.combat.supply_timers.potion == 15 and store.load_game().data.progression.supplies.health == 0, "death recovery commits consumption and preserves cooldown")
	var migration := Store.new_character("Legacy")
	migration.schema_version = 9
	migration.progression.erase("supplies")
	migration.combat.erase("supplies")
	var upgraded: Dictionary = Store.migrate(migration)
	check(Store.validate(upgraded).is_empty() and upgraded.progression.supplies == Supplies.stacks(), "schema9 migration grants no consumables")
	# Earned internal boss can use owned supplies; training potions stay inaccessible.
	var entry := Store.new_character("Boss supply fixture")
	entry.progression.supplies.health = 1
	entry.combat.health = 50
	var run := Run.new()
	check(run.enter(entry, 55) and run.session.use_supply("health"), "earned boss consumes owned supply")
	check(run.session.health == 175 and run.session.owned_supplies.health == 0 and run.session.potions == 0, "owned healing has source amount and no free training stock")
	run.session.engage()
	run.session.strike(0, 100000)
	var returned := run.return_character()
	check(returned.progression.supplies.health == 0 and returned.combat.supplies.potion == 15 and Store.validate(returned).is_empty(), "victory returns depleted supplies and remaining cooldown")
	if DisplayServer.get_name() != "headless":
		game._enter_game(data)
		game._shop_menu()
		await RenderingServer.frame_post_draw
		var preview := OS.get_cache_dir().path_join("tkok-supplies-shop.png")
		check(root.get_texture().get_image().save_png(preview) == OK, "supplies shop preview")
		print("Preview: ", preview)
		game._resume_game()
		game.state.progression.supplies = {"health": 99, "mana": 99, "spirit": 99}
		game.combat.supply_timers = {"potion": 24.0, "elixir": 15.0, "spirit_remaining": 600.0, "spirit_tick": 3.0}
		game._update_hud()
		await RenderingServer.frame_post_draw
		preview = OS.get_cache_dir().path_join("tkok-supplies-hud.png")
		check(root.get_texture().get_image().save_png(preview) == OK, "supplies HUD preview")
		print("Preview: ", preview)
	game.queue_free()
	await process_frame
	for name in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)
	print("PASS: purchased supplies, shared cooldown, periodic elixir, atomic use, pause/rest/death/Continue and earned boss ownership" if failures == 0 else "FAIL: supplies")
	quit(failures)

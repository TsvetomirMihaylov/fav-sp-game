extends SceneTree

const Progress = preload("res://scripts/progression.gd")
const Build = preload("res://scripts/character_build.gd")
const Stats = preload("res://scripts/warrior_stats.gd")
const Store = preload("res://scripts/save_store.gd")
const MainScene = preload("res://main.tscn")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error(description)

func _run() -> void:
	var canonical := Progress.fresh()
	canonical.xp = 30
	var before := canonical.duplicate(true)
	var rebuilt := Build.stats(canonical)
	check(rebuilt.max_health == 250, "canonical XP determines level-two health")
	rebuilt.max_health = 99999
	check(Build.stats(canonical).max_health == 250, "mutated derived totals cannot contaminate the next rebuild")
	check(canonical == before, "stat rebuild leaves saved progression untouched")
	for fixture in [[0, 1], [29, 1], [30, 2], [114, 2], [115, 3], [960, 7], [961, 8]]:
		check(Progress.level(fixture[0]) == fixture[1], "level boundary %d" % fixture[0])
	check(Stats.starting().max_health == 238, "level-one baseline unchanged")
	var level_two := Stats.starting(2)
	check(level_two.strength == 12 and level_two.agility == 4 and level_two.intellect == 2, "level-two CWL growth and native-attribute increments")
	check(level_two.max_health == 250 and is_equal_approx(level_two.armor, 8.78), "level-two health and armor rebuilt once")
	check(Progress.spider_reward(1, 1.0) == {"xp": 5, "gold": 2}, "level-one source reward fixture")
	check(Progress.spider_reward(8, 1.0) == {"xp": 1, "gold": 2}, "overleveled XP is reduced")
	var capped := Progress.fresh()
	capped.xp = Progress.XP_FLOORS[-1] - 1
	check(Progress.apply_spider_kill(capped, 1.2).xp == 1 and capped.xp == Progress.XP_FLOORS[-1], "current level cap clamps award")
	check(Progress.apply_spider_kill(capped, 1.2).xp == 0 and capped.gold == 4, "gold continues at XP cap")
	for bad in [{}, {"xp": -1}, null, []]:
		check(not Progress.valid(bad), "malformed progress rejected")
	for field in ["xp", "gold", "spider_kills"]:
		for value in [-1, INF, 1.5, "5"]:
			var invalid := Progress.fresh()
			invalid[field] = value
			check(not Progress.valid(invalid), "invalid count rejected")
	var invalid := Progress.fresh()
	invalid.allocated[0] = 1
	check(not Progress.valid(invalid), "cannot spend unearned attributes")
	invalid = Progress.fresh()
	invalid.allocated.resize(8)
	check(not Progress.valid(invalid), "allocation vector length checked")
	var folder := OS.get_cache_dir().path_join("tkok-progression-tests-%s" % Time.get_ticks_usec())
	var store := Store.new(folder)
	var legacy := Store.new_character("Legacy", "heartcore")
	legacy.schema_version = 3
	legacy.erase("progression")
	legacy.combat.spider_defeated = true
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder.path_join("journey.json")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	var original := FileAccess.get_file_as_bytes(path)
	var migrated: Dictionary = store.load_game()
	check(migrated.ok and migrated.data.difficulty == "heartcore" and migrated.data.combat.spider_defeated, "v3 retains difficulty and dead enemy")
	check(migrated.data.progression == Progress.fresh(), "old practice kills do not create retroactive rewards")
	check(FileAccess.get_file_as_bytes(path) == original, "migration read does not rewrite legacy save")
	var game := MainScene.instantiate()
	game.store = store
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var fixture := Store.new_character("Campaign Warrior")
	fixture.location.area_id = "prototype_camp"
	fixture.combat = Store.fresh_combat()
	game._enter_game(fixture)
	game.combat.rng.seed = 123
	# Earn the first level through actual combat, using the player's Q/basic attacks.
	for encounter in range(10):
		game.actor = game.combat.CAMP
		game._rest()
		game.actor = Vector2(780, 330)
		game.destination = game.actor
		game._command_click(game.combat.spider_position)
		for tick in range(3000):
			if game.combat.spider_health <= 0 or game.combat.health <= 0:
				break
			if game.combat.slam_remaining <= 0:
				game._cast_slam()
			game._process(1.0 / 60.0)
		check(game.combat.spider_health == 0 and game.combat.health > 0, "ordinary combat victory")
		if Progress.level(int(game.state.progression.xp)) >= 2:
			break
	check(Progress.level(int(game.state.progression.xp)) == 2 and game.state.progression.gold > 0, "real kills earn level and gold")
	check(Progress.unspent(game.state.progression) == 4 and game.combat.stats == level_two, "level-up grants four points and source growth")
	var earned: Dictionary = game.state.progression.duplicate(true)
	game._drain_events()
	game.combat._hit_spider(1000, "Already dead")
	game._drain_events()
	check(game.state.progression == earned, "dead enemy and repeated event drain cannot duplicate rewards")
	game.combat.events.append({"kind": "enemy_killed", "area": game.state.location.area_id, "cycle": game.combat.cycle, "actor_id": "enemy_1", "enemy": "spider", "target": "world"})
	game._drain_events()
	check(game.state.progression == earned, "duplicate delivered kill event cannot repeat committed reward")
	game._save_and_title()
	game._continue_game()
	check(game.state.progression == earned and game.combat.spider_health == 0, "Continue restores earned progress and dead encounter together")
	game._character_menu()
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var preview := OS.get_cache_dir().path_join("tkok-character-growth.png")
		check(root.get_texture().get_image().save_png(preview) == OK, "character screen preview")
		print("Preview: ", preview)
	game._allocate_stat(1)
	check(game.state.progression.allocated[1] == 1 and Progress.unspent(game.state.progression) == 3, "attribute point spent once")
	check(game.combat.stats.max_health > level_two.max_health, "constitution increases persistent hero health")
	var assigned: Dictionary = game.state.duplicate(true)
	game._save_and_title()
	game._continue_game()
	check(game.state.progression == assigned.progression and game.combat.stats == Stats.starting(2, assigned.progression.allocated), "derived stats rebuild without stacking on Continue")
	game._character_menu()
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._allocate_stat(0)
	check(game.state.progression == assigned.progression and game.status.text.contains("could not"), "failed save does not spend an attribute")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	game._retry()
	check(game.state.progression == assigned.progression, "camp recovery retains earned growth")
	game._command_click(game.combat.spider_position)
	game.combat.spider_phase = "chasing"
	game._allocate_stat(0)
	check(game.state.progression == assigned.progression, "cannot allocate during a fight")
	game._retry()
	var before_failed_kill: Dictionary = store.load_game().data.progression.duplicate(true)
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game.combat._hit_spider(100000, "Failure-path fixture")
	game._drain_events()
	var pending_reward: Dictionary = game.state.progression.duplicate(true)
	check(pending_reward.spider_kills == before_failed_kill.spider_kills + 1, "failed write retains one pending in-memory reward")
	check(store.load_game().data.progression == before_failed_kill, "failed kill write leaves disk reward and defeat unchanged")
	game.combat.events.append({"kind": "enemy_killed", "area": game.state.location.area_id, "cycle": game.combat.cycle, "actor_id": "enemy_1", "enemy": "spider", "target": "world"})
	game._drain_events()
	check(game.state.progression == pending_reward, "failed-save reward is not rerolled or doubled")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	check(game._save_game(), "pending kill transaction can be retried")
	check(store.load_game().data.progression == pending_reward and store.load_game().data.combat.spider_defeated, "retry commits reward and defeat together")
	game._retry()
	game.combat.apply_effect("hero", "save_gate_probe", .1, {"crit_power_bonus": 1})
	game.combat._hit_spider(100000, "Effect-save fixture")
	game._drain_events()
	var effect_pending: Dictionary = game.state.progression.duplicate(true)
	game.combat.events.append({"kind": "enemy_killed", "area": game.state.location.area_id, "cycle": game.combat.cycle, "actor_id": "enemy_1", "enemy": "spider", "target": "world"})
	game._drain_events()
	check(game.state.progression == effect_pending, "effect-blocked save cannot duplicate pending reward")
	game.combat.step(.1, game.actor)
	check(game._save_game(), "reward can save after temporary effect expires")
	var bad_save: Dictionary = game.state.duplicate(true)
	bad_save.progression.allocated[0] = 36
	check(not store.save_game(bad_save).ok, "overspent save rejected")
	game.queue_free()
	await process_frame
	for name in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)
	if failures == 0:
		print("PASS: campaign XP/gold, earned levels, allocation, atomic saves, migration and reward persistence")
	quit(0 if failures == 0 else 1)

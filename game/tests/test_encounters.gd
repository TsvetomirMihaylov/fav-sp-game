extends SceneTree
const Store = preload("res://scripts/save_store.gd")
const Campaign = preload("res://scripts/campaign.gd")
const Build = preload("res://scripts/character_build.gd")
const Run = preload("res://scripts/encounter_run.gd")
const Damage = preload("res://scripts/damage_rules.gd")
const MainScene = preload("res://main.tscn")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var folder := OS.get_cache_dir().path_join("tkok-encounters-%s" % Time.get_ticks_usec())
	var store := Store.new(folder)
	var data := Store.new_character("Group Warrior")
	data.location.area_id = "forest_glade"
	data.combat = Store.fresh_combat()
	check(store.save_game(data).ok, "fresh group saves")
	# Old full clears migrate all actors as paid, without a retrospective reward.
	var old := data.duplicate(true)
	old.schema_version = 6
	old.campaign.erase("encounters")
	old.campaign.defeated.forest_glade = true
	old.combat.spider_defeated = true
	var migrated: Dictionary = Store.migrate(old)
	check(Store.validate(migrated).is_empty() and migrated.campaign.encounters.forest_glade.actors.enemy_2, "schema6 full clear migrates every actor")
	check(migrated.progression == old.progression and old.schema_version == 6, "migration neither awards nor mutates input")
	for bad in [-1, 1.5, INF, "1"]:
		var invalid := data.duplicate(true)
		invalid.campaign.encounters.forest_glade.cycle = bad
		check(not Store.validate(invalid).is_empty(), "invalid cycle rejected")
	var invalid := data.duplicate(true)
	invalid.campaign.encounters.forest_glade.actors.erase("enemy_2")
	check(not Store.validate(invalid).is_empty(), "missing actor receipt rejected")
	var game := MainScene.instantiate()
	game.store = store
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game._enter_game(data)
	game.combat.rng.seed = 123
	check(game.combat.actors.size() == 2, "campaign glade creates both actors")
	game._command_click(game.combat.actors.enemy_2.position)
	check(game.combat.target_id == "enemy_2", "public click selects second actor")
	# Earn both kills with the actual starter build, movement, basic attacks and Q.
	# Approach from above to pull the first guard away from its partner.
	game.actor = Vector2(780, 210)
	game.destination = game.actor
	game._command_click(game.combat.primary.position)
	for tick in range(3600):
		if game.combat.primary.health <= 0 or game.combat.health <= 0:
			break
		if game.combat.slam_remaining <= 0:
			game._cast_slam()
		game._process(1.0 / 60.0)
	check(game.combat.primary.health == 0 and game.combat.health > 0, "earned first kill survives group approach")
	var first_reward: Dictionary = game.state.progression.duplicate(true)
	# Escape via normal simulation so the survivor resets before save.
	game._command_click(Vector2(230, 340))
	for tick in range(1200):
		game._process(1.0 / 60.0)
		if game.combat.can_save() and game.actor.distance_to(Vector2(230, 340)) < 5:
			break
	check(game.combat.can_save() and game._save_game(), "partial group escape saves")
	game._save_and_title()
	game._continue_game()
	check(game.combat.primary.health == 0 and game.combat.actors.enemy_2.health > 0, "Continue restores partial group")
	check(game.state.progression == first_reward and not game.state.campaign.defeated.forest_glade, "partial receipt and reward persist together")
	game._command_click(game.combat.actors.enemy_2.position)
	for tick in range(3600):
		if game.combat.actors.enemy_2.health <= 0 or game.combat.health <= 0:
			break
		if game.combat.slam_remaining <= 0:
			game._cast_slam()
		game._process(1.0 / 60.0)
	check(game.combat.actors.enemy_2.health == 0 and game.combat.health > 0, "earned second kill completes group")
	check(game.state.campaign.defeated.forest_glade and game._save_game(), "full clear commits both receipts")
	var complete: Dictionary = game.state.duplicate(true)
	var duplicate := {"area": "forest_glade", "actor_id": "enemy_2", "enemy": "gnoll", "cycle": game.combat.cycle}
	game._reward_enemy(duplicate)
	check(game.state.progression == complete.progression, "duplicate group event cannot pay twice")
	game.actor = game.combat.CAMP
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._rest()
	check(game.combat.actors.enemy_2.health == 0 and game.state.campaign == complete.campaign, "failed rest leaves cleared world and cycle intact")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	game._rest()
	check(game.combat.cycle == 1 and game.combat.primary.health > 0 and game.combat.actors.enemy_2.health > 0, "rest commits new cycle then respawns both actors")
	# Use lethal fixtures only for transaction failure/stale-event edge cases.
	game.combat._hit_enemy(game.combat.actors.enemy_2, 100000, "transaction fixture")
	game._reward_enemy({"area": "vormur_forest", "actor_id": "enemy_2", "enemy": "gnoll", "cycle": 1})
	check(game.state.progression == complete.progression, "foreign-area event rejected")
	game._reward_enemy(duplicate)
	check(game.state.progression == complete.progression, "stale prior-cycle event rejected even when current actor is dead")
	var before_failure: Dictionary = store.load_game().data
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._drain_events()
	var pending: Dictionary = game.state.progression.duplicate(true)
	check(pending.gold > complete.progression.gold and store.load_game().data == before_failure, "failed partial save keeps exactly one pending reward and prior disk state")
	game._reward_enemy({"area": "forest_glade", "actor_id": "enemy_2", "enemy": "gnoll", "cycle": 1})
	check(game.state.progression == pending, "pending partial reward cannot duplicate")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	check(game._save_game(), "pending partial transaction retries")
	game.combat.health = 0
	game.combat.effects.clear()
	game._defeat_menu()
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._retry()
	check(game.combat.health == 0 and game.paused and game.combat.cycle == 1, "failed death recovery keeps defeat screen and prior cycle")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	game._retry()
	check(game.combat.cycle == 2 and game.combat.health == game.combat.stats.max_health and game.state.progression == pending, "death recovery commits new cycle with earned rewards retained")
	if DisplayServer.get_name() != "headless":
		game._command_click(game.combat.actors.enemy_2.position)
		game.queue_redraw()
		await RenderingServer.frame_post_draw
		var preview := OS.get_cache_dir().path_join("tkok-campaign-group.png")
		check(root.get_texture().get_image().save_png(preview) == OK, "public group preview")
		print("Preview: ", preview)
	# Same character enters internal boss with current earned resources.
	var entry: Dictionary = game.state.duplicate(true)
	entry.combat.health -= 30
	entry.combat.mana -= 20
	entry.combat.slam_remaining = 2
	var untouched := entry.duplicate(true)
	var run := Run.new()
	check(run.enter(entry, 55), "earned Normal boss entry accepted")
	check(run.session.stats == Build.stats(entry.progression) and run.session.health == entry.combat.health and run.session.mana == entry.combat.mana and run.session.slam_cooldown == 2, "boss consumes canonical stats and existing resources")
	check(run.session.potions == 0, "earned boss grants no training potions")
	run.session.drink_potion()
	check(run.session.health == entry.combat.health, "training potion unavailable on earned path")
	run.session.engage()
	run.session.hero = run.session.boss - Vector2(250, 0)
	run.session.destination = run.session.hero
	run.session.click(run.session.boss)
	var boss_before: float = run.session.boss_health
	run.update(.01)
	check(run.session.attack_windup == run.session.stats.attack_windup, "earned attack uses canonical windup")
	run.update(run.session.stats.attack_windup)
	var dealt: float = boss_before - run.session.boss_health
	var maximum := Damage.physical_damage(5 + run.session.stats.strength, 15, false, run.session.stats.crit_power)
	check(dealt > 0 and dealt <= maximum, "earned basic hit cannot use training damage")
	var schedule_before: int = run.session.schedule_rng.state
	run.session.strike(0, 10)
	check(run.session.schedule_rng.state == schedule_before, "combat rolls do not advance boss scheduling RNG")
	run.session.spells.launch_acid(run.session.hero)
	run.session.effects.apply("hero", "probe", 3, {"physical_reduction": .5})
	run.abandon()
	check(run.take_outcome().outcome == "abandon" and run.take_outcome().is_empty(), "abandon outcome delivered once")
	check(run.session.entities.is_empty() and run.session.spells.missiles.is_empty() and run.session.effects.is_empty(), "abandon cleans encounter state")
	check(run.return_character() == untouched and run.return_character().is_empty() and entry == untouched, "abandon returns entry snapshot once without mutating character")
	var dead := Run.new()
	check(dead.enter(entry, 55), "defeat entry")
	dead.session.engage()
	dead.session.health = 0
	dead.update(.01)
	check(dead.take_outcome().outcome == "defeat" and dead.return_character() == entry, "defeat cleanup returns internal entry snapshot")
	var win := Run.new()
	check(win.enter(entry, 55), "victory entry")
	win.session.engage()
	win.session.strike(0, 100000) # Lifecycle test, not a balance/viability claim.
	check(win.take_outcome().outcome == "victory" and win.take_outcome().is_empty(), "victory emits one outcome")
	var returned := win.return_character()
	check(Store.validate(returned).is_empty() and returned.progression == entry.progression and returned.combat.health == entry.combat.health, "boss returns valid earned character with no fixture loot or progress")
	check(win.session.entities.is_empty() and win.session.spells.debuffs.is_empty(), "victory clears adds and debuffs")
	check(is_equal_approx(Damage.spell_damage(18.4, .25), 13.8) and Damage.spell_damage(-3) == 0, "spell resistance preserves fractional periodic damage")
	game.queue_free()
	await process_frame
	for name in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)
	print("PASS: earned group combat, partial persistence, cycles, migration, atomic failures and earned boss lifecycle" if failures == 0 else "FAIL: encounter tests")
	quit(failures)

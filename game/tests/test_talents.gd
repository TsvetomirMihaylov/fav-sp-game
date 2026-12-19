extends SceneTree
const Talents = preload("res://scripts/warrior_talents.gd")
const Progress = preload("res://scripts/progression.gd")
const Build = preload("res://scripts/character_build.gd")
const Store = preload("res://scripts/save_store.gd")
const Session = preload("res://scripts/combat_session.gd")
const MainScene = preload("res://main.tscn")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	check(Talents.budget(1) == 1 and Talents.budget(8) == 5 and Talents.budget(9) == 5 and Talents.budget(10) == 6, "source point budget")
	check(Progress.level(1213) == 8 and Progress.level(1214) == 9 and Progress.level(1495) == 10, "reviewed level9/10 boundaries")
	var canonical := Progress.fresh()
	check(Talents.unspent(canonical.talents, 1) == 0, "starting Slam consumes first point")
	check(not Talents.learn_error(canonical.talents, 1, "charge").is_empty(), "no free extra ability")
	for bad in [-1, 1.5, INF, "1"]:
		var invalid := canonical.duplicate(true)
		invalid.talents.slam = bad
		check(not Progress.valid(invalid), "invalid ranks rejected")
	var malformed := canonical.duplicate(true)
	malformed.xp = 30
	malformed.talents.aggressive = 1
	malformed.talents.defensive = "bad"
	check(not Progress.valid(malformed), "invalid excluded rank rejects without type error")
	canonical.xp = 961
	var baseline := Build.stats(canonical)
	canonical.talents.aggressive = 1
	canonical.talents.improved_slam = 3
	var aggressive := Build.stats(canonical)
	check(aggressive.attack_power == baseline.attack_power + 8 and aggressive.max_health == baseline.max_health - 24 and aggressive.block_chance == 0, "aggressive damage/health/block tradeoff")
	check(aggressive.damage_multiplier == .95, "stance reduction")
	check(not Talents.learn_error(canonical.talents, 8, "defensive").is_empty(), "stances mutually exclusive")
	var unchanged := canonical.duplicate(true)
	for i in range(10):
		check(Build.stats(canonical) == aggressive and canonical == unchanged, "rebuild is idempotent and canonical input untouched")
	canonical.talents = Talents.fresh()
	canonical.talents.defensive = 1
	canonical.talents.mitigation = 2
	canonical.talents.bellow = 1
	check(Build.stats(canonical).block_chance == baseline.block_chance + 12, "Mitigation rank2 adds twelve block points")
	canonical.talents.defensive = 0
	check(not Progress.valid(canonical), "cannot retain Mitigation without prerequisite")
	canonical.talents = Talents.fresh()
	canonical.talents.charge = 1
	canonical.talents.improved_charge = 1
	check(Progress.valid(canonical), "solo Improved Charge needs no stance or threat system")
	canonical.talents.veteran = 2
	check(is_equal_approx(Build.stats(canonical).attack_power, baseline.attack_power + .2 * baseline.strength), "Battle Veteran composes strength once")
	# Exercise legal level10 attack kit, not a boosted training character.
	canonical.xp = 1495
	canonical.talents = Talents.fresh()
	for id in ["charge", "bellow", "whirl", "improved_charge", "defensive"]:
		canonical.talents[id] = 1
	check(Progress.valid(canonical), "six-point level10 kit is legal")
	var fight := Session.new(17, "normal", "spider")
	fight.stats = Build.stats(canonical)
	fight.reset()
	fight.add_enemy("second", "spider", "normal", Vector2(890, 430))
	fight.select_spider()
	var position := Vector2(780, 330)
	check(fight.cast_skill("bellow", position).is_empty(), "Bellow casts")
	var modifiers: Dictionary = fight.effects.factors("enemy_1")
	check(modifiers.attack_multiplier == .88 and modifiers.movement_multiplier == .85 and modifiers.attack_speed_multiplier == .8, "Bellow applies damage, movement and attack-speed reduction")
	check(fight.effects.factors("second").attack_multiplier == 1, "Bellow does not spill onto untargeted actor")
	var mana: float = fight.mana
	check(not fight.cast_skill("bellow", position).is_empty() and fight.mana == mana, "rejected cast consumes nothing")
	fight.reset()
	var first_hp: float = fight.primary.health
	var second_hp: float = fight.actors.second.health
	check(fight.cast_skill("whirl", Vector2(800, 380)).is_empty(), "Whirlslash needs no target")
	fight.step(.24, Vector2(800, 380))
	check(fight.primary.health == first_hp and fight.actors.second.health == second_hp, "Whirlslash respects windup")
	fight.step(.02, Vector2(800, 380))
	check(fight.primary.health < first_hp and fight.actors.second.health < second_hp, "Whirlslash hits every nearby actor once")
	fight.reset()
	fight.select_spider()
	position = Vector2(500, 330)
	fight.primary.health = 500 # Durable target fixture to observe control after the hit.
	check(fight.cast_skill("charge", position).is_empty(), "Charge starts with earned mana cost")
	check(fight.mana == fight.stats.max_mana - 20 and not fight.can_save(), "active charge cannot be saved")
	for i in range(180):
		var before := position
		position = fight.charge_move(position, 1.0 / 60.0)
		check(position.distance_to(before) <= 1120.0 / 60 + .01, "charge respects movement budget")
		if fight.charge_target_id.is_empty():
			break
	check(fight.charge_target_id.is_empty() and fight.primary.health < 500 and position.x > 500, "Charge reaches and damages target")
	check(fight.effects.factors("enemy_1").stunned, "Improved Charge has useful solo control")
	fight.reset()
	fight.select_spider()
	fight.cast_skill("charge", Vector2(500, 330))
	fight.select_target("second")
	check(fight.charge_target_id.is_empty(), "switching target cancels charge without changing its paid cooldown")
	check(fight.skill_cooldowns.charge == 15, "cancel does not refund cooldown")
	# Rank3 effects and reflection use actor-local lifecycle, not saved stat mutations.
	canonical.xp = 961
	canonical.talents = Talents.fresh()
	canonical.talents.defensive = 1
	canonical.talents.improved_slam = 3
	fight = Session.new(33, "normal", "spider")
	fight.stats = Build.stats(canonical)
	fight.reset()
	fight.stats.crit_chance = 0
	fight.select_spider()
	fight.cast_slam(Vector2(780, 330))
	check(fight.effects.factors("enemy_1").stunned and fight.effects.factors("hero").reflect == 1, "Improved Slam stuns ordinary target and applies Defensive reflection")
	var reflected_hp: float = fight.primary.health
	fight.stats.dodge_chance = 0
	fight._hit_hero()
	check(fight.primary.health < reflected_hp, "Defensive reflection damages the attacking actor")
	fight.step(1.5, Vector2(780, 330))
	check(fight.effects.factors("hero").reflect == 0, "reflection expires without permanent stat residue")
	# Public talent transaction, failure, resource preservation, group Continue.
	var folder := OS.get_cache_dir().path_join("tkok-talents-%s" % Time.get_ticks_usec())
	var store := Store.new(folder)
	var data := Store.new_character("Talent Warrior")
	data.location.area_id = "forest_glade"
	data.progression.xp = 30
	data.combat = Store.fresh_combat()
	data.combat.health = Build.stats(data.progression).max_health - 30
	data.combat.mana -= 10
	data.combat.skill_cooldowns.charge = 7
	check(store.save_game(data).ok, "level2 saved character")
	var legacy := data.duplicate(true)
	legacy.schema_version = 7
	legacy.progression.erase("talents")
	legacy.combat.erase("skill_cooldowns")
	var migrated: Dictionary = Store.migrate(legacy)
	check(Store.validate(migrated).is_empty() and Talents.unspent(migrated.progression.talents, 2) == 1 and migrated.campaign == data.campaign, "schema7 migration retains actor receipts and charges existing Slam to point budget")
	var game := MainScene.instantiate()
	game.store = store
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game._enter_game(data)
	game.actor = game.combat.CAMP
	game._talent_menu()
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._learn_talent("aggressive")
	check(game.state.progression.talents.aggressive == 0 and game.combat.stats.max_health == 250, "failed save neither spends talent nor changes stats")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	game._learn_talent("aggressive")
	check(game.state.progression.talents.aggressive == 1 and game.combat.health == 214, "learned Aggressive preserves thirty missing health")
	game._save_and_title()
	game._continue_game()
	check(game.combat.stats.max_health == 244 and game.combat.health == 214 and game.combat.skill_cooldowns.charge == 7, "group Continue restores talents, resources and skill cooldown")
	game.actor = game.combat.CAMP
	game._reset_talents()
	check(game.combat.health == 220 and game.combat.stats.max_health == 250 and game.state.progression.talents.slam == 0, "reset returns all points without healing missing health")
	check(not game.combat.cast_slam(game.actor).is_empty(), "unlearned Slam cannot cast")
	game._learn_talent("slam")
	game._learn_talent("aggressive")
	check(game.combat.health == 214 and game.combat.mana == data.combat.mana, "repeated respec cannot heal or refill mana")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var preview := OS.get_cache_dir().path_join("tkok-talents.png")
		check(root.get_texture().get_image().save_png(preview) == OK, "talent screen preview")
		print("Preview: ", preview)
		game._resume_game()
		await RenderingServer.frame_post_draw
		preview = OS.get_cache_dir().path_join("tkok-skills-hud.png")
		check(root.get_texture().get_image().save_png(preview) == OK, "skill bar preview")
		print("Preview: ", preview)
	game.queue_free()
	await process_frame
	for name in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)
	print("PASS: talent legality, canonical tradeoffs, skills, solo Charge, atomic builds, migration and cooldown persistence" if failures == 0 else "FAIL: talents")
	quit(failures)

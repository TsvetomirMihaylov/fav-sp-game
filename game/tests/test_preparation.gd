extends SceneTree
## Earned route audit: player commands, real movement/combat, no XP/gold/item grants.
## Current compact route is measured honestly; P04 still replaces repeated camp fights.
const Scene = preload("res://main.tscn")
const Store = preload("res://scripts/save_store.gd")
const Progress = preload("res://scripts/progression.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Supplies = preload("res://scripts/supplies.gd")
const Damage = preload("res://scripts/damage_rules.gd")
const Talents = preload("res://scripts/warrior_talents.gd")
var game
var failures := 0
var elapsed := 0.0
var fight_seconds := 0.0
var kills := 0
var rests := 0
var deaths := 0
var earned_gold := 0
var sales_gold := 0
var spent_gold := 0
var stages: Array = []
var route_seed := 311
var sessions := 0
var last_session
var comparisons: Array = []
func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--route-seed="):
			route_seed = int(argument.trim_prefix("--route-seed="))
	_run.call_deferred()
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func seed_session() -> void:
	if last_session != game.combat:
		last_session = game.combat
		sessions += 1
		game.combat.rng.seed = route_seed + sessions * 101
		game.combat.reward_rng.seed = route_seed + sessions * 211
		game.combat.loot_rng.seed = route_seed + sessions * 307
func advance() -> void:
	seed_session()
	var gold: int = game.state.progression.gold
	var fighting: bool = not game.combat.can_save()
	game._process(.1)
	elapsed += .1
	if fighting:
		fight_seconds += .1
	earned_gold += game.state.progression.gold - gold
func settle() -> void:
	game._resume_game()
	for i in range(300):
		if game.combat.can_save():
			return
		advance()
	check(false, "encounter failed to settle")
func walk(point: Vector2, radius: float = 80) -> void:
	game._resume_game()
	game._command_click(point)
	for i in range(1200):
		if game.actor.distance_to(point) <= radius:
			game._command_click(game.actor)
			return
		advance()
		if game.combat.health <= 0:
			break
	check(false, "route walk failed at %s in %s" % [point, game.state.location.area_id])
func interact(object: String, action: String) -> void:
	for entry in game.Campaign.visible_objects(game.state):
		if entry[0] == object:
			walk(entry[2])
			settle()
			game._interact(object)
			var gold: int = game.state.progression.gold
			game._campaign_action(action)
			earned_gold += game.state.progression.gold - gold
			return
	check(false, "route object missing: " + object)
func clear_encounter() -> void:
	game._resume_game()
	seed_session()
	for id in game.combat.actors.keys():
		var enemy = game.combat.actors[id]
		if enemy.health <= 0:
			continue
		game._command_click(enemy.position)
		for i in range(1800):
			if enemy.health <= 0 or game.combat.health <= 0:
				break
			if game.combat.slam_remaining <= 0 and game.actor.distance_to(enemy.position) <= game.combat.stats.slam_range:
				var gold: int = game.state.progression.gold
				game._cast_slam()
				earned_gold += game.state.progression.gold - gold
			advance()
		check(enemy.health <= 0 and game.combat.health > 0, "earned route ordinary victory")
		if game.combat.health <= 0:
			deaths += 1
			return
		kills += 1
	settle()
func rest() -> void:
	settle()
	walk(game.combat.CAMP, 80)
	game._rest()
	rests += 1
	check(game.combat.health == game.combat.stats.max_health, "legal camp rest")
func improve() -> void:
	settle()
	while Progress.unspent(game.state.progression) > 0:
		var a: Array = game.state.progression.allocated
		game._allocate_stat(0 if a[0] <= a[1] else 1)
	for id in ["aggressive", "improved_slam", "improved_slam", "improved_slam"]:
		if Talents.learn_error(game.state.progression.talents, Progress.level(game.state.progression.xp), id).is_empty():
			game._learn_talent(id)
	game._resume_game()
func farm_to_level(target: int) -> void:
	for attempt in range(650):
		if Progress.level(game.state.progression.xp) >= target or failures > 0:
			return
		if game.combat.actors.values().all(func(e): return e.health <= 0):
			rest()
		clear_encounter()
		improve()
		if attempt % 10 == 0:
			await process_frame
	check(false, "preparation exceeded bounded farming budget")
func checkpoint(label: String) -> void:
	var row := {"stage": label, "level": Progress.level(game.state.progression.xp), "xp": game.state.progression.xp,
		"gold": game.state.progression.gold, "kills": kills, "rests": rests,
		"simulation_seconds": snappedf(elapsed, .1), "combat_seconds": snappedf(fight_seconds, .1)}
	stages.append(row)
	print("Preparation: ", JSON.stringify(row))
func outfit(final: bool) -> void:
	walk(Vector2(580, 190))
	settle()
	var definitions := Equipment.catalog()
	# Equip strongest owned grade in each slot; use attack sword when otherwise tied.
	for slot in Equipment.SLOTS:
		var best: Dictionary = {}
		for item in game.state.progression.inventory.items:
			if definitions[item.definition].slot == slot and (best.is_empty() or item.quality > best.quality or (item.quality == best.quality and item.definition == "sword_striker")):
				best = item
		if not best.is_empty():
			game._inventory_action("equip", best.uid)
	for item in game.state.progression.inventory.items.duplicate(true):
		if item.uid not in game.state.progression.inventory.equipped.values():
			var before: int = game.state.progression.gold
			game._inventory_action("sell", item.uid)
			sales_gold += game.state.progression.gold - before
	var shopping := ["sword_striker", "bronze_chest"]
	if final:
		shopping += ["worn_ring", "worn_amulet", "bronze_head", "bronze_shoulders", "bronze_hands", "bronze_belt", "bronze_legs", "bronze_feet"]
	for definition in shopping:
		if game.state.progression.inventory.equipped[definitions[definition].slot] != 0:
			continue
		var before: int = game.state.progression.gold
		var uid: int = game.state.progression.inventory.next_id
		game._buy_equipment(definition)
		spent_gold += before - game.state.progression.gold
		if game.state.progression.inventory.next_id > uid:
			game._inventory_action("equip", uid)
	if final:
		for id in ["health", "health", "health", "mana", "mana", "spirit"]:
			var before: int = game.state.progression.gold
			game._buy_supply(id)
			spent_gold += before - game.state.progression.gold
	game._resume_game()
func mana_probe(stats: Dictionary, spirit: bool) -> Dictionary:
	# A60-second cast-budget probe, not a simulated boss victory.
	var time := Supplies.timers()
	var mana: float = stats.max_mana
	if spirit:
		var owned := {"health": 0, "mana": 0, "spirit": 1}
		var resources := {"health": stats.max_health, "mana": mana, "supplies": time}
		check(Supplies.use("spirit", owned, resources, stats).is_empty(), "owned elixir starts resource probe")
	var cooldown := 0.0
	var casts := 0
	for tick in range(1200):
		if cooldown <= .000001 and mana >= 10:
			mana -= 10
			cooldown = 3.5
			casts += 1
		mana = Supplies.step(.05, time, mana, stats.max_mana)
		mana = minf(stats.max_mana, mana + stats.mana_regen * .05)
		cooldown = maxf(0, cooldown - .05)
	return {"slam_casts": casts, "end_mana": snappedf(mana, .01)}
func compare_builds() -> void:
	var choices := {
		"Aggressive Slam": ["slam", "aggressive", "improved_slam", "improved_slam", "improved_slam"],
		"Defensive control": ["slam", "defensive", "bellow", "mitigation", "mitigation"],
		"Charge and Whirlslash": ["slam", "aggressive", "charge", "whirl", "improved_charge"]}
	for label in choices:
		# Every comparison uses the earned character, legal free camp respec and same equipment.
		rest()
		game._reset_talents()
		for id in choices[label]:
			game._learn_talent(id)
		check(Talents.unspent(game.state.progression.talents, 8) == 0, "five-point comparison build")
		var stats: Dictionary = game.combat.stats
		var slam: float = (20 + 1.6 * stats.attack_power) * (1 + .16 * stats.talents.improved_slam)
		comparisons.append({"build": label, "health": stats.max_health, "mana": stats.max_mana,
			"attack_power": snappedf(stats.attack_power, .01), "armor": snappedf(stats.armor, .01), "block_percent": snappedf(stats.block_chance, .01),
			"boss_slam_noncrit": Damage.physical_damage(slam, 15),
			"sixty_seconds_slam_only": mana_probe(stats, false), "sixty_seconds_with_spirit": mana_probe(stats, true),
			"talents": game.state.progression.talents.duplicate(true)})
	# Restore the originally prepared legal build, without altering XP/ownership or refunding supplies.
	rest()
	game._reset_talents()
	for id in choices["Aggressive Slam"]:
		game._learn_talent(id)
	rest()
	game._save_game()
func _run() -> void:
	var folder := OS.get_cache_dir().path_join("tkok-preparation-%s" % Time.get_ticks_usec())
	game = Scene.instantiate()
	game.store = Store.new(folder)
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var fresh := Store.new_character("Preparation Warrior")
	check(game.store.save_game(fresh).ok, "fresh preparation saved")
	game._enter_game(fresh)
	interact("guard", "accept_elder")
	interact("elder", "claim_elder")
	interact("elder", "accept_temple")
	interact("portal_home", "accept_portal")
	interact("wife", "accept_mail")
	interact("forest", "travel_vormur_forest")
	await farm_to_level(2)
	interact("temple", "travel_vormur_temple")
	interact("portal_temple", "deliver_portal")
	interact("loric", "deliver_mail")
	interact("thadious", "accept_herbs")
	interact("cleric", "accept_proving")
	interact("portal_temple", "travel_tol_calm")
	interact("portal_home", "claim_portal")
	interact("wife", "claim_mail")
	improve()
	outfit(false)
	checkpoint("Deliveries and initial outfitter purchases")
	interact("jarod", "accept_eggs")
	interact("forest", "travel_vormur_forest")
	interact("glade", "travel_forest_glade")
	clear_encounter()
	for i in range(6):
		interact("pickup_herbs_%d" % i, "pickup_herbs_%d" % i)
	interact("forest", "travel_vormur_forest")
	interact("temple", "travel_vormur_temple")
	interact("thadious", "turnin_herbs")
	interact("thadious", "claim_herbs")
	interact("portal_temple", "travel_tol_calm")
	interact("cave", "travel_prototype_camp")
	clear_encounter()
	interact("nursery", "travel_cave_nursery")
	clear_encounter()
	for i in range(5):
		interact("pickup_eggs_%d" % i, "pickup_eggs_%d" % i)
	await farm_to_level(6)
	checkpoint("Collected samples and reached level 6")
	interact("cave", "travel_prototype_camp")
	interact("home", "travel_tol_calm")
	interact("jarod", "turnin_eggs")
	interact("jarod", "claim_eggs")
	outfit(false)
	interact("cave", "travel_prototype_camp")
	await farm_to_level(8)
	checkpoint("Reached level 8")
	interact("home", "travel_tol_calm")
	outfit(true)
	rest()
	improve()
	check(["elder", "temple", "portal", "mail", "herbs", "eggs"].all(func(id): return game.state.campaign.quests[id] == 3), "all six legal opening rewards earned")
	check(game.state.campaign.quests.proving == 1, "no invented boss kill or class shield")
	var equipped: Dictionary = game.state.progression.inventory.equipped
	check(equipped.values().count(0) == 2 and equipped.offhand == 0 and equipped.soul == 0, "ten preboss slots earned; no postboss offhand/soul")
	check(game.state.progression.supplies == {"health": 3, "mana": 2, "spirit": 1}, "earned full preparation supplies")
	check(earned_gold + sales_gold - spent_gold == game.state.progression.gold, "earned economy balances without grants")
	var ready: Dictionary = game.state.progression.duplicate(true)
	game._save_and_title()
	game._continue_game()
	if game.combat.stats != game.Build.stats(ready):
		var expected_stats: Dictionary = game.Build.stats(ready)
		for key in expected_stats:
			if game.combat.stats[key] != expected_stats[key]:
				print("Rebuild mismatch ", key, ": ", var_to_str(game.combat.stats[key]), " / ", var_to_str(expected_stats[key]))
	check(game.state.progression == ready and game.combat.stats == game.Build.stats(ready), "earned loadout persists exactly through Continue")
	checkpoint("Equipped and supplied; saved and continued")
	var preparation_stacks: Dictionary = ready.supplies.duplicate(true)
	compare_builds()
	check(game.state.progression == ready and game.state.progression.supplies == preparation_stacks, "comparisons restore earned canonical build without grants")
	var retail := 0
	for id in Equipment.catalog():
		if id != "sword_defensive":
			retail += Equipment.catalog()[id].price
	retail += 3 * 15 + 2 * 22 + 60
	check(earned_gold >= retail, "quest and kill gold alone covers quality-zero full gear and supply baseline")
	var report := {"seed": route_seed, "stages": stages, "deaths": deaths, "earned_gold": earned_gold, "sales_gold": sales_gold,
		"spent_gold": spent_gold, "guaranteed_baseline_retail": retail, "comparisons": comparisons, "progression": ready, "stats": game.combat.stats,
		"limitations": "Automated known route; simulation excludes reading/decisions. Compact camp farming remains P04 work. No boss viability claim."}
	var path := OS.get_cache_dir().path_join("tkok-preparation-%d.json" % route_seed)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print("Preparation report: ", path)
	game.queue_free()
	await process_frame
	for name in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)
	print("PASS: earned preparation route and budget" if failures == 0 else "FAIL: preparation route")
	quit(failures)

extends SceneTree
const Scene = preload("res://main.tscn")
const Store = preload("res://scripts/save_store.gd")
const Campaign = preload("res://scripts/campaign.gd")
const Progress = preload("res://scripts/progression.gd")
var failures := 0
var game
func _initialize() -> void:
	_run.call_deferred()
func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)
func interact(object: String, action: String) -> void:
	game._resume_game()
	for entry in Campaign.objects(game.state.location.area_id):
		if entry[0] == object:
			game.actor = entry[2]
			game.destination = game.actor
	game._interact(object)
	game._campaign_action(action)
func _run() -> void:
	var folder := OS.get_cache_dir().path_join("tkok-campaign-tests-%s" % Time.get_ticks_usec())
	game = Scene.instantiate()
	game.store = Store.new(folder)
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game._enter_game(Store.new_character("Opening Warrior"))
	check(game.combat.enemy_id == "none" and game.state.progression.xp == 0, "fresh level-one town start")
	interact("elder", "claim_elder")
	check(game.state.progression.xp == 0, "cannot claim before accepting")
	interact("guard", "accept_elder")
	interact("elder", "claim_elder")
	check(game.state.progression.xp == 15 and game.state.progression.gold == 12, "source partial Elder reward")
	interact("elder", "claim_elder")
	check(game.state.progression.xp == 15, "no duplicate Elder reward")
	interact("elder", "accept_temple")
	interact("portal_home", "accept_portal")
	interact("wife", "accept_mail")
	interact("forest", "travel_vormur_forest")
	check(game.combat.spider_max_health == 57 and is_equal_approx(game.combat.spider_damage_bonus, 1.856), "source Gnoll Fighter scaling")
	interact("temple", "travel_vormur_temple")
	check(game.state.campaign.quests.temple == 2 and game.state.progression.xp == 15, "arrival under level two waits without reward")
	interact("forest", "travel_vormur_forest")
	game._resume_game()
	game.combat.rng.seed = 123
	for encounter in range(12):
		game.actor = game.combat.CAMP
		game._rest()
		game.actor = Vector2(780, 330)
		game.destination = game.actor
		game._command_click(game.combat.spider_position)
		for tick in range(2000):
			if game.combat.spider_health <= 0 or game.combat.health <= 0:
				break
			if game.combat.slam_remaining <= 0:
				game._cast_slam()
			game._process(1.0 / 60.0)
		check(game.combat.spider_health == 0 and game.combat.health > 0, "earned forest victory")
		if Progress.level(game.state.progression.xp) >= 2:
			break
	check(Progress.level(game.state.progression.xp) == 2 and game.state.progression.spider_kills == 0, "forest kills earn level without Spider count")
	var hp: float = game.combat.health
	interact("temple", "travel_vormur_temple")
	check(game.state.campaign.quests.temple == 3 and game.combat.health == hp, "arrival claims once without free healing")
	interact("portal_temple", "deliver_portal")
	interact("loric", "deliver_mail")
	check(game.state.campaign.quests.portal == 2 and game.state.campaign.quests.mail == 2, "deliveries require return")
	interact("portal_temple", "travel_tol_calm")
	var before: Dictionary = game.state.duplicate(true)
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	interact("portal_home", "claim_portal")
	check(game.state == before and game.status.text.contains("could not"), "failed quest save awards nothing")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	interact("portal_home", "claim_portal")
	interact("wife", "claim_mail")
	check(["elder", "temple", "portal", "mail"].all(func(id): return game.state.campaign.quests[id] == 3), "all four opening quests completed")
	var earned: Dictionary = game.state.progression.duplicate(true)
	game._save_and_title()
	game._continue_game()
	interact("wife", "claim_mail")
	check(game.state.progression == earned, "Continue cannot duplicate reward")
	interact("forest", "travel_vormur_forest")
	check(game.combat.spider_health == 0, "travel preserves defeated forest enemy")
	game.combat.spider_phase = "chasing"
	interact("home", "travel_tol_calm")
	check(game.state.location.area_id == "vormur_forest", "cannot travel during combat")
	game.combat.spider_phase = "dead"
	interact("home", "travel_tol_calm")
	game._journal_menu()
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("tkok-opening-journal.png"))
	game._resume_game()
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("tkok-opening-town.png"))
	var legacy := Store.new_character("Old journey")
	legacy.schema_version = 4
	legacy.location.area_id = "prototype_camp"
	legacy.progression.xp = 115
	legacy.combat.spider_defeated = true
	legacy.erase("campaign")
	var file := FileAccess.open(folder.path_join("journey.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	var original := FileAccess.get_file_as_bytes(folder.path_join("journey.json"))
	var migrated: Dictionary = game.store.load_game()
	check(migrated.ok and migrated.data.progression.xp == 115 and migrated.data.campaign.defeated.prototype_camp, "v4 preserves progression and dead Spider")
	check(migrated.data.campaign.quests.elder == 0 and FileAccess.get_file_as_bytes(folder.path_join("journey.json")) == original, "migration grants no retroactive quests and does not rewrite")
	for value in [-1, 4, 1.5, "1", INF]:
		var invalid := Store.new_character("Invalid")
		invalid.campaign.quests.elder = value
		check(not Store.validate(invalid).is_empty(), "invalid quest state rejected")
	game.queue_free()
	await process_frame
	for name in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)
	if failures == 0:
		print("PASS: earned opening route, four quests, travel, atomic rewards, migration and persistence")
	quit(0 if failures == 0 else 1)

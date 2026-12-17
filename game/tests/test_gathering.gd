extends SceneTree
const Scene = preload("res://main.tscn")
const Store = preload("res://scripts/save_store.gd")
const Campaign = preload("res://scripts/campaign.gd")
var game
var failures := 0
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
	var folder := OS.get_cache_dir().path_join("tkok-gathering-tests-%s" % Time.get_ticks_usec())
	game = Scene.instantiate()
	game.store = Store.new(folder)
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game._enter_game(Store.new_character("Gatherer"))
	interact("jarod", "accept_eggs")
	check(game.state.campaign.quests.eggs == 0, "eggs locked before cave mission")
	interact("forest", "travel_vormur_forest")
	interact("glade", "travel_forest_glade")
	interact("pickup_herbs_0", "pickup_herbs_0")
	check(game.state.campaign.gathering.herbs.picked.count(true) == 0, "cannot collect before accepting")
	interact("forest", "travel_vormur_forest")
	interact("temple", "travel_vormur_temple")
	interact("thadious", "accept_herbs")
	interact("forest", "travel_vormur_forest")
	interact("glade", "travel_forest_glade")
	game.combat.spider_phase = "chasing"
	interact("pickup_herbs_0", "pickup_herbs_0")
	check(game.state.campaign.gathering.herbs.picked.count(true) == 0, "cannot collect in combat")
	game.combat.spider_phase = "idle"
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	interact("pickup_herbs_0", "pickup_herbs_0")
	check(game.state.campaign.gathering.herbs.picked.count(true) == 0 and game.status.text.contains("could not"), "failed pickup save collects nothing")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	for i in range(3):
		interact("pickup_herbs_%d" % i, "pickup_herbs_%d" % i)
	interact("pickup_herbs_0", "pickup_herbs_0")
	check(game.state.campaign.gathering.herbs.picked.count(true) == 3, "unique pickups cannot duplicate")
	game._save_and_title()
	game._continue_game()
	game.actor = game.combat.CAMP
	game._rest()
	check(game.state.campaign.gathering.herbs.picked.count(true) == 3, "rest and Continue preserve collection")
	interact("forest", "travel_vormur_forest")
	interact("temple", "travel_vormur_temple")
	interact("thadious", "turnin_herbs")
	check(game.state.campaign.gathering.herbs.delivered == 3 and game.state.campaign.quests.herbs == 1, "partial turn-in remains active")
	interact("thadious", "turnin_herbs")
	check(game.state.campaign.gathering.herbs.delivered == 3, "same samples cannot be delivered twice")
	interact("forest", "travel_vormur_forest")
	interact("glade", "travel_forest_glade")
	for i in range(3, 6):
		interact("pickup_herbs_%d" % i, "pickup_herbs_%d" % i)
	interact("forest", "travel_vormur_forest")
	interact("temple", "travel_vormur_temple")
	interact("thadious", "turnin_herbs")
	interact("thadious", "claim_herbs")
	check(game.state.campaign.quests.herbs == 2 and game.state.progression.xp == 0, "all samples delivered but reward still requires level3")
	# Isolated level-gate fixture; actual earned opening combat is tested in test_campaign.
	var ready: Dictionary = game.state.duplicate(true)
	ready.progression.xp = 115
	game._enter_game(ready)
	interact("thadious", "claim_herbs")
	check(game.state.progression.xp == 157 and game.state.progression.gold == 49, "level3 source herb reward")
	ready = game.state.duplicate(true)
	ready.campaign.quests.elder = 3
	ready.campaign.quests.temple = 3
	ready.campaign.quests.portal = 2
	game._enter_game(ready)
	interact("cleric", "accept_proving")
	check(game.state.campaign.quests.proving == 1, "portal delivery unlocks cave mission before reward claim")
	interact("portal_temple", "travel_tol_calm")
	interact("jarod", "accept_eggs")
	interact("cave", "travel_prototype_camp")
	interact("nursery", "travel_cave_nursery")
	check(game.state.location.area_id == "cave_nursery" and game.combat.enemy_id == "spider", "cave key opens nursery with Spider")
	game._resume_game()
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("tkok-gathering-nursery.png"))
	for i in range(5):
		interact("pickup_eggs_%d" % i, "pickup_eggs_%d" % i)
	interact("cave", "travel_prototype_camp")
	interact("home", "travel_tol_calm")
	interact("jarod", "turnin_eggs")
	interact("jarod", "claim_eggs")
	check(game.state.campaign.quests.eggs == 2, "egg reward waits for level6")
	ready = game.state.duplicate(true)
	ready.progression.xp = 538
	game._enter_game(ready)
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	interact("jarod", "claim_eggs")
	check(game.state.progression.xp == 538 and game.state.campaign.quests.eggs == 2, "failed reward save leaves eggs unclaimed")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	interact("jarod", "claim_eggs")
	check(game.state.progression.xp == 588 and game.state.progression.gold == 127, "level6 source egg reward")
	game._save_and_title()
	game._continue_game()
	interact("jarod", "claim_eggs")
	check(game.state.progression.xp == 588, "reward cannot repeat after Continue")
	game._journal_menu()
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("tkok-gathering-journal.png"))
	var legacy: Dictionary = game.state.duplicate(true)
	legacy.schema_version = 5
	legacy.campaign.erase("gathering")
	for id in ["herbs", "proving", "eggs"]:
		legacy.campaign.quests.erase(id)
	for id in ["forest_glade", "cave_nursery"]:
		legacy.campaign.defeated.erase(id)
	var file := FileAccess.open(folder.path_join("journey.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	var original := FileAccess.get_file_as_bytes(folder.path_join("journey.json"))
	var loaded: Dictionary = game.store.load_game()
	check(loaded.ok and loaded.data.progression.xp == 588 and loaded.data.campaign.quests.portal == 2 and loaded.data.campaign.quests.herbs == 0, "v5 preserves existing progress and adds unstarted collection quests")
	check(FileAccess.get_file_as_bytes(folder.path_join("journey.json")) == original, "migration does not rewrite save")
	for value in [-1, 1.5, 7, "1", INF]:
		var invalid := Store.new_character("Bad")
		invalid.campaign.gathering.herbs.delivered = value
		check(not Store.validate(invalid).is_empty(), "invalid delivery rejected")
	var invalid := Store.new_character("Bad")
	invalid.campaign.gathering.herbs.picked[0] = true
	check(not Store.validate(invalid).is_empty(), "unaccepted pickup rejected")
	game.queue_free()
	await process_frame
	for name in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)
	if failures == 0:
		print("PASS: persistent collection, partial delivery, gates, source rewards, atomic saves and v5 migration")
	quit(0 if failures == 0 else 1)

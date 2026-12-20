extends SceneTree
const Equipment = preload("res://scripts/equipment.gd")
const Store = preload("res://scripts/save_store.gd")
const Build = preload("res://scripts/character_build.gd")
const MainScene = preload("res://main.tscn")
var game: Node
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func interact(object: String, action: String) -> void:
	for entry in game.Campaign.visible_objects(game.state):
		if entry[0] == object:
			game.actor = entry[2]
			game.destination = game.actor
			game._interact(object)
			game._campaign_action(action)
			return
	check(false, "missing route object " + object)
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var definitions := Equipment.catalog()
	check(definitions.bronze_chest.price == 44 and definitions.bronze_chest.stats == {"armor": 5.0, "attack_power": 2.0, "max_health": 8.0}, "reviewed Bronze chainmail fixture")
	check(definitions.values().all(func(d): return d.level == 1) and not definitions.has("vormur_storm_shield"), "catalog excludes post-boss and tier1 equipment")
	var inventory := Equipment.fresh()
	check(Equipment.add(inventory, "bronze_chest").is_empty(), "owned instance created")
	inventory.equipped.chest = 1
	check(Equipment.valid(inventory, 1), "legal equipped instance")
	var malformed := inventory.duplicate(true)
	malformed.equipped.head = 1
	check(not Equipment.valid(malformed, 1), "same item cannot occupy incompatible slots")
	malformed = inventory.duplicate(true)
	malformed.items.append(malformed.items[0].duplicate())
	check(not Equipment.valid(malformed, 1), "duplicate UID rejected")
	malformed = inventory.duplicate(true)
	malformed.items[0].definition = "broodmother_drop"
	check(not Equipment.valid(malformed, 1), "unknown equipment cannot enter a save")
	malformed = inventory.duplicate(true)
	malformed.equipped.chest = 999
	check(not Equipment.valid(malformed, 1), "unowned equipment rejected")
	for quality in [-1, 1, INF, "0", 3.5]:
		malformed = inventory.duplicate(true)
		malformed.items[0].quality = quality
		check(not Equipment.valid(malformed, 1), "unsupported quality rejected")
	check(Equipment.valid(JSON.parse_string(JSON.stringify(inventory)), 1), "JSON numeric representation validates before canonical normalization")
	var character := Store.new_character("Stat composition")
	character.progression.xp = 961
	character.progression.talents.veteran = 3
	var without_gear := Build.stats(character.progression)
	Equipment.add(character.progression.inventory, "worn_ring")
	character.progression.inventory.equipped.ring = 1
	var with_gear := Build.stats(character.progression)
	check(with_gear.strength == without_gear.strength + 3 and with_gear.max_health == without_gear.max_health + 9, "equipment attributes feed derived HP once")
	check(is_equal_approx(with_gear.attack_power - without_gear.attack_power, 8 + 3 * .8 + 3 * .3), "gear Strength composes baseline AP and Veteran once")
	check(Build.stats(character.progression) == with_gear, "equipment and talent rebuild does not accumulate")
	var ordered := Equipment.fresh()
	for definition in definitions:
		if definition != "sword_defensive":
			Equipment.add(ordered, definition, 3 if ordered.next_id % 2 == 0 else 6)
			ordered.equipped[definitions[definition].slot] = ordered.next_id - 1
	var reverse := ordered.duplicate(true)
	reverse.equipped = {}
	var slots: Array = Equipment.SLOTS.duplicate()
	slots.reverse()
	for slot in slots:
		reverse.equipped[slot] = ordered.equipped[slot]
	check(Equipment.bonuses(ordered) == Equipment.bonuses(reverse), "canonical equipment sum is independent of saved dictionary order")
	var folder := OS.get_cache_dir().path_join("tkok-equipment-%s" % Time.get_ticks_usec())
	var store := Store.new(folder)
	game = MainScene.instantiate()
	game.store = store
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var fresh := Store.new_character("Outfitter Warrior")
	check(store.save_game(fresh).ok, "fresh journey saves")
	game._enter_game(fresh)
	interact("guard", "accept_elder")
	interact("elder", "claim_elder")
	interact("cave", "travel_prototype_camp")
	# Earn purchase money through an actual quest and ordinary combat.
	# This is a transaction/acquisition proof, not the final preparation pacing budget.
	for fight in range(35):
		game._resume_game()
		game.actor = game.combat.CAMP
		game._rest()
		game.combat.rng.seed = 123
		game.combat.loot_rng.seed = fight + 200
		game.actor = Vector2(780, 330)
		game.destination = game.actor
		game._command_click(game.combat.primary.position)
		for tick in range(2400):
			if game.combat.primary.health <= 0 or game.combat.health <= 0:
				break
			if game.combat.slam_remaining <= 0:
				game._cast_slam()
			game._process(1.0 / 60.0)
		check(game.combat.health > 0 and game.combat.primary.health == 0, "earned purchase fight")
	check(game.state.progression.gold >= 82 and game.state.progression.spider_kills == 35, "quest and kills provide purchase money")
	check(not game.state.progression.inventory.items.is_empty(), "ordinary earned kills can drop tier0 alternatives")
	var earned: Dictionary = game.state.progression.duplicate(true)
	game._reward_enemy({"area": "prototype_camp", "actor_id": "enemy_1", "enemy": "spider", "cycle": game.combat.cycle})
	check(game.state.progression == earned, "duplicate kill cannot duplicate loot or currency")
	interact("home", "travel_tol_calm")
	game.actor = Vector2(580, 190)
	game._interact("merchant")
	var before: Dictionary = game.state.duplicate(true)
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._buy_equipment("bronze_chest")
	check(game.state == before and store.load_game().data.progression == before.progression, "failed purchase keeps gold and ownership unchanged")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	var chest_id: int = game.state.progression.inventory.next_id
	game._buy_equipment("bronze_chest")
	check(game.state.progression.gold == before.progression.gold - 44, "purchase charges reviewed price once")
	var sword_id: int = game.state.progression.inventory.next_id
	game._buy_equipment("sword_striker")
	check(Equipment.find_item(game.state.progression.inventory, sword_id).definition == "sword_striker", "purchased sword enters owned inventory")
	var base: Dictionary = game.combat.stats.duplicate(true)
	game.combat.health = base.max_health - 20 # Controlled deficit for reversible resource checks.
	game._inventory_action("equip", chest_id)
	check(game.combat.stats.max_health == base.max_health + 8 and game.combat.health == base.max_health - 12, "equip preserves twenty missing HP")
	check(game.combat.stats.armor == base.armor + 5 and game.combat.stats.attack_power == base.attack_power + 2, "armor and AP composed once")
	game._inventory_action("equip", sword_id)
	check(game.combat.stats.weapon_damage == 2 and game.combat.stats.attack_power == base.attack_power + 9, "weapon damage and AP remain separate")
	var equipped: Dictionary = game.state.duplicate(true)
	game._inventory_action("equip", chest_id)
	check(game.state.progression == equipped.progression and game.combat.stats.max_health == base.max_health + 8, "repeated equip cannot stack bonuses")
	game._save_and_title()
	game._continue_game()
	check(game.state.progression == equipped.progression and game.combat.stats == Build.stats(equipped.progression), "Continue rebuilds owned equipped bonuses exactly once")
	game.actor = Vector2(580, 190)
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._inventory_action("unequip", chest_id)
	check(game.state.progression == equipped.progression, "failed unequip leaves gear and stats intact")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	game._inventory_action("unequip", chest_id)
	check(game.combat.health == base.max_health - 20 and game.combat.stats.max_health == base.max_health, "unequip reverses without healing")
	var gold: int = game.state.progression.gold
	game._inventory_action("sell", chest_id)
	game._inventory_action("sell", chest_id)
	check(game.state.progression.gold == gold + 22 and Equipment.find_item(game.state.progression.inventory, chest_id).is_empty(), "sale removes instance and pays once")
	game._inventory_action("sell", sword_id)
	check(not Equipment.find_item(game.state.progression.inventory, sword_id).is_empty(), "equipped gear cannot be accidentally sold")
	game.actor = Vector2(270, 380)
	before = game.state.duplicate(true)
	game._buy_equipment("bronze_head")
	check(game.state == before, "remote purchases rejected")
	# Capacity and pending reserve edge cases use explicit owned-item fixtures.
	var full := Equipment.fresh()
	for i in range(Equipment.CAPACITY):
		Equipment.add(full, "bronze_head")
	check(not Equipment.add(full, "bronze_head").is_empty(), "full bag blocks purchases")
	check(Equipment.add(full, "sword_defensive", 6, true).is_empty() and full.pending.size() == 1, "loot enters pending reserve instead of disappearing")
	check(Equipment.valid(full, 1), "pending ownership is canonical")
	var reserve_fixture := Store.new_character("Reserve transaction fixture")
	reserve_fixture.location.x = 580
	reserve_fixture.location.y = 190
	reserve_fixture.progression.inventory = full
	game._enter_game(reserve_fixture)
	var pending_id: int = full.pending[0].uid
	game._inventory_action("collect", pending_id)
	check(game.state.progression.inventory.pending.size() == 1, "cannot collect reserve into full bag")
	game._inventory_action("sell", 1)
	DirAccess.make_dir_absolute(folder.path_join("journey.tmp"))
	game._inventory_action("collect", pending_id)
	check(game.state.progression.inventory.pending.size() == 1 and game.state.progression.inventory.items.size() == 31, "failed reserve collection leaves original ownership")
	DirAccess.remove_absolute(folder.path_join("journey.tmp"))
	game._inventory_action("collect", pending_id)
	game._inventory_action("collect", pending_id)
	check(game.state.progression.inventory.pending.is_empty() and game.state.progression.inventory.items.size() == 32 and Equipment.find_item(game.state.progression.inventory, pending_id).quality == 6, "reserve transfers original instance once")
	var legacy := Store.new_character("Legacy")
	legacy.schema_version = 8
	legacy.progression.erase("inventory")
	var migrated: Dictionary = Store.migrate(legacy)
	check(Store.validate(migrated).is_empty() and migrated.progression.inventory.items.is_empty(), "schema8 migration adds no free gear")
	if DisplayServer.get_name() != "headless":
		game.actor = Vector2(580, 190)
		game._shop_menu()
		await RenderingServer.frame_post_draw
		var preview := OS.get_cache_dir().path_join("tkok-outfitter.png")
		check(root.get_texture().get_image().save_png(preview) == OK, "merchant preview")
		print("Preview: ", preview)
		game._inventory_menu()
		await RenderingServer.frame_post_draw
		preview = OS.get_cache_dir().path_join("tkok-inventory.png")
		check(root.get_texture().get_image().save_png(preview) == OK, "inventory preview")
		print("Preview: ", preview)
	game.queue_free()
	await process_frame
	for name in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)
	print("PASS: earned purchases/loot, ownership, stat rebuild, atomic equip/sell, reserve, migration and save failures" if failures == 0 else "FAIL: equipment")
	quit(failures)

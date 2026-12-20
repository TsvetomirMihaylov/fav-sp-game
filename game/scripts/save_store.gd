extends RefCounted
## Standalone state only. Never replay Warcraft's load-time derived-stat mutations.

const VERSION := 10
const Supplies = preload("res://scripts/supplies.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Talents = preload("res://scripts/warrior_talents.gd")
const Campaign = preload("res://scripts/campaign.gd")
const Progression = preload("res://scripts/progression.gd")
const Build = preload("res://scripts/character_build.gd")
const Stats = preload("res://scripts/warrior_stats.gd")
const Difficulty = preload("res://scripts/difficulty_rules.gd")
const AREA := "tol_calm"
const BOUNDS := Rect2(80, 160, 1040, 440)
var directory: String

func _init(save_directory: String = "user://saves") -> void:
	directory = save_directory

static func new_character(hero_name: String, difficulty: String = "normal") -> Dictionary:
	return {
		"schema_version": VERSION,
		"hero": {"name": hero_name.strip_edges(), "class_id": "warrior"},
		"mode": "solo",
		"difficulty": difficulty,
		"location": {"area_id": AREA, "x": 270.0, "y": 380.0},
		"combat": {"health": Stats.starting().max_health, "mana": Stats.starting().max_mana,
			"supplies": Supplies.timers(), "skill_cooldowns": Talents.cooldowns(), "slam_remaining": 0.0, "spider_defeated": true},
		"campaign": Campaign.fresh(),
		"progression": Progression.fresh(),
	}

static func fresh_combat() -> Dictionary:
	var stats := Stats.starting()
	return {"health": stats.max_health, "mana": stats.max_mana,
		"supplies": Supplies.timers(), "skill_cooldowns": Talents.cooldowns(), "slam_remaining": 0.0, "spider_defeated": false}

static func migrate(data: Variant) -> Variant:
	if data is Dictionary and _number(data.get("schema_version")) and (data.schema_version == 1 or data.schema_version == 2 or data.schema_version == 3 or data.schema_version == 4 or data.schema_version == 5 or data.schema_version == 6 or data.schema_version == 7 or data.schema_version == 8 or data.schema_version == 9):
		var upgraded: Dictionary = data.duplicate(true)
		upgraded.schema_version = VERSION
		if data.schema_version < 3:
			upgraded.difficulty = "normal"
		if data.schema_version == 1:
			upgraded.combat = fresh_combat()
		if data.schema_version < 4:
			upgraded.progression = Progression.fresh()
		if data.schema_version == 5:
			if not upgraded.get("campaign") is Dictionary or not upgraded.campaign.get("quests") is Dictionary or not upgraded.campaign.get("defeated") is Dictionary:
				return data
			upgraded.campaign.gathering = Campaign.Gathering.fresh()
			for id in ["herbs", "proving", "eggs"]:
				upgraded.campaign.quests[id] = 0
			for id in ["forest_glade", "cave_nursery"]:
				upgraded.campaign.defeated[id] = false
		elif data.schema_version < 5:
			upgraded.campaign = Campaign.fresh()
		if data.schema_version < 5 and upgraded.get("combat") is Dictionary and upgraded.combat.get("spider_defeated") is bool:
			upgraded.campaign.defeated.prototype_camp = upgraded.combat.spider_defeated
		if not upgraded.get("campaign") is Dictionary or not upgraded.campaign.get("defeated") is Dictionary:
			return data
		if data.schema_version < 7:
			upgraded.campaign.encounters = {}
			for area in Campaign.ENCOUNTERS:
				if not upgraded.campaign.defeated.get(area) is bool:
					return data
				upgraded.campaign.encounters[area] = Campaign.fresh_encounter(area, 0, upgraded.campaign.defeated[area])
		if not upgraded.get("progression") is Dictionary or not upgraded.get("combat") is Dictionary:
			return data
		if data.schema_version < 8:
			upgraded.progression.talents = Talents.fresh()
			upgraded.combat.skill_cooldowns = Talents.cooldowns()
		if data.schema_version < 9:
			upgraded.progression.inventory = Equipment.fresh()
		upgraded.progression.supplies = Supplies.stacks()
		upgraded.combat.supplies = Supplies.timers()
		return upgraded
	return data

static func validate(data: Variant) -> String:
	if not data is Dictionary:
		return "Save data is not an object."
	if not _number(data.get("schema_version")) or data.schema_version != VERSION:
		return "This save needs a different game version."
	if not data.get("hero") is Dictionary or not data.get("location") is Dictionary:
		return "Character or location is missing."
	var hero: Dictionary = data.hero
	var place: Dictionary = data.location
	if not hero.get("name") is String or hero.name.strip_edges().is_empty() or hero.name.length() > 32:
		return "Choose a character name of 1–32 characters."
	if hero.get("class_id") != "warrior" or data.get("mode") != "solo":
		return "This character is not supported by this build."
	if not Difficulty.valid(data.get("difficulty")):
		return "This journey's difficulty is not supported by this build."
	if not place.get("area_id") in Campaign.AREAS or not _number(place.get("x")) or not _number(place.get("y")):
		return "Saved location is invalid."
	if not BOUNDS.has_point(Vector2(place.x, place.y)):
		return "Saved position is outside the area."
	if not data.get("combat") is Dictionary:
		return "Combat state is missing."
	var combat: Dictionary = data.combat
	if not Progression.valid(data.get("progression")):
		return "Saved character progression is invalid."
	if not Campaign.valid(data.get("campaign")):
		return "Saved quest or area state is invalid."
	if place.area_id in Campaign.ENCOUNTERS:
		if data.campaign.defeated[place.area_id] != combat.get("spider_defeated"):
			return "Saved encounter state does not match the area."
	elif combat.get("spider_defeated") != true:
		return "A safe area cannot contain an active enemy."
	if not combat.get("skill_cooldowns") is Dictionary or combat.skill_cooldowns.size() != Talents.COOLDOWNS.size():
		return "Saved skill cooldowns are invalid."
	for id in Talents.COOLDOWNS:
		if not _number(combat.skill_cooldowns.get(id)) or combat.skill_cooldowns[id] < 0 or combat.skill_cooldowns[id] > Talents.COOLDOWNS[id]:
			return "Saved skill cooldowns are invalid."
	if not Supplies.valid_timers(combat.get("supplies")):
		return "Saved supply timers are invalid."
	var stats := Build.stats(data.progression)
	for key in ["health", "mana", "slam_remaining"]:
		if not _number(combat.get(key)) or combat[key] < 0:
			return "Saved resources are invalid."
	if combat.health <= 0 or combat.health > stats.max_health or combat.mana > stats.max_mana or combat.slam_remaining > stats.slam_cooldown:
		return "Saved resources are outside their limits."
	if not combat.get("spider_defeated") is bool:
		return "Saved encounter state is invalid."
	return ""

static func _number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "kind": "missing", "error": "No saved journey yet."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "kind": "io", "error": "The save could not be read."}
	if file.get_length() > 1048576:
		file.close()
		return {"ok": false, "kind": "invalid", "error": "Save file is too large."}
	var parser := JSON.new()
	var result := parser.parse(file.get_as_text())
	file.close()
	if result != OK:
		return {"ok": false, "kind": "invalid", "error": "Save file is incomplete or damaged."}
	var data: Variant = parser.data
	if data is Dictionary and _number(data.get("schema_version")) and data.schema_version > VERSION:
		return {"ok": false, "kind": "newer", "error": "This save needs a newer game version."}
	data = migrate(data)
	var problem := validate(data)
	if not problem.is_empty():
		return {"ok": false, "kind": "invalid", "error": problem}
	# JSON numbers arrive as floats. Canonical progression counters stay integers.
	for key in ["xp", "gold", "spider_kills"]:
		data.progression[key] = int(data.progression[key])
	data.progression.inventory.next_id = int(data.progression.inventory.next_id)
	for item in data.progression.inventory.items + data.progression.inventory.pending:
		item.uid = int(item.uid)
		item.quality = int(item.quality)
	for slot in Equipment.SLOTS:
		data.progression.inventory.equipped[slot] = int(data.progression.inventory.equipped[slot])
	for id in Supplies.DEFINITIONS:
		data.progression.supplies[id] = int(data.progression.supplies[id])
	for id in Talents.DEFINITIONS:
		data.progression.talents[id] = int(data.progression.talents[id])
	for i in range(9):
		data.progression.allocated[i] = int(data.progression.allocated[i])
	for id in Campaign.QUESTS:
		data.campaign.quests[id] = int(data.campaign.quests[id])
	for id in Campaign.Gathering.IDS:
		data.campaign.gathering[id].delivered = int(data.campaign.gathering[id].delivered)
	return {"ok": true, "data": data, "recovered": false}

func load_game() -> Dictionary:
	var primary := _read(directory.path_join("journey.json"))
	if primary.ok or primary.kind in ["newer", "io"]:
		return primary
	var backup := _read(directory.path_join("journey.backup.json"))
	if backup.ok:
		backup.recovered = true
		return backup
	if backup.kind == "newer":
		return backup
	return primary

func save_game(state: Dictionary) -> Dictionary:
	var problem := validate(state)
	if not problem.is_empty():
		return {"ok": false, "error": problem}
	var primary_path := directory.path_join("journey.json")
	var old := _read(primary_path)
	# Never downgrade a future save, including its recovery copy.
	var backup := _read(directory.path_join("journey.backup.json"))
	if (not old.ok and old.kind in ["newer", "io"]) or (not backup.ok and backup.kind == "newer"):
		return {"ok": false, "error": "Existing save cannot be replaced by this build."}
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		return {"ok": false, "error": "The save folder could not be created."}
	var temporary := directory.path_join("journey.tmp")
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "The save could not be written."}
	file.store_string(JSON.stringify(state, "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK or not _read(temporary).ok:
		return {"ok": false, "error": "The new save could not be verified. Your previous save is intact."}
	if old.ok:
		var backup_temp := directory.path_join("journey.backup.tmp")
		if DirAccess.copy_absolute(primary_path, backup_temp) != OK or not _read(backup_temp).ok:
			return {"ok": false, "error": "The previous save could not be backed up."}
		if DirAccess.rename_absolute(backup_temp, directory.path_join("journey.backup.json")) != OK:
			return {"ok": false, "error": "The backup could not be stored."}
	if DirAccess.rename_absolute(temporary, primary_path) != OK:
		return {"ok": false, "error": "The save could not be replaced. Your previous save is intact."}
	return {"ok": true}

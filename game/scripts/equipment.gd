extends RefCounted
## Curated tier0 source templates; acquisition/quality policy is standalone.
## See docs/equipment-economy.md. No boss rewards or post-Gardens items here.
const SLOTS := ["head", "neck", "shoulders", "chest", "hands", "belt", "legs", "feet", "ring", "mainhand", "offhand", "soul"]
const CAPACITY := 32
const PENDING_CAPACITY := 64
const MAX_ID := 2147483647
const ARMOR := [
	["head", "Full Helm", 1.2], ["shoulders", "Pauldron", 1.1], ["chest", "Chainmail", 1.45],
	["hands", "Gauntlets", 1.05], ["belt", "Plated Belt", .95], ["legs", "Leg Plates", 1.3], ["feet", "Greaves", 1.0]]

static func catalog() -> Dictionary:
	var result := {}
	for row in ARMOR:
		result["bronze_" + row[0]] = {"name": "Striker's Bronze %s — Guardian" % row[1], "slot": row[0],
			"level": 1, "class": "warrior", "price": int(25.75 * row[2] * 1.2),
			"stats": {"armor": 5.0, "attack_power": 2.0, "max_health": 8.0}}
	result.sword_striker = {"name": "Striker's Bronze Long Sword — Killer", "slot": "mainhand", "level": 1,
		"class": "warrior", "price": int(25.75 * 1.1 * 1.35), "stats": {"weapon_damage": 2.0, "attack_power": 7.0}}
	result.sword_defensive = {"name": "Defensive Bronze Long Sword — Killer", "slot": "mainhand", "level": 1,
		"class": "warrior", "price": int(25.75 * 1.1 * 1.45), "stats": {"weapon_damage": 2.0, "armor": 3.0, "attack_power": 5.0}}
	result.worn_ring = {"name": "Powerful Worn Ring — Killer", "slot": "ring", "level": 1,
		"class": "warrior", "price": int(25.75 * 1.2 * 1.35), "stats": {"strength": 3.0, "attack_power": 8.0}}
	result.worn_amulet = {"name": "Powerful Worn Amulet — Jackal", "slot": "neck", "level": 1,
		"class": "warrior", "price": int(25.75 * 1.2 * 1.5), "stats": {"strength": 7.0, "max_health": 20.0}}
	return result

static func fresh() -> Dictionary:
	var equipped := {}
	for slot in SLOTS:
		equipped[slot] = 0
	return {"next_id": 1, "items": [], "pending": [], "equipped": equipped}

static func whole(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value == floorf(value)

static func valid(data: Variant, level: int) -> bool:
	if not data is Dictionary or not whole(data.get("next_id")) or data.next_id < 1 or data.next_id > MAX_ID:
		return false
	if not data.get("items") is Array or not data.get("pending") is Array or data.items.size() > CAPACITY or data.pending.size() > PENDING_CAPACITY:
		return false
	if not data.get("equipped") is Dictionary or data.equipped.size() != SLOTS.size():
		return false
	var definitions := catalog()
	var seen := {}
	for item in data.items + data.pending:
		if not item is Dictionary or not whole(item.get("uid")) or item.uid <= 0 or item.uid >= data.next_id or seen.has(int(item.uid)):
			return false
		if not item.get("definition") is String or not definitions.has(item.definition) or not whole(item.get("quality")) or int(item.quality) not in [0, 3, 6]:
			return false
		seen[int(item.uid)] = true
	for slot in SLOTS:
		var uid: Variant = data.equipped.get(slot)
		if not whole(uid) or uid < 0:
			return false
		if uid == 0:
			continue
		var item := find_item(data, int(uid))
		if item.is_empty() or definitions[item.definition].slot != slot or definitions[item.definition].level > level or definitions[item.definition].get("class") != "warrior":
			return false
	return true

static func find_item(data: Dictionary, uid: int) -> Dictionary:
	for item in data.items:
		if item.uid == uid:
			return item
	return {}

static func factor(item: Dictionary) -> float:
	return 1.0 + .02778 * item.quality

static func price(item: Dictionary) -> int:
	return int(catalog()[item.definition].price * factor(item))

static func sell_price(item: Dictionary) -> int:
	return maxi(1, int(price(item) / 2.0))

static func bonuses(data: Dictionary) -> Dictionary:
	var result := {}
	var definitions := catalog()
	# JSON object key order must not change floating-point stat composition.
	for slot in SLOTS:
		var uid: int = data.equipped[slot]
		if uid == 0:
			continue
		var item := find_item(data, int(uid))
		for key in definitions[item.definition].stats:
			var amount: float = definitions[item.definition].stats[key] * factor(item)
			if key in ["max_health", "max_mana", "strength", "agility", "intellect"]:
				amount = int(amount)
			result[key] = result.get(key, 0.0) + amount
	return result

static func add(data: Dictionary, definition: String, quality: int = 0, pending_allowed: bool = false) -> String:
	if not catalog().has(definition) or quality not in [0, 3, 6] or data.next_id >= MAX_ID:
		return "No item could be created."
	var destination: Array = data.items
	if destination.size() >= CAPACITY:
		if not pending_allowed or data.pending.size() >= PENDING_CAPACITY:
			return "Inventory is full."
		destination = data.pending
	destination.append({"uid": int(data.next_id), "definition": definition, "quality": quality})
	data.next_id += 1
	return ""

static func describe(item: Dictionary) -> String:
	var d: Dictionary = catalog()[item.definition]
	var parts := PackedStringArray()
	for key in d.stats:
		var amount: float = d.stats[key] * factor(item)
		if key in ["max_health", "max_mana", "strength", "agility", "intellect"]:
			amount = int(amount)
		parts.append("%s +%s" % [key.replace("_", " "), str(snappedf(amount, .01))])
	return "%s · quality +%d\n%s · level %d · %s" % [d.name, item.quality, d.slot, d.level, ", ".join(parts)]

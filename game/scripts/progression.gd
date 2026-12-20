extends RefCounted
## First campaign growth slice. Source inputs and adaptations: docs/campaign.md.
const Supplies = preload("res://scripts/supplies.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Talents = preload("res://scripts/warrior_talents.gd")
const MAX_LEVEL := 10
const XP_FLOORS := [0, 30, 115, 228, 369, 538, 735, 961, 1214, 1495]
const STAT_NAMES := ["Strength", "Constitution", "Endurance", "Dexterity", "Reflexes", "Intelligence", "Wisdom", "Spirit", "Durability"]
const STAT_HELP := [
	"Raises attack power and contributes to Strength.",
	"Raises maximum health and contributes to Strength.",
	"Raises armor and block chance; contributes to Strength.",
	"Raises attack power and contributes to Agility.",
	"Raises dodge chance and critical damage; contributes to Agility.",
	"Raises critical chance and contributes to Intellect.",
	"Contributes to Intellect. Warriors do not use spell power.",
	"Raises mana and mana regeneration; contributes to all three attributes.",
	"Raises armor and contributes to Strength and Intellect."
]
const MAX_GOLD := 1000000000

static func fresh() -> Dictionary:
	return {"xp": 0, "gold": 0, "spider_kills": 0, "allocated": [0, 0, 0, 0, 0, 0, 0, 0, 0], "talents": Talents.fresh(), "inventory": Equipment.fresh(), "supplies": Supplies.stacks()}

static func level(xp: int) -> int:
	var result := 1
	for i in range(1, XP_FLOORS.size()):
		if xp >= XP_FLOORS[i]:
			result = i + 1
	return result

static func unspent(data: Dictionary) -> int:
	var spent := 0
	for value in data.allocated:
		spent += int(value)
	return (level(int(data.xp)) - 1) * 4 - spent

static func spider_reward(hero_level: int, variation: float) -> Dictionary:
	# U6P base XP3/gold2; TWP level adjustment and positive rounding.
	return ordinary_reward("spider", hero_level, variation)

static func ordinary_reward(enemy: String, hero_level: int, variation: float) -> Dictionary:
	var enemy_level := 1 if enemy == "gnoll" else 5
	var base_xp := 2.0 if enemy == "gnoll" else 3.0
	var base_gold := 1.0 if enemy == "gnoll" else 2.0
	var factor := 1.0 + .18 * mini(3, enemy_level - hero_level)
	return {"xp": maxi(0, int(base_xp * variation * factor + .4999)),
		"gold": maxi(0, int(base_gold * variation + .4999))}

static func apply_spider_kill(data: Dictionary, variation: float) -> Dictionary:
	return apply_kill(data, "spider", variation)

static func apply_kill(data: Dictionary, enemy: String, variation: float) -> Dictionary:
	var reward := ordinary_reward(enemy, level(int(data.xp)), variation)
	reward.xp = mini(reward.xp, XP_FLOORS[MAX_LEVEL - 1] - int(data.xp))
	data.xp += reward.xp
	data.gold = mini(MAX_GOLD, int(data.gold) + reward.gold)
	if enemy == "spider":
		data.spider_kills = mini(MAX_GOLD, int(data.spider_kills) + 1)
	return reward

static func valid(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key in ["xp", "gold", "spider_kills"]:
		if not whole(data.get(key)) or data[key] < 0 or data[key] > MAX_GOLD:
			return false
	if data.xp > XP_FLOORS[MAX_LEVEL - 1] or not data.get("allocated") is Array or data.allocated.size() != 9:
		return false
	for value in data.allocated:
		if not whole(value) or value < 0 or value > (MAX_LEVEL - 1) * 4:
			return false
	return Supplies.valid_stacks(data.get("supplies")) and Equipment.valid(data.get("inventory"), level(int(data.xp))) and unspent(data) >= 0 and Talents.valid(data.get("talents"), level(int(data.xp)))

static func whole(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value))

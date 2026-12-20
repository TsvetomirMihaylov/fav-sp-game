extends RefCounted
## Canonical Warrior levels1–10. Sources and standalone rules: docs/campaign.md.
const Talents = preload("res://scripts/warrior_talents.gd")
const Damage = preload("res://scripts/damage_rules.gd")

static func starting(level: int = 1, allocated: Array = [], talents: Dictionary = {}, equipment: Dictionary = {}) -> Dictionary:
	assert(level >= 1 and level <= 10)
	var sub := [10 + level, 9 + 2 * level, 9 + 2 * level, 1, 2, 1, 1, 2, 1]
	if not allocated.is_empty():
		for i in range(9):
			sub[i] += int(allocated[i])
	var weights := [Vector3(.15, 0, 0), Vector3(.15, 0, 0), Vector3(.2, 0, 0),
		Vector3(0, .15, 0), Vector3(0, .3, 0), Vector3(0, 0, .05),
		Vector3(0, 0, .15), Vector3(.2, .2, .2), Vector3(.3, 0, .15)]
	var fraction := Vector3.ZERO
	# S7O grants one to each native-attribute accumulator per level up to50.
	var attributes := Vector3(4, 2, 1) + Vector3.ONE * (level - 1)
	for i in range(sub.size()):
		fraction += weights[i] * sub[i]
		var whole := Vector3(int(fraction.x + .001), int(fraction.y + .001), int(fraction.z + .001))
		attributes += whole
		fraction -= whole
	attributes += Vector3(equipment.get("strength", 0), equipment.get("agility", 0), equipment.get("intellect", 0))
	var result := {
		"strength": attributes.x, "agility": attributes.y, "intellect": attributes.z,
		"max_health": 175.0 + attributes.x * 3.0 + sub[1] * 3.0,
		"max_mana": 105.0 + attributes.z + sub[7],
		"attack_power": attributes.x * .8 + attributes.y * .4 + sub[0] * .775 + sub[3] * .5,
		"armor": 1.0 + attributes.y * .22 + (sub[2] + sub[8]) * .35 + level,
		"block_chance": 2.25 + attributes.x * .025 + sub[2] * .125,
		"dodge_chance": 1.25 + attributes.y * .015 + sub[4] * .1,
		"crit_chance": 3.675 + attributes.y * .022 + sub[5] * .09,
		"crit_power": 20.0 + (sub[4] + sub[5]) * .3,
		"mana_regen": .75 + sub[7] * .005 + attributes.z * .005,
		"attack_interval": 2.0, "attack_windup": .55, "attack_range": 125.0,
		"weapon_damage": 0.0, "slam_range": 140.0, "slam_cost": 10.0, "slam_cooldown": 3.5,
	}

	for key in equipment:
		if key not in ["strength", "agility", "intellect"] and result.has(key):
			result[key] += equipment[key]
	var ranks := Talents.fresh() if talents.is_empty() else talents.duplicate(true)
	result.talents = ranks
	result.level = level
	result.attack_power += .1 * ranks.veteran * result.strength + level * ranks.aggressive
	result.max_health -= 3 * level * ranks.aggressive
	result.block_chance = 0.0 if ranks.aggressive > 0 else result.block_chance + 6 * ranks.mitigation
	if result.block_chance > 70:
		result.block_chance = 70 + 30 * (result.block_chance - 70) / (result.block_chance + 28)
	result.damage_multiplier = .95 if ranks.aggressive + ranks.defensive > 0 else 1.0
	return result

static func shield_slam(attack_power: float) -> float:
	return 20.0 + 1.6 * attack_power

static func physical_damage(raw: float, armor: float, blocked: bool = false, critical_power: float = 0.0) -> int:
	# Compatibility entry for earlier fixtures; gameplay calls Damage directly.
	return Damage.physical_damage(raw, armor, blocked, critical_power)

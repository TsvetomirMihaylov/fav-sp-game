extends RefCounted
## Canonical Warrior levels1–8. Sources and standalone rules: docs/campaign.md.

static func starting(level: int = 1, allocated: Array = []) -> Dictionary:
	assert(level >= 1 and level <= 8)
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
	return {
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
		"slam_range": 140.0, "slam_cost": 10.0, "slam_cooldown": 3.5,
	}

static func shield_slam(attack_power: float) -> float:
	return 20.0 + 1.6 * attack_power

static func physical_damage(raw: float, armor: float, blocked: bool = false, critical_power: float = 0.0) -> int:
	# Explicit standalone armor rule, applied once. No native damage interception.
	var amount := maxf(raw, 0) * (1.0 + critical_power / 100.0)
	if blocked:
		amount *= .5
	return maxi(0, int(amount / (1.0 + maxf(armor, 0) * .01)))

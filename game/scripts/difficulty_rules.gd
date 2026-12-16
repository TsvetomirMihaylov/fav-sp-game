extends RefCounted
## Base difficulties for the practice encounter. See docs/difficulties.md.
## VX/UVX are encounter objectives; UV means Empowered Heartcore, not UVX.

const IDS := ["normal", "legendary", "heartcore", "nightmare"]
const LABELS := ["Normal", "Legendary", "Heartcore", "Nightmare"]
# Initializers A7O/A8O/A9O/BBO and K8N (zone<9, ordinary BL unit).
const HEALTH_MULTIPLIERS := [1.0, 1.35, 1.435, 2.123]
const SCALE_ADDITIONS := [0.0, .35, 1.35, 1.65]
const DAMAGE_ADDITIONS := [0.0, 5.0, 8.0, 12.0]
# A00L (ACac): Cac1 levels1/2/3. Apply once to outgoing basic damage.
const ENRAGE := [1.0, 1.09, 1.15, 1.23]

static func valid(value: Variant) -> bool:
	return value is String and value in IDS

static func title(id: String) -> String:
	var index := IDS.find(id)
	return LABELS[index] if index >= 0 else "Unknown difficulty"

static func spider(id: String) -> Dictionary:
	return ordinary(id, 75.0, 5)

static func ordinary(id: String, base_health: float, enemy_level: int) -> Dictionary:
	assert(valid(id), "Unsupported difficulty")
	var index := IDS.find(id)
	# One solo hero. Preserve L8M/WZN integer health at both source setters.
	var scale: float = 1.3 + SCALE_ADDITIONS[index]
	var scaled_base := int(base_health * HEALTH_MULTIPLIERS[index])
	return {"max_health": float(int(scaled_base * scale * .985 + enemy_level * 6.25)),
		"damage_bonus": scale * .7 * 1.6 + enemy_level * .4 + DAMAGE_ADDITIONS[index],
		"enrage": ENRAGE[index]}

static func preview(id: String) -> String:
	var enemy := spider(id)
	return "Spider: %d HP · %.1f–%.1f attack before armor.\nYour Warrior's stats stay the same." % [enemy.max_health,
		(8.0 + enemy.damage_bonus) * enemy.enrage, (10.0 + enemy.damage_bonus) * enemy.enrage]

const GUIDE := """CURRENT CAMPAIGN BUILD
Create a level-one Warrior on Normal. Ordinary victories grant saved XP and gold. Level-ups grant four attribute points; press C to develop your character outside combat. Four opening quests connect Tol'Calm and Vormur Temple. Press J for your journal. Equipment, the full route and campaign bosses are still being built.

DEVELOPMENT ORDER
Complete each boss on Normal, then Legendary, then Heartcore before moving to the next boss. Broodmother comes first. UVX and Champion follow after that boss-by-boss campaign work.

BOSS OBJECTIVES AND LATER MODES
VX: boss-specific objectives and corresponding rewards.
UVX: additional Nightmare boss conditions; not an Empowered Heartcore synonym.
Champion: selected bosses, prescribed hero levels/builds and distinct balance.
Empowered Heartcore: empowered levels and their own damage/reward rules.
Task VX, Pioneer, Empowered Tower and Victorious General remain planned after their campaign dependencies.

This is fully single-player. Warcraft lobby requirements and loading codes are removed. A separate practice mode is not part of the current game plan."""

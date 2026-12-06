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
	assert(valid(id), "Unsupported difficulty")
	var index := IDS.find(id)
	# One solo hero. Preserve L8M/WZN integer health at both source setters.
	var scale: float = 1.3 + SCALE_ADDITIONS[index]
	var scaled_base := int(75.0 * HEALTH_MULTIPLIERS[index])
	return {"max_health": float(int(scaled_base * scale * .985 + 5.0 * 6.25)),
		"damage_bonus": scale * .7 * 1.6 + 5.0 * .4 + DAMAGE_ADDITIONS[index],
		"enrage": ENRAGE[index]}

static func preview(id: String) -> String:
	var enemy := spider(id)
	return "Spider: %d HP · %.1f–%.1f attack before armor.\nYour Warrior's stats stay the same." % [enemy.max_health,
		(8.0 + enemy.damage_bonus) * enemy.enrage, (10.0 + enemy.damage_bonus) * enemy.enrage]

const GUIDE := """PLAYABLE NOW
Normal, Legendary, Heartcore and Nightmare change the practice Spider's health and attack damage. A separate Normal Broodmother practice fight uses a temporary training loadout. Campaign balance is still in development.

BOSS OBJECTIVES — BROODMOTHER PRACTICE AVAILABLE
VX: complete a boss's special objective for its challenge rewards. In Normal Broodmother practice, preserving every egg gives a VX practice result. Campaign loot, records and other bosses are still to come.
Ultra VX (UVX): additional Nightmare boss objectives. Broodmother's help also asks you to preserve the hatchlings. The full phase and reward conditions will be implemented with the boss.

ORIGINAL GAME MODES — NOT YET PORTED
Champion: a selected boss challenge with a fixed-level hero and its own balance. Separate from Heartcore despite sharing some source rules.
Empowered Heartcore: Heartcore with empowered levels 2–6 and additional damage, defense and reward rules. Separate from Ultra VX.
Task VX: an ordered story-boss challenge on Heartcore with limited teleports and World Level progression.
Empowered Tower: a Nightmare variant for the Ommog Tower, with advanced hero requirements.
Pioneer: a World Level 0 challenge with boss-specific hero-level limits.
Victorious General: a fresh-character challenge ending at The Twins in VX, with its own balance.
Practice: unlimited retries and encounter training; separate reward records are planned. This prototype already allows camp retries and local saves.
Hero Test: a character/build testing mode, to be added with equipment and build selection.

Single-player saves will preserve challenge runs. Warcraft host selection, lobby timers and save codes will not return."""

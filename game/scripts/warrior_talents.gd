extends RefCounted
## Early Warrior choices. Source/adaptations: docs/warrior-build.md.
const DEFINITIONS := {
	"slam": {"name": "Shield Slam", "level": 1, "max": 1, "help": "Q · 10 mana · 3.5s. Strike for 20 + 1.6 × AP."},
	"charge": {"name": "Charge", "level": 1, "max": 1, "help": "1 · 20 mana · 15s. Rush to a target; 40 + 2.2 × AP damage and knockback. Nearby enemies take 45% once."},
	"bellow": {"name": "Intimidating Bellow", "level": 1, "max": 1, "help": "2 · 10 mana · 12s. 14 + 1.25 × AP damage. For 15s: −12% attack damage, −15% movement and −20% attack speed."},
	"aggressive": {"name": "Aggressive Stance", "level": 2, "max": 1, "excludes": "defensive", "help": "+1 AP and −3 max HP per level. Cannot block. 5% less incoming damage. Excludes Defensive Stance."},
	"defensive": {"name": "Defensive Stance", "level": 2, "max": 1, "excludes": "aggressive", "help": "5% less incoming damage. Enables Mitigation. Excludes Aggressive Stance."},
	"improved_slam": {"name": "Improved Shield Slam", "level": 4, "max": 3, "requires": "slam", "help": "Stuns ordinary targets; +16% boss Slam damage per rank. Rank 3: Aggressive grants +100 critical power for 1s; Defensive reflects basic hits for 1.5s."},
	"whirl": {"name": "Whirlslash", "level": 4, "max": 1, "help": "3 · 15 mana · 5s. After 0.25s, hit nearby enemies for 14 + 1.4 × AP. No target needed."},
	"mitigation": {"name": "Mitigation", "level": 6, "max": 2, "requires": "defensive", "help": "+6 percentage points of block chance per rank. Requires Defensive Stance."},
	"improved_charge": {"name": "Improved Charge", "level": 8, "max": 1, "requires": "charge", "help": "Solo adaptation: +25% Charge damage and +1s stun against ordinary enemies. Bosses receive the damage bonus only. Requires Charge; works in either stance."},
	"veteran": {"name": "Battle Veteran", "level": 8, "max": 3, "help": "Adds 10% of Strength to AP per rank."},
}
const COOLDOWNS := {"charge": 15.0, "bellow": 12.0, "whirl": 5.0}
const COSTS := {"charge": 20.0, "bellow": 10.0, "whirl": 15.0}

static func fresh(learn_slam: bool = true) -> Dictionary:
	var result := {}
	for id in DEFINITIONS:
		result[id] = 1 if id == "slam" and learn_slam else 0
	return result

static func budget(level: int) -> int:
	return 1 + int(level / 2.0)

static func unspent(ranks: Dictionary, level: int) -> int:
	var spent := 0
	for rank in ranks.values():
		spent += int(rank)
	return budget(level) - spent

static func valid(ranks: Variant, level: int) -> bool:
	if not ranks is Dictionary or ranks.size() != DEFINITIONS.size():
		return false
	for id in DEFINITIONS:
		var rank: Variant = ranks.get(id)
		var d: Dictionary = DEFINITIONS[id]
		if not (rank is int or rank is float) or not is_finite(float(rank)) or rank != floorf(rank) or rank < 0 or rank > d.max:
			return false
	for id in DEFINITIONS:
		var rank: float = ranks[id]
		var d: Dictionary = DEFINITIONS[id]
		if rank > 0:
			if level < d.level or ranks.get(d.get("excludes", ""), 0) > 0:
				return false
			for key in ["requires", "also_requires"]:
				if d.has(key) and ranks.get(d[key], -1) != DEFINITIONS[d[key]].max:
					return false
	return unspent(ranks, level) >= 0

static func learn_error(ranks: Dictionary, level: int, id: String) -> String:
	if not DEFINITIONS.has(id):
		return "Unknown talent."
	var d: Dictionary = DEFINITIONS[id]
	if ranks[id] >= d.max:
		return "Maximum rank learned."
	if level < d.level:
		return "Requires level %d." % d.level
	if unspent(ranks, level) <= 0:
		return "No unspent talent points."
	if ranks.get(d.get("excludes", ""), 0) > 0:
		return "Incompatible stance."
	for key in ["requires", "also_requires"]:
		if d.has(key) and ranks[d[key]] < DEFINITIONS[d[key]].max:
			return "Requires %s." % DEFINITIONS[d[key]].name
	return ""

static func cooldowns() -> Dictionary:
	return {"charge": 0.0, "bellow": 0.0, "whirl": 0.0}

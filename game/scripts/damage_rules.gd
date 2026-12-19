extends RefCounted
## Shared, event-local damage arithmetic. No RNG, actor mutation or saved totals.
## Callers roll crit/block/dodge and pass a snapshot of this hit's inputs.
## Standalone armor rule: crit, optional half-damage block, armor once, truncate once.

static func physical_damage(raw: float, armor: float, blocked: bool = false, critical_power: float = 0.0) -> int:
	# Explicit standalone armor rule, applied once. No native damage interception.
	var amount := maxf(raw, 0) * (1.0 + critical_power / 100.0)
	if blocked:
		amount *= .5
	return maxi(0, int(amount / (1.0 + maxf(armor, 0) * .01)))

static func spell_damage(raw: float, resistance: float = 0.0) -> float:
	# Standalone fractional spell damage; armor/block do not apply. No resistance
	# is granted by the current canonical build. Later gear supplies this input.
	return maxf(0, raw) * (1.0 - clampf(resistance, 0.0, 1.0))

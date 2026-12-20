extends RefCounted
## Rebuild derived stats from canonical, validated progression; never save totals.
## This is the campaign entry point for future talent/equipment composition.
const Equipment = preload("res://scripts/equipment.gd")
const Progression = preload("res://scripts/progression.gd")
const Warrior = preload("res://scripts/warrior_stats.gd")

static func stats(progression: Dictionary) -> Dictionary:
	assert(Progression.valid(progression))
	return Warrior.starting(Progression.level(int(progression.xp)), progression.allocated, progression.talents, Equipment.bonuses(progression.inventory))

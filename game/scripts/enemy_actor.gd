extends RefCounted
## An encounter-owned actor. IDs identify instances; kind identifies the definition.
const Difficulty = preload("res://scripts/difficulty_rules.gd")
var id: String
var kind: String
var name: String
var spawn: Vector2
var position: Vector2
var health: float
var max_health: float
var damage_bonus: float
var enrage: float
var armor := 13.0
var interval := 1.4
var windup_duration := .5
var damage_min := 8
var damage_max := 10
var attack_remaining := 0.0
var windup := 0.0
var phase := "idle"

func _init(actor_id: String, enemy_kind: String, difficulty: String, origin: Vector2) -> void:
	id = actor_id
	kind = enemy_kind
	spawn = origin
	name = "Spider"
	var profile := Difficulty.spider(difficulty)
	if kind == "gnoll":
		name = "Gnoll Fighter"
		armor = 11
		interval = 1.45
		windup_duration = .3
		damage_min = 4
		damage_max = 5
		profile = Difficulty.ordinary(difficulty, 40, 1)
	elif kind == "none":
		name = ""
	max_health = profile.max_health
	damage_bonus = profile.damage_bonus
	enrage = profile.enrage
	reset()

func reset() -> void:
	health = 0.0 if kind == "none" else max_health
	position = spawn
	attack_remaining = 0
	windup = 0
	phase = "dead" if kind == "none" else "idle"

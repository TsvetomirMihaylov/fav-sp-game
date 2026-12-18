extends RefCounted
## First ordinary encounter. Rewards are committed by the campaign controller.

const Damage = preload("res://scripts/damage_rules.gd")
const Stats = preload("res://scripts/warrior_stats.gd")
const Difficulty = preload("res://scripts/difficulty_rules.gd")
const SPAWN := Vector2(890, 330)
const CAMP := Vector2(230, 340)
const SPIDER_ARMOR := 13.0
const SPIDER_SPEED := 275.0
const SPIDER_RANGE := 100.0
const SPIDER_INTERVAL := 1.4
const SPIDER_WINDUP := .5
const LEASH := 350.0

var enemy_id := "spider"
var enemy_name := "Spider"
var enemy_armor := SPIDER_ARMOR
var enemy_interval := SPIDER_INTERVAL
var enemy_windup := SPIDER_WINDUP
var enemy_damage_min := 8
var enemy_damage_max := 10
var stats := Stats.starting()
var rng := RandomNumberGenerator.new()
var health: float
var mana: float
var slam_remaining := 0.0
var attack_remaining := 0.0
var hero_windup := 0.0
var spider_max_health := 127.0
var spider_damage_bonus := 3.456
var spider_enrage := 1.0
var spider_health := 127.0
var spider_position := SPAWN
var spider_attack_remaining := 0.0
var spider_windup := 0.0
var spider_phase := "idle"
var selected := false
var auto_attack := false
var events: Array[Dictionary] = []

func _init(seed_value: int = -1, difficulty: String = "normal", encounter: String = "spider") -> void:
	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	health = stats.max_health
	mana = stats.max_mana
	enemy_id = encounter
	var enemy := Difficulty.spider(difficulty)
	if encounter == "gnoll":
		enemy_name = "Gnoll Fighter"
		enemy_armor = 11.0
		enemy_interval = 1.45
		enemy_windup = .3
		enemy_damage_min = 4
		enemy_damage_max = 5
		enemy = Difficulty.ordinary(difficulty, 40.0, 1)
	elif encounter == "none":
		enemy_name = ""
		spider_phase = "dead"
	spider_max_health = enemy.max_health
	spider_damage_bonus = enemy.damage_bonus
	spider_enrage = enemy.enrage
	spider_health = 0.0 if enemy_id == "none" else spider_max_health

func restore(data: Dictionary) -> void:
	health = data.health
	mana = data.mana
	slam_remaining = data.slam_remaining
	if data.spider_defeated:
		spider_health = 0
		spider_phase = "dead"

func snapshot() -> Dictionary:
	return {"health": health, "mana": mana, "slam_remaining": slam_remaining,
		"spider_defeated": spider_health <= 0}

func can_save() -> bool:
	return health > 0 and spider_phase in ["idle", "dead"] and hero_windup <= 0

func select_spider() -> void:
	if health > 0 and spider_health > 0 and spider_phase != "returning":
		selected = true
		auto_attack = true

func cancel_attack() -> void:
	auto_attack = false
	hero_windup = 0

func needs_approach(position: Vector2) -> bool:
	return auto_attack and selected and spider_health > 0 and spider_phase != "returning" and position.distance_to(spider_position) > stats.attack_range - 8

func cast_slam(position: Vector2) -> String:
	if health <= 0:
		return "You are defeated. Return to camp to retry."
	if not selected or spider_health <= 0:
		return "Select the %s first." % enemy_name
	if spider_phase == "returning":
		return "The %s is retreating." % enemy_name
	if position.distance_to(spider_position) > stats.slam_range:
		return "Move closer for Shield Slam."
	if slam_remaining > 0:
		return "Shield Slam is recharging."
	if mana < stats.slam_cost:
		return "Not enough mana."
	mana -= stats.slam_cost
	slam_remaining = stats.slam_cooldown
	var base: float = Stats.shield_slam(stats.attack_power)
	var varied: float = rng.randf_range(base * .955, base * 1.045)
	_hit_spider(varied, "Shield Slam")
	return ""

func rest(position: Vector2) -> String:
	if not can_save():
		return "Finish the fight or escape before resting."
	if position.distance_to(CAMP) > 110:
		return "Return to the campfire to rest."
	reset()
	return ""

func reset() -> void:
	health = stats.max_health
	mana = stats.max_mana
	slam_remaining = 0
	attack_remaining = 0
	hero_windup = 0
	spider_health = 0.0 if enemy_id == "none" else spider_max_health
	spider_position = SPAWN
	spider_phase = "dead" if enemy_id == "none" else "idle"
	spider_attack_remaining = 0
	spider_windup = 0
	selected = false
	auto_attack = false
	events.clear()

func step(delta: float, position: Vector2) -> void:
	if health <= 0:
		return
	slam_remaining = maxf(0, slam_remaining - delta)
	attack_remaining = maxf(0, attack_remaining - delta)
	mana = minf(stats.max_mana, mana + stats.mana_regen * delta)
	if spider_health <= 0:
		return
	var distance := position.distance_to(spider_position)
	if spider_phase == "idle" and distance <= 250:
		spider_phase = "chasing"
	if spider_phase in ["chasing", "attacking"] and position.distance_to(SPAWN) > LEASH:
		spider_phase = "returning"
		spider_windup = 0
		cancel_attack()
	if spider_phase == "returning":
		spider_position = spider_position.move_toward(SPAWN, SPIDER_SPEED * delta)
		if spider_position.distance_to(SPAWN) < 1:
			spider_phase = "idle"
			spider_health = 0.0 if enemy_id == "none" else spider_max_health
			spider_attack_remaining = 0
		return
	if hero_windup > 0:
		hero_windup = maxf(0, hero_windup - delta)
		if hero_windup == 0 and distance <= stats.attack_range:
			_hit_spider(rng.randi_range(2, 5) + stats.strength, "Attack")
	elif auto_attack and selected and distance <= stats.attack_range and attack_remaining == 0:
		hero_windup = stats.attack_windup
		attack_remaining = stats.attack_interval
	if spider_health <= 0:
		return
	spider_attack_remaining = maxf(0, spider_attack_remaining - delta)
	if spider_windup > 0:
		spider_windup = maxf(0, spider_windup - delta)
		if spider_windup == 0:
			if distance <= SPIDER_RANGE:
				_hit_hero()
			else:
				events.append({"text": enemy_name + " missed", "target": "hero"})
			spider_phase = "chasing"
	elif spider_phase == "chasing":
		if distance > SPIDER_RANGE - 8:
			spider_position = spider_position.move_toward(position, minf(SPIDER_SPEED * delta, distance - (SPIDER_RANGE - 8)))
		elif spider_attack_remaining == 0:
			spider_windup = enemy_windup
			spider_attack_remaining = enemy_interval
			spider_phase = "attacking"

func _hit_spider(raw: float, ability: String) -> void:
	if spider_health <= 0:
		return
	var critical: bool = rng.randf() * 100.0 < stats.crit_chance
	var damage: int = Damage.physical_damage(raw, enemy_armor, false, stats.crit_power if critical else 0.0)
	spider_health = maxf(0, spider_health - damage)
	if spider_phase == "idle":
		spider_phase = "chasing"
	events.append({"text": "%s %d%s" % [ability, damage, "!" if critical else ""], "target": "spider"})
	if spider_health == 0:
		spider_phase = "dead"
		spider_windup = 0
		cancel_attack()
		events.append({"kind": "enemy_killed", "enemy": enemy_id, "text": enemy_name + " defeated", "target": "world"})

func _hit_hero() -> void:
	if rng.randf() * 100.0 < stats.dodge_chance:
		events.append({"text": "Dodge", "target": "hero"})
		return
	var blocked: bool = rng.randf() * 100.0 < stats.block_chance
	var raw: float = (rng.randi_range(enemy_damage_min, enemy_damage_max) + spider_damage_bonus) * spider_enrage
	var damage: int = Damage.physical_damage(raw, stats.armor, blocked)
	health = maxf(0, health - damage)
	events.append({"text": "%s%d" % ["Block · " if blocked else "−", damage], "target": "hero"})
	if health == 0:
		cancel_attack()
		spider_windup = 0
		events.append({"text": "Defeated", "target": "world"})

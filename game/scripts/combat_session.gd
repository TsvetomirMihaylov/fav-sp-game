extends RefCounted
## First ordinary encounter. Rewards are committed by the campaign controller.

const Supplies = preload("res://scripts/supplies.gd")
const Talents = preload("res://scripts/warrior_talents.gd")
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

const Effects = preload("res://scripts/timed_effects.gd")
var effects := Effects.new()
var supply_timers := Supplies.timers()
var skill_cooldowns := Talents.cooldowns()
var whirl_windup := 0.0
var charge_target_id := ""
var charge_hits: Array[String] = []
const Navigation = preload("res://scripts/local_navigation.gd")
const Actor = preload("res://scripts/enemy_actor.gd")
var primary := Actor.new("enemy_1", "spider", "normal", SPAWN)
var actors: Dictionary = {"enemy_1": primary}
var encounter_id := "internal"
var cycle := 0
var target_id := ""
var windup_target_id := ""

var enemy_id: String:
	get: return primary.kind
	set(value): primary.kind = value
var enemy_name: String:
	get: return primary.name
	set(value): primary.name = value
var enemy_armor: float:
	get: return primary.armor
	set(value): primary.armor = value
var enemy_interval: float:
	get: return primary.interval
	set(value): primary.interval = value
var enemy_windup: float:
	get: return primary.windup_duration
	set(value): primary.windup_duration = value
var enemy_damage_min: int:
	get: return primary.damage_min
	set(value): primary.damage_min = value
var enemy_damage_max: int:
	get: return primary.damage_max
	set(value): primary.damage_max = value
var stats := Stats.starting()
var rng := RandomNumberGenerator.new()
var reward_rng := RandomNumberGenerator.new()
var loot_rng := RandomNumberGenerator.new()
var health: float
var mana: float
var slam_remaining := 0.0
var attack_remaining := 0.0
var hero_windup := 0.0
var spider_max_health: float:
	get: return primary.max_health
	set(value): primary.max_health = value
var spider_damage_bonus: float:
	get: return primary.damage_bonus
	set(value): primary.damage_bonus = value
var spider_enrage: float:
	get: return primary.enrage
	set(value): primary.enrage = value
var spider_health: float:
	get: return primary.health
	set(value): primary.health = value
var spider_position: Vector2:
	get: return primary.position
	set(value): primary.position = value
var spider_attack_remaining: float:
	get: return primary.attack_remaining
	set(value): primary.attack_remaining = value
var spider_windup: float:
	get: return primary.windup
	set(value): primary.windup = value
var spider_phase: String:
	get: return primary.phase
	set(value): primary.phase = value
var selected := false
var auto_attack := false
var events: Array[Dictionary] = []

func _init(seed_value: int = -1, difficulty: String = "normal", encounter: String = "spider") -> void:
	if seed_value < 0:
		rng.randomize()
		reward_rng.randomize()
		loot_rng.randomize()
	else:
		rng.seed = seed_value
		reward_rng.seed = seed_value ^ 0x5EED
		loot_rng.seed = seed_value ^ 0x1007
	health = stats.max_health
	mana = stats.max_mana
	primary = Actor.new("enemy_1", encounter, difficulty, SPAWN)
	actors = {primary.id: primary}

func add_enemy(id: String, kind: String, difficulty: String, spawn: Vector2) -> bool:
	if id.is_empty() or id == "hero" or actors.has(id) or kind not in ["spider", "gnoll"]:
		return false
	actors[id] = Actor.new(id, kind, difficulty, spawn)
	return true

func apply_effect(actor_id: String, key: String, duration: float, modifiers: Dictionary) -> bool:
	if health <= 0:
		return false
	if actor_id != "hero":
		var enemy = actors.get(actor_id)
		if enemy == null or enemy.health <= 0 or enemy.phase == "returning":
			return false
	return effects.apply(actor_id, key, duration, modifiers)

func target() -> RefCounted:
	return actors.get(target_id)

func select_target(id: String) -> bool:
	var enemy = actors.get(id)
	if health <= 0 or enemy == null or enemy.health <= 0 or enemy.phase == "returning":
		return false
	if target_id != id:
		cancel_attack()
		cancel_charge()
	target_id = id
	selected = true
	auto_attack = true
	return true

func target_position() -> Vector2:
	var enemy = target()
	return enemy.position if enemy != null else primary.position

func restore(data: Dictionary, record: Dictionary = {}) -> void:
	if not effects.is_empty() or (actors.size() > 1 and record.is_empty()):
		return
	health = data.health
	mana = data.mana
	supply_timers = data.get("supplies", Supplies.timers()).duplicate(true)
	slam_remaining = data.slam_remaining
	skill_cooldowns = data.get("skill_cooldowns", Talents.cooldowns()).duplicate(true)
	if not record.is_empty():
		cycle = int(record.cycle)
	for enemy in actors.values():
		var dead: bool = record.actors.get(enemy.id, false) if not record.is_empty() else data.spider_defeated
		if dead:
			enemy.health = 0
			enemy.phase = "dead"

func snapshot() -> Dictionary:
	if not effects.is_empty():
		return {}
	return {"health": health, "mana": mana, "slam_remaining": slam_remaining,
		"supplies": supply_timers.duplicate(true), "skill_cooldowns": skill_cooldowns.duplicate(true), "spider_defeated": actors.values().all(func(enemy): return enemy.health <= 0)}

func can_save() -> bool:
	return effects.is_empty() and charge_target_id.is_empty() and whirl_windup <= 0 and health > 0 and hero_windup <= 0 and actors.values().all(func(enemy): return enemy.phase in ["idle", "dead"])

func select_spider() -> void:
	select_target(primary.id)

func cancel_attack() -> void:
	auto_attack = false
	hero_windup = 0
	windup_target_id = ""

func needs_approach(position: Vector2) -> bool:
	var enemy = target()
	return auto_attack and selected and enemy != null and enemy.health > 0 and enemy.phase != "returning" and position.distance_to(enemy.position) > stats.attack_range - 8

func cast_slam(position: Vector2) -> String:
	if stats.talents.slam == 0:
		return "Learn Shield Slam in Talents first."
	if not charge_target_id.is_empty():
		return "Finish the charge first."
	var enemy = target()
	if health <= 0:
		return "You are defeated. Return to camp to retry."
	if not selected or enemy == null or enemy.health <= 0:
		return "Select the %s first." % enemy_name
	if enemy.phase == "returning":
		return "The %s is retreating." % enemy_name
	if position.distance_to(enemy.position) > stats.slam_range:
		return "Move closer for Shield Slam."
	if slam_remaining > 0:
		return "Shield Slam is recharging."
	if mana < stats.slam_cost:
		return "Not enough mana."
	mana -= stats.slam_cost
	slam_remaining = stats.slam_cooldown
	var base: float = Stats.shield_slam(stats.attack_power)
	var varied: float = rng.randf_range(base * .955, base * 1.045)
	_hit_enemy(enemy, varied, "Shield Slam")
	if stats.talents.improved_slam > 0 and enemy.health > 0:
		enemy.windup = 0
		enemy.phase = "chasing"
		apply_effect(enemy.id, "slam_stun", 1.99 + stats.level * .01 + 2 * stats.talents.aggressive, {"stun": 1})
	if stats.talents.improved_slam >= 3:
		if stats.talents.aggressive > 0:
			apply_effect("hero", "slam_power", 1, {"crit_power_bonus": 100})
		elif stats.talents.defensive > 0:
			apply_effect("hero", "slam_reflection", 1.5, {"reflect": 1})
	return ""

func cast_skill(id: String, position: Vector2) -> String:
	if not Talents.COOLDOWNS.has(id) or stats.talents.get(id, 0) <= 0:
		return "Learn this skill in Talents first."
	if health <= 0 or not charge_target_id.is_empty() or whirl_windup > 0:
		return "Finish your current action first."
	if skill_cooldowns[id] > 0 or mana < Talents.COSTS[id]:
		return "This skill needs mana and a ready cooldown."
	var enemy = target()
	if id != "whirl":
		if enemy == null or enemy.health <= 0 or enemy.phase == "returning":
			return "Select a living target first."
		if position.distance_to(enemy.position) > (750.0 if id == "charge" else 200.0):
			return "Move closer to the target."
		if id == "charge" and navigate(position, enemy.position, 1, "hero", stats.attack_range - 8).is_equal_approx(position) and position.distance_to(enemy.position) > stats.attack_range:
			return "No clear route to that target."
	mana -= Talents.COSTS[id]
	skill_cooldowns[id] = Talents.COOLDOWNS[id]
	cancel_attack()
	if id == "whirl":
		whirl_windup = .25
	elif id == "charge":
		charge_target_id = enemy.id
		charge_hits.clear()
	else:
		_hit_enemy(enemy, (14 + 1.25 * stats.attack_power) * rng.randf_range(.955, 1.045), "Bellow")
		apply_effect(enemy.id, "bellow", 15, {"attack_reduction": .12, "movement_reduction": .15, "attack_speed_reduction": .2})
	return ""

func cancel_charge() -> void:
	charge_target_id = ""
	charge_hits.clear()

func charge_move(position: Vector2, delta: float) -> Vector2:
	var enemy = actors.get(charge_target_id)
	if health <= 0 or enemy == null or enemy.health <= 0 or enemy.phase == "returning":
		cancel_charge()
		return position
	var next := navigate(position, enemy.position, 1120 * delta, "hero", stats.attack_range - 8)
	for other in actors.values():
		if other != enemy and other.health > 0 and other.phase != "returning" and not other.id in charge_hits and other.position.distance_to(next) <= 100:
			charge_hits.append(other.id)
			_hit_enemy(other, .45 * (40 + 2.2 * stats.attack_power) * (1 + .25 * stats.talents.improved_charge), "Charge sweep")
	if next.distance_to(enemy.position) <= stats.attack_range:
		_hit_enemy(enemy, (40 + 2.2 * stats.attack_power) * (1 + .25 * stats.talents.improved_charge) * rng.randf_range(.955, 1.045), "Charge")
		if enemy.health > 0:
			enemy.windup = 0
			enemy.phase = "chasing"
			var pushed: Vector2 = enemy.position + next.direction_to(enemy.position) * 70
			pushed = pushed.clamp(Navigation.BOUNDS.position, Navigation.BOUNDS.end - Vector2.ONE)
			enemy.position = constrain_move(enemy.position, pushed, enemy.id)
			apply_effect(enemy.id, "charge_stun", 1.25 if stats.talents.improved_charge > 0 else .25, {"stun": 1})
		cancel_charge()
	elif next.is_equal_approx(position):
		cancel_charge()
	return next

func rest(position: Vector2) -> String:
	if not can_save():
		return "Finish the fight or escape before resting."
	if position.distance_to(CAMP) > 110:
		return "Return to the campfire to rest."
	reset()
	return ""

func reset() -> void:
	effects.clear()
	skill_cooldowns = Talents.cooldowns()
	whirl_windup = 0
	cancel_charge()
	health = stats.max_health
	mana = stats.max_mana
	slam_remaining = 0
	attack_remaining = 0
	hero_windup = 0
	for enemy in actors.values():
		enemy.reset()
	target_id = ""
	windup_target_id = ""
	selected = false
	auto_attack = false
	events.clear()

func step(delta: float, position: Vector2) -> void:
	if health <= 0:
		return
	mana = Supplies.step(delta, supply_timers, mana, stats.max_mana)
	effects.advance(delta)
	for id in skill_cooldowns:
		skill_cooldowns[id] = maxf(0, skill_cooldowns[id] - delta)
	if whirl_windup > 0:
		whirl_windup = maxf(0, whirl_windup - delta)
		if whirl_windup == 0:
			for enemy in actors.values():
				if enemy.health > 0 and enemy.phase != "returning" and position.distance_to(enemy.position) <= 175:
					_hit_enemy(enemy, (14 + 1.4 * stats.attack_power) * rng.randf_range(.955, 1.045), "Whirlslash")
	slam_remaining = maxf(0, slam_remaining - delta)
	attack_remaining = maxf(0, attack_remaining - delta)
	mana = minf(stats.max_mana, mana + stats.mana_regen * delta)
	for enemy in actors.values():
		if enemy.health <= 0:
			continue
		if enemy.phase == "idle" and position.distance_to(enemy.position) <= 250:
			enemy.phase = "chasing"
		if enemy.phase in ["chasing", "attacking"] and position.distance_to(enemy.spawn) > LEASH:
			enemy.phase = "returning"
			effects.clear_actor(enemy.id)
			enemy.windup = 0
			if target_id == enemy.id:
				cancel_attack()
	var victim = target()
	if hero_windup > 0:
		hero_windup = maxf(0, hero_windup - delta)
		if hero_windup == 0:
			var locked = actors.get(windup_target_id)
			windup_target_id = ""
			if locked != null and locked.health > 0 and locked.phase != "returning" and position.distance_to(locked.position) <= stats.attack_range:
				_hit_enemy(locked, rng.randi_range(2, 5) + stats.strength + stats.weapon_damage, "Attack")
	elif auto_attack and selected and victim != null and victim.health > 0 and victim.phase != "returning" and position.distance_to(victim.position) <= stats.attack_range and attack_remaining == 0:
		hero_windup = stats.attack_windup
		windup_target_id = victim.id
		attack_remaining = stats.attack_interval
	for enemy in actors.values():
		if health <= 0:
			break
		_step_enemy(enemy, delta, position)

func _step_enemy(enemy: RefCounted, delta: float, position: Vector2) -> void:
	if enemy.health <= 0:
		return
	if enemy.phase == "returning":
		enemy.position = navigate(enemy.position, enemy.spawn, SPIDER_SPEED * delta, enemy.id)
		if enemy.position.distance_to(enemy.spawn) < 1:
			enemy.phase = "idle"
			enemy.health = enemy.max_health
			enemy.attack_remaining = 0
		return
	var modifiers := effects.factors(enemy.id)
	if modifiers.stunned:
		return
	var distance := position.distance_to(enemy.position)
	enemy.attack_remaining = maxf(0, enemy.attack_remaining - delta)
	if enemy.windup > 0:
		enemy.windup = maxf(0, enemy.windup - delta)
		if enemy.windup == 0:
			if distance <= SPIDER_RANGE:
				_hit_hero(enemy)
			else:
				events.append({"text": enemy.name + " missed", "target": "hero", "source_id": enemy.id})
			enemy.phase = "chasing"
	elif enemy.phase == "chasing":
		if distance > SPIDER_RANGE - 8 + .01:
			enemy.position = navigate(enemy.position, position, SPIDER_SPEED * modifiers.movement_multiplier * delta, enemy.id, SPIDER_RANGE - 8)
		elif enemy.attack_remaining == 0:
			enemy.windup = enemy.windup_duration
			enemy.attack_remaining = enemy.interval / modifiers.attack_speed_multiplier
			enemy.phase = "attacking"

func navigate(from: Vector2, goal: Vector2, movement: float, moving_id: String = "hero", stop_distance: float = 0) -> Vector2:
	if movement <= 0 or from.distance_to(goal) <= stop_distance + .01:
		return from
	var endpoint := goal.move_toward(from, stop_distance).clamp(Navigation.BOUNDS.position, Navigation.BOUNDS.end - Vector2.ONE)
	var blockers: Array[Vector2] = []
	for enemy in actors.values():
		if enemy.id != moving_id and enemy.health > 0 and enemy.kind != "none":
			blockers.append(enemy.position)
	var path := Navigation.route(from, endpoint, blockers)
	if path.is_empty() and stop_distance > 0:
		# The nearest point on attack range may be occupied by another enemy.
		var best_cost := INF
		for i in range(Navigation.SAMPLES):
			var alternative := goal + Vector2.from_angle(TAU * i / Navigation.SAMPLES) * stop_distance
			var candidate := Navigation.route(from, alternative, blockers)
			if candidate.is_empty():
				continue
			var cost := 0.0
			var previous := from
			for waypoint in candidate:
				cost += previous.distance_to(waypoint)
				previous = waypoint
			if cost < best_cost:
				best_cost = cost
				path = candidate
	if path.is_empty():
		return from
	# One segment per tick avoids cutting across a corner when movement is large.
	return constrain_move(from, from.move_toward(path[0], movement), moving_id)

func constrain_move(from: Vector2, desired: Vector2, moving_id: String = "hero") -> Vector2:
	# Swept circle stops prevent tunneling through a live enemy, even on a long step.
	var travel := desired - from
	var fraction := 1.0
	var length_squared := travel.length_squared()
	if length_squared == 0:
		return from
	for enemy in actors.values():
		if enemy.id == moving_id or enemy.health <= 0 or enemy.kind == "none":
			continue
		var offset: Vector2 = from - enemy.position
		var radius := 40.0
		var c := offset.length_squared() - radius * radius
		var dot := offset.dot(travel)
		if c < 0:
			if dot < 0:
				fraction = 0
			continue
		var discriminant := dot * dot - length_squared * c
		if discriminant >= 0:
			var hit := (-dot - sqrt(discriminant)) / length_squared
			if hit >= 0 and hit <= fraction:
				fraction = maxf(0, hit - .001)
	return from + travel * fraction

func _hit_spider(raw: float, ability: String) -> void:
	_hit_enemy(primary, raw, ability)

func _hit_enemy(enemy: RefCounted, raw: float, ability: String, can_crit: bool = true) -> void:
	if enemy.health <= 0:
		return
	var critical: bool = can_crit and rng.randf() * 100.0 < stats.crit_chance
	var attacker := effects.factors("hero")
	var defender := effects.factors(enemy.id)
	if ability == "Attack":
		raw *= attacker.attack_multiplier
	raw *= defender.physical_multiplier
	var damage: int = Damage.physical_damage(raw, enemy.armor, false, stats.crit_power + attacker.crit_power_bonus if critical else 0.0)
	enemy.health = maxf(0, enemy.health - damage)
	if enemy.phase == "idle":
		enemy.phase = "chasing"
	events.append({"text": "%s %d%s" % [ability, damage, "!" if critical else ""], "target": "spider" if enemy == primary else enemy.id, "target_id": enemy.id})
	if enemy.health == 0:
		enemy.phase = "dead"
		effects.clear_actor(enemy.id)
		enemy.windup = 0
		if target_id == enemy.id:
			cancel_attack()
		events.append({"kind": "enemy_killed", "enemy": enemy.kind, "actor_id": enemy.id, "area": encounter_id, "cycle": cycle, "text": enemy.name + " defeated", "target": "world"})

func _hit_hero(enemy: RefCounted = null) -> void:
	if enemy == null:
		enemy = primary
	if rng.randf() * 100.0 < stats.dodge_chance:
		events.append({"text": "Dodge", "target": "hero", "source_id": enemy.id})
		return
	var blocked: bool = rng.randf() * 100.0 < stats.block_chance
	var raw: float = (rng.randi_range(enemy.damage_min, enemy.damage_max) + enemy.damage_bonus) * enemy.enrage
	raw *= effects.factors(enemy.id).attack_multiplier * effects.factors("hero").physical_multiplier * stats.damage_multiplier
	var damage: int = Damage.physical_damage(raw, stats.armor, blocked)
	health = maxf(0, health - damage)
	events.append({"text": "%s%d" % ["Block · " if blocked else "−", damage], "target": "hero", "source_id": enemy.id})
	if effects.factors("hero").reflect > 0:
		_hit_enemy(enemy, damage, "Reflection", false)
	if health == 0:
		whirl_windup = 0
		cancel_charge()
		effects.clear()
		cancel_attack()
		for actor in actors.values():
			actor.windup = 0
		events.append({"text": "Defeated", "target": "world"})

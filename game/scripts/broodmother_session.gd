extends RefCounted
## Normal-only combat rehearsal. Training loadout is not a campaign character.

const Phase = preload("res://scripts/broodmother_phase.gd")
const Stats = preload("res://scripts/warrior_stats.gd")
const HERO_HP := 2600.0
const HERO_MANA := 400.0
const HERO_ARMOR := 35.0
const HERO_AP := 180.0
const BOSS_HP := 4097.0 # int(2650 * 1.3 * 1.175 + 8 * 6.25), Normal solo K8N.
const HERO_SPEED := 300.0

var phase := Phase.new()
var rng := RandomNumberGenerator.new()
var hero := Phase.ENTRY
var destination := hero
var health := HERO_HP
var mana := HERO_MANA
var boss := Phase.BOSS_START
var boss_health := BOSS_HP
var boss_windup := 0.0
var boss_cooldown := 0.0
var attack_cooldown := 0.0
var attack_windup := 0.0
var slam_cooldown := 0.0
var potion_cooldown := 0.0
var potions := 3
var root_remaining := 0.0
var target := -1 # -1 none, 0 boss, positive entity ID.
var auto_attack := false
var entities: Array[Dictionary] = []
var hazards: Array[Dictionary] = []
var next_id := 1
var message := "Click Broodmother to engage. Preserve eggs for VX."

func _init(seed_value: int = -1) -> void:
	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value

func reset() -> void:
	phase = Phase.new()
	hero = Phase.ENTRY
	destination = hero
	health = HERO_HP
	mana = HERO_MANA
	boss = Phase.BOSS_START
	boss_health = BOSS_HP
	boss_windup = 0
	boss_cooldown = 0
	attack_cooldown = 0
	attack_windup = 0
	slam_cooldown = 0
	potion_cooldown = 0
	potions = 3
	root_remaining = 0
	target = -1
	auto_attack = false
	entities.clear()
	hazards.clear()
	next_id = 1
	message = "Click Broodmother to engage. Preserve eggs for VX."

func engage() -> void:
	if phase.phase == 0 and phase.result.is_empty():
		phase.start()
		message = "Broodmother engaged."

func cancel_attack() -> void:
	auto_attack = false
	attack_windup = 0

func click(point: Vector2) -> void:
	if not phase.result.is_empty():
		return
	var chosen := -1
	# Eggs/adds take precedence where drawn over the much larger boss.
	var nearest := 75.0
	for unit in entities:
		var distance := point.distance_to(unit.position)
		if distance < nearest:
			chosen = unit.id
			nearest = distance
	if chosen < 0 and point.distance_to(boss) <= 165 and phase.phase != 2:
		chosen = 0
	if chosen >= 0:
		target = chosen
		auto_attack = true
		engage()
	else:
		cancel_attack()
		destination = bounded(point)

func target_position() -> Vector2:
	if target == 0:
		return boss
	for unit in entities:
		if unit.id == target:
			return unit.position
	return hero

func target_exists() -> bool:
	if target == 0:
		return boss_health > 0 and phase.phase != 2
	return entities.any(func(unit): return unit.id == target)

func reach() -> float:
	return 265.0 if target == 0 else 145.0 # Target edge + melee reach.

func slam() -> void:
	if not phase.active or not target_exists():
		message = "Select a visible target."
		return
	if hero.distance_to(target_position()) > reach() + 15:
		message = "Move closer for Shield Slam."
		return
	if slam_cooldown > 0 or mana < 10:
		message = "Shield Slam needs mana and a ready cooldown."
		return
	slam_cooldown = 3.5
	mana -= 10
	strike(target, Stats.shield_slam(HERO_AP) * rng.randf_range(.955, 1.045))

func drink_potion() -> void:
	if phase.result != "" or potions == 0 or potion_cooldown > 0:
		return
	if health >= HERO_HP and mana >= HERO_MANA:
		return
	potions -= 1
	potion_cooldown = 20
	health = minf(HERO_HP, health + HERO_HP * .45)
	mana = minf(HERO_MANA, mana + 100)
	message = "Training potion used."

func step(delta: float, movement: Vector2 = Vector2.ZERO) -> void:
	if not phase.result.is_empty() or delta <= 0:
		return
	root_remaining = maxf(0, root_remaining - delta)
	if movement != Vector2.ZERO:
		cancel_attack()
		destination = bounded(hero + movement.normalized() * HERO_SPEED * delta)
	elif auto_attack and target_exists():
		var point := target_position()
		if hero.distance_to(point) > reach() - 10:
			destination = hero.move_toward(point, hero.distance_to(point) - (reach() - 10))
		else:
			destination = hero
	if root_remaining == 0:
		hero = bounded(hero.move_toward(destination, HERO_SPEED * delta))
	if not phase.active:
		return
	for field in ["slam_cooldown", "potion_cooldown", "attack_cooldown", "boss_cooldown"]:
		set(field, maxf(0, get(field) - delta))
	mana = minf(HERO_MANA, mana + 2.0 * delta)
	phase.step(delta)
	for event in phase.events:
		match event.type:
			"phase":
				boss_windup = 0
				attack_windup = 0
				if event.phase == 2:
					message = "Egg phase — Broodmother is invulnerable."
					if target == 0:
						auto_attack = false
					destination = hero
				elif event.phase == 3:
					boss = Phase.RETURN_POINT
					message = "The surviving eggs hatch!"
			"egg":
				_spawn("egg", Phase.EGG_POINTS[event.index], 120, 10)
			"hatch":
				_hatch()
			"adds":
				var slot := rng.randi_range(0, 3)
				_spawn("add", Phase.ADD_POINTS[slot], 165, 13)
				if rng.randf() < .5:
					_spawn("add", Phase.ADD_POINTS[(slot + rng.randi_range(1, 3)) % 4], 165, 13)
			"acid":
				hazards.append({"kind": "acid", "position": hero, "windup": 1.2, "life": 5.0, "tick": 0.0})
			"web", "return_web":
				hazards.append({"kind": "web", "position": hero, "windup": 1.0, "life": 0.0, "tick": 0.0,
					"damage": 3.84 if event.type == "return_web" else 19.2})
	phase.events.clear()
	_step_hazards(delta)
	if health <= 0:
		finish("You were defeated.")
		return
	_step_attacks(delta)
	if health <= 0 and phase.active:
		finish("You were defeated.")

func _spawn(kind: String, point: Vector2, hp: float, armor: float) -> void:
	entities.append({"id": next_id, "kind": kind, "position": point, "hp": hp,
		"max_hp": hp, "armor": armor, "cooldown": 0.0, "windup": 0.0})
	next_id += 1

func _hatch() -> void:
	# Source CYV removes previous-wave hatchlings without ordinary death callbacks.
	entities = entities.filter(func(unit): return unit.kind != "hatchling")
	var eggs := entities.filter(func(unit): return unit.kind == "egg")
	entities = entities.filter(func(unit): return unit.kind != "egg")
	for egg in eggs:
		for i in range(2 if phase.eggs_intact else 3):
			_spawn("hatchling", egg.position + Vector2(i * 35, 0), 139, 11)
	if not target_exists():
		target = -1
		cancel_attack()

func _step_attacks(delta: float) -> void:
	if attack_windup > 0:
		attack_windup = maxf(0, attack_windup - delta)
		if attack_windup == 0 and target_exists() and hero.distance_to(target_position()) <= reach():
			strike(target, rng.randi_range(82, 85))
	elif auto_attack and target_exists() and attack_cooldown == 0 and hero.distance_to(target_position()) <= reach():
		attack_windup = .55
		attack_cooldown = 2.0
	if not phase.active:
		return
	if phase.phase != 2:
		if boss_windup > 0:
			boss_windup = maxf(0, boss_windup - delta)
			if boss_windup == 0 and hero.distance_to(boss) <= 265:
				health -= Stats.physical_damage(rng.randi_range(23, 27) + 5.58875, HERO_ARMOR)
		elif hero.distance_to(boss) > 250:
			boss = boss.move_toward(hero, minf(280 * delta, hero.distance_to(boss) - 250))
		elif boss_cooldown == 0:
			boss_windup = .5
			boss_cooldown = 1.4
	for unit in entities:
		if health <= 0:
			break
		if unit.kind == "egg":
			continue
		unit.cooldown = maxf(0, unit.cooldown - delta)
		if unit.windup > 0:
			unit.windup = maxf(0, unit.windup - delta)
			if unit.windup == 0 and hero.distance_to(unit.position) <= 130:
				health -= Stats.physical_damage(rng.randi_range(13, 15) + 3.856, HERO_ARMOR)
		elif hero.distance_to(unit.position) > 115:
			var speed := 210.0 if unit.kind == "add" else 300.0
			unit.position = unit.position.move_toward(hero, minf(speed * delta, hero.distance_to(unit.position) - 115))
		elif unit.cooldown == 0:
			unit.windup = .5
			unit.cooldown = 1.8 if unit.kind == "add" else 1.7

func _step_hazards(delta: float) -> void:
	for hazard in hazards:
		if hazard.windup > 0:
			hazard.windup = maxf(0, hazard.windup - delta)
			if hazard.windup == 0 and hazard.kind == "web" and hero.distance_to(hazard.position) <= 150:
				root_remaining = 1.0
				health -= hazard.damage
		else:
			hazard.life -= delta
			hazard.tick -= delta
			if hazard.kind == "acid" and hazard.tick <= 0:
				hazard.tick += 1.0
				if hero.distance_to(hazard.position) <= 150:
					health -= 18.4
	hazards = hazards.filter(func(h): return h.windup > 0 or h.life > 0)

func strike(id: int, raw_damage: float) -> void:
	if not phase.active or raw_damage <= 0:
		return
	if id == 0:
		if phase.phase == 2:
			return
		boss_health = maxf(0, boss_health - Stats.physical_damage(raw_damage, 15))
		if boss_health == 0:
			phase.boss_defeated()
			_clear_combat()
			message = phase.objective_text() + " · no campaign loot or progress awarded"
		return
	for unit in entities:
		if unit.id != id:
			continue
		unit.hp = maxf(0, unit.hp - Stats.physical_damage(raw_damage, unit.armor))
		if unit.hp == 0:
			if unit.kind == "egg":
				phase.egg_killed()
				message = "An egg was destroyed. This attempt no longer qualifies for VX."
			elif unit.kind == "hatchling":
				phase.hatchling_killed()
			entities.erase(unit)
			if target == id:
				target = -1
				cancel_attack()
		return

func finish(reason: String) -> void:
	health = maxf(0, health)
	phase.end_attempt(reason)
	_clear_combat()
	message = reason

func _clear_combat() -> void:
	entities.clear()
	hazards.clear()
	root_remaining = 0
	boss_windup = 0
	attack_windup = 0
	auto_attack = false
	target = -1
	destination = hero

func bounded(point: Vector2) -> Vector2:
	return point.clamp(Vector2(50, 50), Phase.ARENA.end - Vector2(50, 50))

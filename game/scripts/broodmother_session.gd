extends RefCounted
## Normal internal encounter. Default training loadout is isolated from earned entry.

const Supplies = preload("res://scripts/supplies.gd")
const Talents = preload("res://scripts/warrior_talents.gd")
const Build = preload("res://scripts/character_build.gd")
const Effects = preload("res://scripts/timed_effects.gd")
const Phase = preload("res://scripts/broodmother_phase.gd")
const Damage = preload("res://scripts/damage_rules.gd")
const Stats = preload("res://scripts/warrior_stats.gd")
const Spells = preload("res://scripts/broodmother_spells.gd")
const HERO_HP := 2600.0
const HERO_MANA := 400.0
const HERO_ARMOR := 35.0
const HERO_AP := 180.0
const BOSS_HP := 4097.0 # int(2650 * 1.3 * 1.175 + 8 * 6.25), Normal solo K8N.
const HERO_SPEED := 300.0

var earned := false
var stats := {"max_health": HERO_HP, "max_mana": HERO_MANA, "armor": HERO_ARMOR,
	"attack_power": HERO_AP, "weapon_damage": 0.0, "strength": 80.0, "mana_regen": 2.0,
	"slam_cost": 10.0, "slam_cooldown": 3.5, "attack_interval": 2.0,
	"attack_windup": .55, "crit_chance": 0.0, "crit_power": 0.0,
	"dodge_chance": 0.0, "block_chance": 0.0, "damage_multiplier": 1.0, "talents": {}, "level": 1}
var entry_resources := {"health": HERO_HP, "mana": HERO_MANA, "slam_remaining": 0.0}
var effects := Effects.new()
var owned_supplies := Supplies.stacks()
var entry_supplies := Supplies.stacks()
var supply_timers := Supplies.timers()
var skill_cooldowns := Talents.cooldowns()
var schedule_rng := RandomNumberGenerator.new()
var windup_target := -1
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
var spells := Spells.new()
var target := -1 # -1 none, 0 boss, positive entity ID.
var auto_attack := false
var entities: Array[Dictionary] = []
var next_id := 1
var message := "Click Broodmother to engage. Preserve eggs for VX."

func _init(seed_value: int = -1, progression: Dictionary = {}, resources: Dictionary = {}) -> void:
	if seed_value < 0:
		rng.randomize()
		schedule_rng.randomize()
	else:
		rng.seed = seed_value
		schedule_rng.seed = seed_value ^ 0xB055

	if not progression.is_empty():
		earned = true
		stats = Build.stats(progression)
		entry_supplies = progression.supplies.duplicate(true)
		entry_resources = resources.duplicate(true)
		reset()

func reset() -> void:
	phase = Phase.new()
	hero = Phase.ENTRY
	destination = hero
	health = entry_resources.health
	mana = entry_resources.mana
	boss = Phase.BOSS_START
	boss_health = BOSS_HP
	boss_windup = 0
	boss_cooldown = 0
	attack_cooldown = 0
	attack_windup = 0
	owned_supplies = entry_supplies.duplicate(true)
	supply_timers = entry_resources.get("supplies", Supplies.timers()).duplicate(true)
	slam_cooldown = entry_resources.slam_remaining
	skill_cooldowns = entry_resources.get("skill_cooldowns", Talents.cooldowns()).duplicate(true)
	potion_cooldown = 0
	potions = 0 if earned else 3
	spells.clear()
	effects.clear()
	windup_target = -1
	target = -1
	auto_attack = false
	entities.clear()
	next_id = 1
	message = "Click Broodmother to engage. Preserve eggs for VX."

func engage() -> void:
	if phase.phase == 0 and phase.result.is_empty():
		phase.start()
		message = "Broodmother engaged."

func cancel_attack() -> void:
	auto_attack = false
	attack_windup = 0
	windup_target = -1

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
		if chosen != target:
			cancel_attack()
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
	if earned and stats.talents.slam == 0:
		message = "Shield Slam is not learned."
		return
	if not phase.active or not target_exists():
		message = "Select a visible target."
		return
	if hero.distance_to(target_position()) > reach() + 15:
		message = "Move closer for Shield Slam."
		return
	if slam_cooldown > 0 or mana < stats.slam_cost:
		message = "Shield Slam needs mana and a ready cooldown."
		return
	slam_cooldown = stats.slam_cooldown
	mana -= stats.slam_cost
	var improved: int = int(stats.talents.get("improved_slam", 0))
	var factor := 1.0 + .16 * improved if target == 0 else 1.0
	strike(target, Stats.shield_slam(stats.attack_power) * factor * rng.randf_range(.955, 1.045))
	if earned and improved > 0 and target > 0 and target_exists():
		effects.apply(str(target), "slam_stun", 1.99 + stats.level * .01 + 2 * stats.talents.aggressive, {"stun": 1})
		for unit in entities:
			if unit.id == target:
				unit.windup = 0
	if improved >= 3 and stats.talents.aggressive > 0:
		effects.apply("hero", "slam_power", 1, {"crit_power_bonus": 100})
	elif improved >= 3 and stats.talents.defensive > 0:
		effects.apply("hero", "slam_reflection", 1.5, {"reflect": 1})

func use_supply(id: String) -> bool:
	if not earned or not phase.result.is_empty():
		return false
	var resources := {"health": health, "mana": mana, "supplies": supply_timers}
	var error := Supplies.use(id, owned_supplies, resources, stats)
	if not error.is_empty():
		message = error
		return false
	health = resources.health
	mana = resources.mana
	message = Supplies.DEFINITIONS[id].name + " used."
	return true

func drink_potion() -> void:
	if earned or phase.result != "" or potions == 0 or potion_cooldown > 0:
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
	mana = Supplies.step(delta, supply_timers, mana, stats.max_mana)
	effects.advance(delta)
	for id in skill_cooldowns:
		skill_cooldowns[id] = maxf(0, skill_cooldowns[id] - delta)
	if movement != Vector2.ZERO:
		cancel_attack()
		destination = bounded(hero + movement.normalized() * HERO_SPEED * delta)
	elif auto_attack and target_exists():
		var point := target_position()
		if hero.distance_to(point) > reach() - 10:
			destination = hero.move_toward(point, hero.distance_to(point) - (reach() - 10))
		else:
			destination = hero
	if not spells.rooted():
		hero = bounded(hero.move_toward(destination, HERO_SPEED * delta))
	if not phase.active:
		return
	for field in ["slam_cooldown", "potion_cooldown", "attack_cooldown", "boss_cooldown"]:
		set(field, maxf(0, get(field) - delta))
	mana = minf(stats.max_mana, mana + stats.mana_regen * delta)
	phase.step(delta)
	for event in phase.events:
		match event.type:
			"phase":
				boss_windup = 0
				attack_windup = 0
				if event.phase == 2:
					spells.web_cast.clear()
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
				var slot := schedule_rng.randi_range(0, 3)
				_spawn("add", Phase.ADD_POINTS[slot], 165, 13)
				if schedule_rng.randf() < .5:
					_spawn("add", Phase.ADD_POINTS[(slot + schedule_rng.randi_range(1, 3)) % 4], 165, 13)
			"acid":
				spells.launch_acid(boss)
			"web", "return_web":
				spells.begin_web(boss, hero, event.type == "return_web")
				boss_windup = 0
	phase.events.clear()
	health -= Damage.spell_damage(spells.step(delta, hero, phase.phase), stats.get("spell_resistance", 0.0)) * stats.damage_multiplier
	if not spells.notice.is_empty():
		message = spells.notice
		spells.notice = ""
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
		if attack_windup == 0 and target == windup_target and target_exists() and hero.distance_to(target_position()) <= reach():
			strike(target, (rng.randi_range(2, 5) + stats.strength + stats.weapon_damage) * effects.factors("hero").attack_multiplier)
	elif auto_attack and target_exists() and attack_cooldown == 0 and hero.distance_to(target_position()) <= reach():
		windup_target = target
		attack_windup = stats.attack_windup
		attack_cooldown = stats.attack_interval
	if not phase.active:
		return
	if phase.phase != 2 and not spells.casting_web():
		if boss_windup > 0:
			boss_windup = maxf(0, boss_windup - delta)
			if boss_windup == 0 and hero.distance_to(boss) <= 265:
				_receive_physical(rng.randi_range(23, 27) + 5.58875, 0)
		elif hero.distance_to(boss) > 250:
			boss = boss.move_toward(hero, minf(280 * delta, hero.distance_to(boss) - 250))
		elif boss_cooldown == 0:
			boss_windup = .5
			boss_cooldown = 1.4
	for unit in entities.duplicate():
		if health <= 0:
			break
		if unit.kind == "egg" or effects.factors(str(unit.id)).stunned:
			continue
		unit.cooldown = maxf(0, unit.cooldown - delta)
		if unit.windup > 0:
			unit.windup = maxf(0, unit.windup - delta)
			if unit.windup == 0 and hero.distance_to(unit.position) <= 130:
				_receive_physical(rng.randi_range(13, 15) + 3.856, unit.id)
		elif hero.distance_to(unit.position) > 115:
			var speed := 210.0 if unit.kind == "add" else 300.0
			unit.position = unit.position.move_toward(hero, minf(speed * delta, hero.distance_to(unit.position) - 115))
		elif unit.cooldown == 0:
			unit.windup = .5
			unit.cooldown = 1.8 if unit.kind == "add" else 1.7

func _receive_physical(raw: float, source_id: int = 0) -> void:
	if earned and rng.randf() * 100 < stats.dodge_chance:
		return
	var blocked: bool = earned and rng.randf() * 100 < stats.block_chance
	var damage := Damage.physical_damage(raw * effects.factors("hero").physical_multiplier * stats.damage_multiplier, stats.armor, blocked)
	health -= damage
	if health > 0 and effects.factors("hero").reflect > 0:
		strike(source_id, damage, false)

func strike(id: int, raw_damage: float, can_crit: bool = true) -> void:
	if not phase.active or raw_damage <= 0:
		return
	var critical: float = stats.crit_power + effects.factors("hero").crit_power_bonus if can_crit and earned and rng.randf() * 100 < stats.crit_chance else 0.0
	if id == 0:
		if phase.phase == 2:
			return
		boss_health = maxf(0, boss_health - Damage.physical_damage(raw_damage, 15, false, critical))
		if boss_health == 0:
			phase.boss_defeated()
			_clear_combat()
			message = phase.objective_text() + " · no campaign loot or progress awarded"
		return
	for unit in entities:
		if unit.id != id:
			continue
		unit.hp = maxf(0, unit.hp - Damage.physical_damage(raw_damage, unit.armor, false, critical))
		if unit.hp == 0:
			if unit.kind == "egg":
				phase.egg_killed()
				message = "An egg was destroyed. This attempt no longer qualifies for VX."
			elif unit.kind == "hatchling":
				phase.hatchling_killed()
			effects.clear_actor(str(unit.id))
			entities.erase(unit)
			if target == id:
				target = -1
				cancel_attack()
		return

func finish(reason: String) -> void:
	if not phase.result.is_empty():
		return
	health = maxf(0, health)
	phase.end_attempt(reason)
	_clear_combat()
	message = reason

func _clear_combat() -> void:
	entities.clear()
	spells.clear()
	effects.clear()
	windup_target = -1
	boss_windup = 0
	attack_windup = 0
	auto_attack = false
	target = -1
	destination = hero

func bounded(point: Vector2) -> Vector2:
	return point.clamp(Vector2(50, 50), Phase.ARENA.end - Vector2(50, 50))

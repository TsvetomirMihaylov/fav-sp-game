extends SceneTree
const Session = preload("res://scripts/combat_session.gd")
const Effects = preload("res://scripts/timed_effects.gd")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	var effects := Effects.new()
	var modifiers := {"attack_reduction": .12}
	check(effects.apply("enemy_1", "bellow_probe", 2, modifiers), "effect applied")
	modifiers.attack_reduction = .9
	check(is_equal_approx(effects.factors("enemy_1").attack_multiplier, .88), "application snapshots modifiers")
	effects.advance(1.5)
	effects.apply("enemy_1", "bellow_probe", 1, {"attack_reduction": .2})
	check(is_equal_approx(effects.factors("enemy_1").attack_multiplier, .8), "refresh replaces magnitude without stacking")
	effects.advance(.5)
	check(not effects.is_empty(), "refresh replaces old expiry")
	effects.advance(.5)
	check(effects.is_empty(), "expires at refreshed boundary")
	check(not effects.apply("hero", "bad", INF, {"crit_power_bonus": 100}), "nonfinite duration rejected")
	check(not effects.apply("hero", "bad", 1, {"attack_reduction": 2}), "invalid modifier rejected")
	var plain := Session.new(17)
	var buffed := Session.new(17)
	plain.stats.crit_chance = 100
	buffed.stats.crit_chance = 100
	var base: Dictionary = buffed.stats.duplicate(true)
	check(buffed.apply_effect("hero", "crit_probe", 1, {"crit_power_bonus": 100}), "hero effect accepted")
	plain._hit_spider(20, "Attack")
	buffed._hit_spider(20, "Attack")
	check(buffed.spider_health < plain.spider_health and buffed.stats == base, "effect changes resolved damage without mutating base stats")
	check(not buffed.can_save() and buffed.snapshot().is_empty(), "active effects cannot be silently discarded by saving")
	buffed.step(1, Vector2(230, 340))
	check(buffed.effects.is_empty() and buffed.stats == base, "expiry leaves no stat residue")
	buffed.reset()
	buffed.apply_effect("enemy_1", "weaken_probe", 4, {"attack_reduction": .5})
	buffed.add_enemy("other", "gnoll", "normal", Vector2(1000, 430))
	buffed.apply_effect("other", "independent", 4, {"physical_reduction": .2})
	buffed._hit_spider(10000, "test")
	check(buffed.effects.factors("enemy_1").attack_multiplier == 1 and not buffed.effects.is_empty(), "actor death clears only its own effects")
	buffed.reset()
	check(buffed.effects.is_empty(), "reset clears every effect")
	buffed.apply_effect("enemy_1", "weaken_probe", 4, {"attack_reduction": .5})
	buffed.spider_position = Vector2(850, 330)
	buffed.spider_phase = "chasing"
	buffed.step(.01, Vector2(230, 340))
	check(buffed.effects.is_empty(), "leash clears enemy effects")
	check(not buffed.apply_effect("enemy_1", "new", 1, {"attack_reduction": .5}), "retreating target rejects new effects")
	buffed.reset()
	buffed.apply_effect("hero", "crit_probe", 1, {"crit_power_bonus": 100})
	buffed.health = 1
	buffed.stats.dodge_chance = 0
	buffed._hit_hero()
	check(buffed.effects.is_empty(), "hero death clears encounter effects")
	print("PASS: effect snapshots, replacement, expiry, damage integration and lifecycle cleanup" if failures == 0 else "FAIL: effects")
	quit(failures)

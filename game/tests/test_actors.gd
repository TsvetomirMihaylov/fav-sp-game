extends SceneTree
const Session = preload("res://scripts/combat_session.gd")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	var fight := Session.new(17, "normal", "gnoll")
	check(fight.add_enemy("guard_2", "gnoll", "normal", Vector2(890, 430)), "second actor accepted")
	check(not fight.add_enemy("guard_2", "spider", "normal", Vector2.ZERO), "duplicate ID rejected")
	check(not fight.add_enemy("hero", "gnoll", "normal", Vector2.ZERO), "hero ID reserved")
	check(fight.can_save(), "idle groups may save resources alongside campaign actor ledger")
	check(not fight.snapshot().spider_defeated, "resource snapshot reports aggregate clear state")
	var combat_rng_before: int = fight.rng.state
	fight.reward_rng.randf_range(.8, 1.2)
	check(fight.rng.state == combat_rng_before, "reward rolls do not advance combat randomness")
	var same_seed := Session.new(17)
	var same_seed_again := Session.new(17)
	check(same_seed.reward_rng.randf() == same_seed_again.reward_rng.randf(), "reward stream is independently reproducible")
	var second = fight.actors.guard_2
	fight.stats.crit_chance = 0
	check(fight.select_target("enemy_1"), "first target selected")
	fight.step(.01, Vector2(810, 380))
	check(fight.windup_target_id == "enemy_1", "windup captures actor ID")
	check(fight.select_target("guard_2") and fight.hero_windup == 0, "switch cancels pending hit")
	var first_hp: float = fight.primary.health
	var second_hp: float = second.health
	check(fight.cast_slam(Vector2(810, 380)).is_empty(), "slam on second actor succeeds")
	check(fight.primary.health == first_hp and second.health < second_hp, "only chosen actor receives slam")
	check(fight.events.any(func(e): return e.get("target_id") == "guard_2"), "damage event identifies actor")
	check(not fight.select_target("unknown") and fight.target_id == "guard_2", "invalid selection preserves target")
	fight.reset()
	fight.stats.dodge_chance = 0
	fight.stats.block_chance = 0
	for i in range(50):
		fight.step(.01, Vector2(810, 380))
	check(fight.events.any(func(e): return e.get("source_id") == "enemy_1") and fight.events.any(func(e): return e.get("source_id") == "guard_2"), "both actors attack independently")
	fight._hit_enemy(second, 100000, "test")
	fight._hit_enemy(second, 100000, "test")
	check(fight.events.filter(func(e): return e.get("kind") == "enemy_killed" and e.get("actor_id") == "guard_2").size() == 1, "death event emitted once per actor")
	check(fight.primary.health > 0 and not fight.select_target("guard_2"), "other actor survives; corpse cannot be selected")
	fight.reset()
	check(second.health == second.max_health and fight.target_id.is_empty() and fight.events.is_empty(), "reset clears targets, timers and events")
	var stopped := fight.constrain_move(Vector2(700, 330), Vector2(1000, 330))
	check(stopped.x < 850 and stopped.x > 849, "long movement cannot tunnel through live actor")
	fight.primary.health = 0
	check(fight.constrain_move(Vector2(700, 330), Vector2(1000, 330)) == Vector2(1000, 330), "corpse does not block movement")
	fight.reset()
	second.position = fight.primary.position + Vector2(40, 0)
	var blocked := fight.constrain_move(second.position, second.position + Vector2(-20, 0), second.id)
	check(blocked == second.position, "enemies cannot move through one another")
	check(fight.constrain_move(second.position, second.position + Vector2(20, 0), second.id).x > second.position.x, "touching actors can separate")
	fight.health = 1
	fight.stats.dodge_chance = 0
	fight._hit_hero(fight.primary)
	check(fight.health == 0 and fight.actors.values().all(func(e): return e.windup == 0), "hero death cancels every enemy windup")
	print("PASS: actor identity, targeting, independent attacks, death, reset and swept collision" if failures == 0 else "FAIL: actor tests")
	quit(failures)

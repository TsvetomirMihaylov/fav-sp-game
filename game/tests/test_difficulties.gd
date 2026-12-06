extends SceneTree

const Rules = preload("res://scripts/difficulty_rules.gd")
const Session = preload("res://scripts/combat_session.gd")
var failures := 0

func _initialize() -> void:
	# Independent source-calculated fixtures: two health truncations, K8N bonus,
	# then explicit standalone A00L multiplier, hero armor and final truncation.
	var cases := [
		["normal", 127.0, 3.456, 1.0, 10, 12],
		["legendary", 195.0, 8.848, 1.09, 17, 19],
		["heartcore", 310.0, 12.968, 1.15, 22, 24],
		["nightmare", 493.0, 17.304, 1.23, 29, 31],
	]
	for entry in cases:
		var game := Session.new(123, entry[0])
		check(game.spider_health == entry[1], "%s health" % entry[0])
		check(is_equal_approx(game.spider_damage_bonus, entry[2]), "%s damage bonus" % entry[0])
		check(is_equal_approx(game.spider_enrage, entry[3]), "%s enrage once" % entry[0])
		game.stats.dodge_chance = 0
		game.stats.block_chance = 0
		for i in range(50):
			game.health = 238
			game._hit_hero()
			var lost: float = 238 - game.health
			check(lost >= entry[4] and lost <= entry[5], "%s actual hit bounds" % entry[0])
		game.spider_health = 1
		game.reset()
		check(game.spider_health == entry[1], "rest retains scaled health")
		game.spider_phase = "returning"
		game.spider_health = 1
		game.step(.1, Vector2(270, 380))
		check(game.spider_health == entry[1], "leash reset retains scaled health")
		check(game.stats.max_health == 238, "difficulty does not inflate hero stats")
	for bad in ["champion", "empowered_heartcore", "uvx", "VX", "", null, 2, {}]:
		check(not Rules.valid(bad), "unfinished modes cannot silently become Normal")
	if failures == 0:
		print("PASS: four difficulties, source fixtures, actual damage, camp/leash resets")
	quit(0 if failures == 0 else 1)

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error(description)

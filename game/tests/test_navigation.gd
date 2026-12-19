extends SceneTree
const Session = preload("res://scripts/combat_session.gd")
const Navigation = preload("res://scripts/local_navigation.gd")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	var fight := Session.new(17, "normal", "gnoll")
	var start := Vector2(700, 330)
	var goal := Vector2(1040, 330)
	var point := start
	for i in range(150):
		var next := fight.navigate(point, goal, 5)
		check(Navigation.visible(point, next, [fight.primary.position]), "each routed segment clears blocker")
		check(next.distance_to(point) <= 5.001, "routing obeys movement budget")
		point = next
	check(point.distance_to(goal) < 1, "ground approach routes around live actor")
	check(fight.navigate(start, fight.primary.position, 1000) == start, "occupied destination is unreachable")
	fight.add_enemy("rear", "gnoll", "normal", Vector2(1020, 330))
	point = start
	for i in range(150):
		point = fight.navigate(point, fight.actors.rear.position, 5, "hero", 117)
	check(point.distance_to(fight.actors.rear.position) <= 117.1, "auto attack reaches rear target around front actor")
	fight.primary.position = Vector2(700, 330)
	fight.primary.phase = "returning"
	fight.actors.rear.position = Vector2(800, 330)
	fight.actors.rear.spawn = Vector2(800, 330)
	fight.actors.rear.phase = "idle"
	for i in range(180):
		fight.step(.016, Vector2(200, 200))
		check(fight.primary.position.distance_to(fight.actors.rear.position) >= 39.99, "return never crosses another actor")
	check(fight.primary.phase == "idle" and fight.primary.position.distance_to(fight.primary.spawn) < 1, "leashed actor navigates home and resets")
	var blockers: Array[Vector2] = [Vector2(890, 175)]
	var path := Navigation.route(Vector2(750, 175), Vector2(1000, 175), blockers)
	check(not path.is_empty() and path.all(func(p): return Navigation.inside(p)), "boundary route stays inside walkable area")
	check(Navigation.route(Vector2(0, 0), goal, blockers).is_empty(), "outside start rejected")
	check(Navigation.route(start, Vector2(1200, 330), blockers).is_empty(), "outside destination rejected")
	fight.primary.health = 0
	fight.actors.rear.health = 0
	check(fight.navigate(start, goal, 1000) == goal, "dead blockers disappear from navigation")
	print("PASS: bounded navigation, rear target reach, retreat, collision and movement budget" if failures == 0 else "FAIL: navigation")
	quit(failures)

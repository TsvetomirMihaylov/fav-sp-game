extends SceneTree

const Phase = preload("res://scripts/broodmother_phase.gd")
const Session = preload("res://scripts/broodmother_session.gd")
const MainScene = preload("res://main.tscn")
const SaveStore = preload("res://scripts/save_store.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error(description)

func advance(session: RefCounted, seconds: float) -> void:
	for i in range(roundi(seconds * 60)):
		session.step(1.0 / 60.0)

func _run() -> void:
	var phase := Phase.new()
	phase.start()
	phase.events.clear()
	phase.step(35)
	check(phase.phase == 2 and phase.egg_phases == 1, "35 seconds enters egg phase")
	var acids: Array = phase.events.filter(func(e): return e.type == "acid")
	var webs: Array = phase.events.filter(func(e): return e.type == "web")
	check(acids.map(func(e): return e.time) == [10.0, 20.0, 30.0], "initial acid schedule")
	check(webs.map(func(e): return e.time) == [15.0, 26.0], "initial web delayed to15 seconds")
	phase.events.clear()
	phase.step(35)
	var eggs: Array = phase.events.filter(func(e): return e.type == "egg")
	check(eggs.size() == 8 and eggs[0].time == 35.75 and eggs[7].time == 41.0, "eight sequential egg spawns")
	check(phase.events.filter(func(e): return e.type == "adds").size() == 5, "five add waves during egg phase")
	check(phase.phase == 3 and phase.events.filter(func(e): return e.type == "hatch").size() == 1, "70 seconds hatches once")
	phase.step(5)
	check(phase.phase == 1 and phase.web_deadline == 86, "75-second cycle; subsequent web interval11")
	var whole := Phase.new()
	whole.start()
	whole.step(150)
	var sliced := Phase.new()
	sliced.start()
	for i in range(600):
		sliced.step(.25)
	check(whole.events == sliced.events, "event chronology independent of step partition")
	phase.start()
	phase.egg_killed()
	check(phase.boss_defeated() == "normal", "egg death removes Normal VX eligibility")
	phase.start()
	check(phase.boss_defeated() == "vx", "fast kill without egg deaths qualifies for VX")
	phase.egg_killed()
	check(phase.result == "vx" and phase.eggs_intact, "result freezes after victory")
	var nightmare := Phase.new(true)
	nightmare.start()
	check(nightmare.boss_defeated() == "failed", "Nightmare premature kill cannot qualify")
	nightmare.start()
	nightmare.step(145)
	check(nightmare.boss_defeated() == "uvx", "two egg phases and intact eggs qualify in objective layer")
	nightmare.start()
	nightmare.step(145)
	nightmare.hatchling_left_arena()
	check(nightmare.phase_score == -1 and nightmare.boss_defeated() == "failed", "late arena exit invalidates score")
	nightmare.start()
	nightmare.hatchling_killed()
	check(not nightmare.active and nightmare.result == "failed", "Nightmare hatchling kill ends attempt")
	var battle := Session.new(123)
	battle.engage()
	battle.health = 100000 # Test phase handling independently of survival/balance.
	advance(battle, 42)
	check(battle.phase.phase == 2 and battle.entities.filter(func(e): return e.kind == "egg").size() == 8, "playable session lays all eight eggs")
	var hp: float = battle.boss_health
	battle.strike(0, 100000)
	check(battle.boss_health == hp, "hidden boss cannot take damage")
	var first_egg: Dictionary = battle.entities.filter(func(e): return e.kind == "egg")[0]
	battle.strike(first_egg.id, 1000)
	check(not battle.phase.eggs_intact, "actual target damage invalidates VX")
	advance(battle, 29)
	check(battle.entities.filter(func(e): return e.kind == "egg").is_empty(), "hatching consumes surviving eggs")
	check(battle.entities.filter(func(e): return e.kind == "hatchling").size() == 21, "seven surviving eggs produce three adds each after VX failure")
	battle.finish("Abandoned")
	check(battle.entities.is_empty() and battle.hazards.is_empty() and not battle.phase.active, "abandon clears all encounter actors and hazards")
	battle.reset()
	check(battle.phase.phase == 0 and battle.phase.eggs_intact and battle.potions == 3 and battle.health == 2600, "retry is a fresh attempt")
	# A runnable scripted strategy: focus boss, use Slam/potions, reselect on return.
	for i in range(18000):
		if battle.phase.result != "":
			break
		if battle.phase.phase != 2:
			battle.click(battle.boss)
			if battle.slam_cooldown <= 0:
				battle.slam()
		if battle.health < 1500:
			battle.drink_potion()
		battle.step(1.0 / 60.0)
	check(battle.phase.result == "vx" and battle.health > 0, "Normal training loadout can complete a VX attempt")
	check(battle.entities.is_empty() and battle.hazards.is_empty(), "victory clears remaining actors and hazards")
	var defenses := Session.new(7)
	defenses.engage()
	defenses.boss = Vector2(1800, 1800)
	defenses.hazards.append({"kind": "web", "position": defenses.hero, "windup": .5, "life": 0.0, "tick": 0.0, "damage": 19.2})
	for i in range(40):
		defenses.step(1.0 / 60.0, Vector2.RIGHT)
	check(defenses.health == 2600 and defenses.root_remaining == 0, "leaving a web telegraph avoids damage and root")
	defenses.destination = defenses.hero
	defenses.hazards.append({"kind": "web", "position": defenses.hero, "windup": .1, "life": 0.0, "tick": 0.0, "damage": 19.2})
	advance(defenses, .2)
	var rooted_at: Vector2 = defenses.hero
	check(defenses.health < 2600 and defenses.root_remaining > 0, "standing in web applies damage and root")
	defenses.step(.1, Vector2.RIGHT)
	check(defenses.hero == rooted_at, "root stops movement")
	defenses.health = 1000
	defenses.drink_potion()
	check(defenses.potions == 2 and defenses.health == 2170, "training potion spends a charge and heals")
	defenses.drink_potion()
	check(defenses.potions == 2 and defenses.health == 2170, "potion cooldown cannot be bypassed")
	defenses.finish("Abandoned")
	defenses.step(1)
	check(defenses.phase.result == "failed" and defenses.hazards.is_empty(), "abandon cannot turn into victory or leave hazards")
	await scene_checks()
	if failures == 0:
		print("PASS: Broodmother phases, objectives, eggs, combat, victory, retry, pause and save isolation")
	quit(0 if failures == 0 else 1)

func scene_checks() -> void:
	var folder := OS.get_cache_dir().path_join("tkok-broodmother-tests-%s" % Time.get_ticks_usec())
	var game := MainScene.instantiate()
	game.store = SaveStore.new(folder)
	check(game.store.save_game(SaveStore.new_character("Untouched journey", "heartcore")).ok, "save isolation fixture")
	var original := FileAccess.get_file_as_bytes(folder.path_join("journey.json"))
	root.add_child(game)
	await process_frame
	game._open_broodmother()
	await process_frame
	var practice = game.get_child(game.get_child_count() - 1)
	practice.set_process(false)
	practice.session.rng.seed = 123
	practice.session.engage()
	advance(practice.session, 42)
	practice._update_ui()
	practice.queue_redraw()
	practice._toggle_pause()
	var elapsed: float = practice.session.phase.elapsed
	practice._process(.25)
	check(practice.session.phase.elapsed == elapsed, "practice pause freezes timeline and combat")
	practice._toggle_pause()
	await capture(practice, "eggs")
	advance(practice.session, 29)
	practice._update_ui()
	practice.queue_redraw()
	await capture(practice, "hatch")
	practice._retry()
	check(practice.session.phase.phase == 0 and practice.session.entities.is_empty(), "retry button clears attempt")
	practice._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(practice.paused, "focus loss pauses rehearsal")
	practice._leave()
	await process_frame
	check(game.ui.visible and game.menu.visible and not game.playing, "return restores title")
	check(FileAccess.get_file_as_bytes(folder.path_join("journey.json")) == original, "rehearsal leaves saved journey byte-identical")
	check(not FileAccess.file_exists(folder.path_join("journey.backup.json")), "rehearsal does not rotate backup")
	game.queue_free()
	await process_frame
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)

func capture(practice: Node, name: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var path := OS.get_cache_dir().path_join("tkok-broodmother-%s.png" % name)
		check(root.get_texture().get_image().save_png(path) == OK, "rehearsal screenshot")
		print("Preview: ", path)

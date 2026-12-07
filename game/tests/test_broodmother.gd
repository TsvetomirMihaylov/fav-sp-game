extends SceneTree

const Phase = preload("res://scripts/broodmother_phase.gd")
const Session = preload("res://scripts/broodmother_session.gd")
const Spells = preload("res://scripts/broodmother_spells.gd")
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
	spell_checks()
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
	check(battle.entities.is_empty() and battle.spells.missiles.is_empty() and battle.spells.debuffs.is_empty() and not battle.spells.casting_web() and not battle.phase.active, "abandon clears all encounter actors and hazards")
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
	check(battle.entities.is_empty() and battle.spells.missiles.is_empty() and battle.spells.debuffs.is_empty() and not battle.spells.casting_web(), "victory clears remaining actors and hazards")
	var defenses := Session.new(7)
	defenses.engage()
	defenses.boss = Vector2(1800, 1800)
	defenses.spells.begin_web(defenses.hero - Vector2(250, 0), defenses.hero)
	for i in range(70):
		defenses.step(1.0 / 60.0, Vector2.UP)
	check(defenses.health == 2600 and not defenses.spells.rooted(), "moving sideways during web windup avoids selection")
	defenses.destination = defenses.hero
	defenses.spells.missiles.append({"kind": "web", "position": defenses.hero})
	advance(defenses, .2)
	var rooted_at: Vector2 = defenses.hero
	check(defenses.health < 2600 and defenses.spells.rooted(), "web missile applies impact damage and root")
	defenses.step(.1, Vector2.RIGHT)
	check(defenses.hero == rooted_at, "root stops movement")
	defenses.boss = defenses.hero + Vector2(250, 0)
	defenses.click(defenses.boss)
	defenses.slam()
	check(defenses.boss_health < Session.BOSS_HP and defenses.spells.rooted(), "root permits Shield Slam")
	defenses.health = 1000
	defenses.drink_potion()
	check(defenses.potions == 2 and defenses.health == 2170, "training potion spends a charge and heals")
	defenses.drink_potion()
	check(defenses.potions == 2 and defenses.health == 2170, "potion cooldown cannot be bypassed")
	check(defenses.spells.rooted(), "training potion heals without cleansing the source root")
	defenses.finish("Abandoned")
	defenses.step(1)
	check(defenses.phase.result == "failed" and defenses.spells.missiles.is_empty() and defenses.spells.debuffs.is_empty(), "abandon cannot turn into victory or leave hazards")
	defenses.reset()
	defenses.engage()
	defenses.spells.launch_acid(defenses.hero)
	defenses.step(1.0 / 60.0)
	defenses.health = 1
	advance(defenses, 1)
	check(defenses.phase.result == "failed" and defenses.health == 0 and defenses.spells.debuffs.is_empty(), "lethal periodic damage ends attempt and removes pending effects")
	await scene_checks()
	if failures == 0:
		print("PASS: Broodmother phases, objectives, eggs, combat, victory, retry, pause and save isolation")
	quit(0 if failures == 0 else 1)

func spell_checks() -> void:
	var origin := Vector2.ZERO
	check(Spells.in_web_cone(origin, Vector2.RIGHT, Vector2(1200, 0)), "cone includes 1200 range boundary")
	check(not Spells.in_web_cone(origin, Vector2.RIGHT, Vector2(1201, 0)), "cone excludes out-of-range target")
	for sign_value in [-1, 1]:
		check(Spells.in_web_cone(origin, Vector2.RIGHT, Vector2.from_angle(deg_to_rad(27.5 * sign_value)) * 300), "55-degree full cone includes both edges")
		check(not Spells.in_web_cone(origin, Vector2.RIGHT, Vector2.from_angle(deg_to_rad(28 * sign_value)) * 300), "cone excludes either side beyond half angle")
	check(not Spells.in_web_cone(origin, Vector2.RIGHT, Vector2(-100, 0)), "web does not select behind boss")
	var spells := Spells.new()
	spells.launch_acid(origin)
	spells.step(.1, Vector2(600, 0), 1)
	check(spells.missiles[0].position == Vector2(120, 0), "acid projectile travels at source speed1200")
	spells.step(.1, Vector2(120, 600), 1)
	check(spells.missiles[0].position == Vector2(120, 120), "acid changes direction to follow moving hero")
	spells.clear()
	spells.launch_acid(origin)
	check(is_zero_approx(spells.step(.01, origin, 1)), "solo acid impact has no immediate splash hit")
	check(is_equal_approx(spells.remaining("acid"), 7), "acid lasts seven seconds from impact")
	check(is_zero_approx(spells.step(.99, origin, 1)), "acid does not tick on application")
	check(is_equal_approx(spells.step(.01, origin, 1), 18.4), "acid first tick after one second")
	check(is_equal_approx(spells.step(6, origin, 1), 110.4) and spells.debuffs.is_empty(), "acid delivers seven total ticks including expiry")
	spells.missiles.append({"kind": "web", "position": origin})
	check(is_equal_approx(spells.step(.01, origin, 1), 32), "web has BMN40 impact")
	check(spells.rooted(), "web roots immediately on impact")
	check(is_equal_approx(spells.step(4.999, origin, 1), 76.8) and spells.rooted(), "web has four ticks before expiry and stays rooted")
	check(is_equal_approx(spells.step(.001, origin, 1), 19.2) and not spells.rooted(), "fifth web tick happens before root removal")
	spells.begin_web(origin, Vector2(0, 1000), true)
	check(is_equal_approx(spells.step(.01, origin, 3), 6.4), "return web hits outside facing cone with reduced impact")
	check(is_equal_approx(spells.step(5, origin, 1), 19.2), "return web snapshots reduced ticks even after phase changes")
	spells.launch_acid(origin)
	spells.step(.01, origin, 1)
	spells.step(1, origin, 1)
	spells.launch_acid(origin)
	spells.step(.5, origin, 1)
	check(is_zero_approx(spells.step(.99, origin, 1)), "acid refresh restarts periodic clock")
	check(is_equal_approx(spells.step(.01, origin, 1), 18.4) and spells.debuffs.size() == 1, "acid refresh replaces, never stacks")
	spells.begin_web(origin, Vector2(500, 0))
	spells.step(1, Vector2(-500, 0), 1)
	check(spells.missiles.is_empty() and not spells.rooted(), "windup locks facing and allows escape behind boss")
	spells.clear()
	spells.missiles.append({"kind": "web", "position": origin})
	spells.step(.1, Vector2(500, 0), 3)
	check(is_equal_approx(spells.step(.1, Vector2(120, 0), 1), 32), "web damage samples phase at impact, not launch")
	spells.clear()
	check(is_zero_approx(spells.step(20, origin, 1)) and spells.debuffs.is_empty() and spells.missiles.is_empty() and not spells.casting_web(), "cleanup cancels all future spell damage")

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
	practice.paused = false # Rendered tests may start unfocused; test the toggle from a known state.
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
	practice.session.engage()
	practice.session.hero = Vector2(600, 1000)
	practice.session.destination = practice.session.hero
	practice.session.boss = Vector2(1000, 1000)
	practice.session.spells.begin_web(practice.session.boss, practice.session.hero)
	practice.session.spells.launch_acid(practice.session.boss)
	advance(practice.session, .2)
	practice._update_ui()
	practice.queue_redraw()
	await capture(practice, "web")
	practice.paused = false
	practice._toggle_pause()
	var spell_time: float = practice.session.spells.elapsed
	var missile_position: Vector2 = practice.session.spells.missiles[0].position
	practice._process(.25)
	check(practice.session.spells.elapsed == spell_time and practice.session.spells.missiles[0].position == missile_position, "pause freezes web windup and missile flight")
	practice._toggle_pause()
	advance(practice.session, 1.3)
	practice._update_ui()
	practice.queue_redraw()
	check(practice.status_label.text.contains("Acid poison") and practice.status_label.text.contains("Web / rooted"), "HUD displays both active effect timers")
	await capture(practice, "status")
	practice.paused = false
	practice._toggle_pause()
	var root_time: float = practice.session.spells.remaining("web")
	practice._process(.25)
	check(practice.session.spells.remaining("web") == root_time, "pause freezes status expiry and periodic damage")
	practice._retry()
	check(practice.session.spells.debuffs.is_empty() and practice.session.spells.missiles.is_empty() and not practice.session.spells.casting_web(), "retry removes all spell and status state")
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

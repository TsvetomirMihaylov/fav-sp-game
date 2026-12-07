extends Node2D
## Standalone rehearsal screen. Never reads or writes campaign saves.

signal finished
const Session = preload("res://scripts/broodmother_session.gd")
const Phase = preload("res://scripts/broodmother_phase.gd")
const VIEW_ORIGIN := Vector2(365, 118)
const VIEW_SCALE := .245
var session := Session.new()
var paused := false
var accumulator := 0.0
var phase_label: Label
var hero_label: Label
var objective_label: Label
var message_label: Label
var status_label: Label
var pause_button: Button
var slam_button: Button
var potion_button: Button

func _ready() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 2
	add_child(canvas)
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui)
	_label(ui, "BROODMOTHER · NORMAL PRACTICE", Vector2(36, 22), Vector2(850, 35), 26)
	_label(ui, "Temporary training Warrior · no campaign loot, progress or save changes", Vector2(36, 60), Vector2(1100, 30), 17)
	phase_label = _label(ui, "", Vector2(365, 94), Vector2(550, 28), 16)
	hero_label = _label(ui, "", Vector2(36, 132), Vector2(300, 115), 20)
	objective_label = _label(ui, "", Vector2(36, 268), Vector2(290, 85), 18)
	status_label = _label(ui, "", Vector2(36, 355), Vector2(290, 50), 17)
	_label(ui, "WASD / arrows: move\nClick a target: approach & attack\nGround click: move / stop attack\nQ: Shield Slam\nR: training potion (3 per attempt)\nEsc: pause\n\nGold circles: eggs\nRed / purple spiders: adds\nOrange cone: dodge sideways\nWhite missile: web / root\nGreen missile: following acid", Vector2(873, 128), Vector2(292, 320), 17)
	_label(ui, "35s combat / 35s eggs / 5s return\n\nPreserving eggs keeps VX eligible.\nKilling hatchlings is allowed on Normal.\nNightmare / UVX combat comes later.", Vector2(36, 411), Vector2(295, 170), 16)
	slam_button = _button(ui, "Q · Shield Slam", Vector2(870, 470), _slam)
	potion_button = _button(ui, "R · Potion", Vector2(870, 517), _potion)
	pause_button = _button(ui, "Pause", Vector2(36, 600), _toggle_pause)
	_button(ui, "Retry from entrance", Vector2(336, 600), _retry)
	_button(ui, "Return to title", Vector2(870, 600), _leave)
	message_label = _label(ui, "", Vector2(36, 660), Vector2(1130, 50), 17)
	_update_ui()

func _label(parent: Control, text: String, point: Vector2, dimensions: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.position = point
	label.size = dimensions
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("e4dfcd"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, point: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.position = point
	button.size = Vector2(278, 38)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _process(delta: float) -> void:
	if paused:
		return
	accumulator += minf(delta, .25)
	while accumulator >= 1.0 / 60.0:
		var movement := Vector2(
			float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
			float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)))
		session.step(1.0 / 60.0, movement)
		accumulator -= 1.0 / 60.0
	_update_ui()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_toggle_pause()
		elif not paused and event.keycode == KEY_Q:
			_slam()
		elif not paused and event.keycode == KEY_R:
			_potion()
	if not paused and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point := get_global_mouse_position()
		if Rect2(VIEW_ORIGIN, Phase.ARENA.size * VIEW_SCALE).has_point(point):
			session.click(from_screen(point))
			_update_ui()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		paused = true
		_update_ui()

func _toggle_pause() -> void:
	paused = not paused
	accumulator = 0
	_update_ui()

func _slam() -> void:
	if not paused:
		session.slam()
		_update_ui()
		queue_redraw()

func _potion() -> void:
	if not paused:
		session.drink_potion()
		_update_ui()

func _retry() -> void:
	session.reset()
	paused = false
	accumulator = 0
	_update_ui()
	queue_redraw()

func _leave() -> void:
	if session.phase.active:
		session.finish("Attempt abandoned.")
	finished.emit()
	queue_free()

func _update_ui() -> void:
	var phase_names := ["Ready at entrance", "Combat", "Eggs · invulnerable", "Return / hatch"]
	phase_label.text = "%s · %.1fs" % [phase_names[session.phase.phase], maxf(0, session.phase.phase_deadline - session.phase.elapsed)] if session.phase.active else phase_names[0]
	if not session.phase.result.is_empty():
		phase_label.text = "Attempt complete" if session.phase.result != "failed" else "Attempt failed"
	hero_label.text = "HP %d / %d\nMana %d / %d\nBroodmother %d / %d" % [session.health, Session.HERO_HP, session.mana, Session.HERO_MANA, session.boss_health, Session.BOSS_HP]
	objective_label.text = session.phase.objective_text() + "\nEgg waves: %d\nEnemies: %d" % [session.phase.egg_phases, session.entities.size()]
	var effects: PackedStringArray = []
	if session.spells.remaining("acid") > 0:
		effects.append("Acid poison: %.1fs" % session.spells.remaining("acid"))
	if session.spells.rooted():
		effects.append("Web / rooted: %.1fs" % session.spells.remaining("web"))
	status_label.text = "\n".join(effects) if not effects.is_empty() else "No harmful effects"
	message_label.text = "Paused — Resume or Esc to continue." if paused else session.message
	pause_button.text = "Resume" if paused else "Pause"
	slam_button.text = "Q · Slam · %.1fs" % session.slam_cooldown if session.slam_cooldown > 0 else "Q · Shield Slam · 10 mana"
	potion_button.text = "R · Potion · %d left · %.0fs" % [session.potions, session.potion_cooldown]
	slam_button.disabled = paused or not session.phase.active
	potion_button.disabled = paused or session.potions == 0 or session.potion_cooldown > 0 or session.phase.result != ""

func to_screen(point: Vector2) -> Vector2:
	return VIEW_ORIGIN + Vector2(point.x, Phase.ARENA.size.y - point.y) * VIEW_SCALE

func from_screen(point: Vector2) -> Vector2:
	var local := (point - VIEW_ORIGIN) / VIEW_SCALE
	return Vector2(local.x, Phase.ARENA.size.y - local.y)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1200, 720), Color("0e171c"))
	var arena := Rect2(VIEW_ORIGIN, Phase.ARENA.size * VIEW_SCALE)
	draw_rect(arena, Color("252c29"))
	draw_rect(arena, Color("897451"), false, 3)
	for point in Phase.EGG_POINTS:
		draw_circle(to_screen(point), 13, Color("363c33"))
	_draw_web_warning(arena)
	for missile in session.spells.missiles:
		var p := to_screen(missile.position)
		var color := Color("a8df52") if missile.kind == "acid" else Color("f3eee1")
		draw_circle(p, 6, color)
		var trail := (p - to_screen(session.hero)).normalized() * 18
		draw_line(p, p + trail, Color(color, .6), 3)
	if session.phase.phase != 2 and session.boss_health > 0:
		_spider(session.boss, 35, Color("a1845d"), session.target == 0)
		if session.boss_windup > 0:
			draw_arc(to_screen(session.boss), 265 * VIEW_SCALE, 0, TAU, 40, Color("edb369"), 2)
		_bar(session.boss, session.boss_health / Session.BOSS_HP, 80, 52)
	for unit in session.entities:
		var p := to_screen(unit.position)
		if unit.kind == "egg":
			draw_circle(p, 11, Color("d0ba75"))
			draw_arc(p, 14, 0, TAU, 20, Color.WHITE if session.target == unit.id else Color("6f704f"), 2)
		else:
			_spider(unit.position, 8, Color("b98cce") if unit.kind == "hatchling" else Color("ba7665"), session.target == unit.id)
			if unit.windup > 0:
				draw_arc(p, 130 * VIEW_SCALE, 0, TAU, 20, Color("d89656"), 1)
		_bar(unit.position, unit.hp / unit.max_hp, 25, 18)
	var hero_point := to_screen(session.hero)
	draw_circle(hero_point, 10, Color("81b3c2"))
	draw_arc(hero_point, 13, 0, TAU, 25, Color("f4ede0"), 2)
	if session.spells.remaining("acid") > 0:
		draw_arc(hero_point, 16, 0, TAU, 25, Color("a8df52"), 2)
	if session.spells.rooted():
		draw_line(hero_point - Vector2(12, 12), hero_point + Vector2(12, 12), Color.WHITE, 2)
		draw_line(hero_point - Vector2(12, -12), hero_point + Vector2(12, -12), Color.WHITE, 2)
	_bar(session.hero, session.health / Session.HERO_HP, 40, 22)

func _draw_web_warning(arena: Rect2) -> void:
	var cast: Dictionary = session.spells.web_cast
	if cast.is_empty() or cast.radial:
		return
	var origin: Vector2 = cast.origin
	var angle: float = cast.direction.angle()
	var polygon := PackedVector2Array([to_screen(origin)])
	for i in range(25):
		var a := angle - Session.Spells.WEB_HALF_ANGLE + i / 24.0 * Session.Spells.WEB_HALF_ANGLE * 2
		polygon.append(to_screen(origin + Vector2.from_angle(a) * Session.Spells.WEB_RANGE))
	# Clip the range wedge to the arena so it never covers the controls/HUD.
	var boundary := PackedVector2Array([arena.position, Vector2(arena.end.x, arena.position.y), arena.end, Vector2(arena.position.x, arena.end.y)])
	for piece in Geometry2D.intersect_polygons(polygon, boundary):
		draw_colored_polygon(piece, Color(1, .6, .2, .22))
		var outline := piece.duplicate()
		outline.append(piece[0])
		draw_polyline(outline, Color("edb369"), 2)

func _spider(position_in_world: Vector2, radius: float, color: Color, selected: bool) -> void:
	var p := to_screen(position_in_world)
	for i in range(4):
		var offset := Vector2(radius * .7, (i - 1.5) * radius * .4)
		for side in [-1, 1]:
			draw_line(p + Vector2(side * offset.x, offset.y), p + Vector2(side * radius * 1.4, offset.y * 1.8), color, 2)
	draw_circle(p, radius, color)
	draw_circle(p + Vector2(-radius * .3, -radius * .3), maxf(2, radius * .1), Color("f0c45b"))
	draw_circle(p + Vector2(radius * .3, -radius * .3), maxf(2, radius * .1), Color("f0c45b"))
	if selected:
		draw_arc(p, radius + 5, 0, TAU, 32, Color("f7e5a5"), 2)

func _bar(point: Vector2, ratio: float, width: float, offset: float) -> void:
	var p := to_screen(point) - Vector2(width * .5, offset)
	draw_rect(Rect2(p, Vector2(width, 4)), Color("121716"))
	draw_rect(Rect2(p, Vector2(width * clampf(ratio, 0, 1), 4)), Color("8dbd77"))

extends Node2D

const SaveStore = preload("res://scripts/save_store.gd")
const SPEED := 300.0 # H003 source movement speed; scale/feel not runtime-matched.
var store := SaveStore.new()
var state: Dictionary = {}
var actor := Vector2(270, 380)
var destination := actor
var playing := false
var paused := false
var autosave_elapsed := 0.0
var ui: Control
var menu: PanelContainer
var menu_items: VBoxContainer
var status: Label
var identity: Label
var name_input: LineEdit

func _ready() -> void:
	get_tree().auto_accept_quit = false
	_build_ui()
	_show_title()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	var title := _label("T K o K   /   EASTERN KINGDOM", 27)
	title.position = Vector2(42, 27)
	ui.add_child(title)
	identity = _label("Offline adventure", 17)
	identity.position = Vector2(42, 65)
	ui.add_child(identity)
	var build_label := _label("EARLY PROTOTYPE · MOVEMENT & SAVING", 13)
	build_label.position = Vector2(810, 36)
	ui.add_child(build_label)
	status = _label("", 17)
	status.position = Vector2(42, 657)
	ui.add_child(status)
	menu = PanelContainer.new()
	menu.position = Vector2(390, 175)
	menu.custom_minimum_size = Vector2(420, 0)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("152126")
	panel.border_color = Color("8b7750")
	panel.set_border_width_all(1)
	panel.set_content_margin_all(28)
	menu.add_theme_stylebox_override("panel", panel)
	ui.add_child(menu)
	menu_items = VBoxContainer.new()
	menu_items.add_theme_constant_override("separation", 14)
	menu.add_child(menu_items)

func _label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("e4dfcd"))
	return label

func _button(text: String, callback: Callable, disabled: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 42
	button.add_theme_font_size_override("font_size", 18)
	button.disabled = disabled
	button.pressed.connect(callback)
	menu_items.add_child(button)
	return button

func _clear_menu() -> void:
	for child in menu_items.get_children():
		menu_items.remove_child(child)
		child.queue_free()
	menu.show()

func _show_title() -> void:
	playing = false
	paused = false
	identity.text = "Offline adventure"
	_clear_menu()
	menu_items.add_child(_label("Your journey", 30))
	var loaded := store.load_game()
	_button("Continue", _continue_game, not loaded.ok)
	_button("New Warrior", _create_menu)
	_button("Quit", func(): get_tree().quit())
	status.text = "A quiet place to begin. Combat and encounters are still in development."
	if not loaded.ok and loaded.get("kind") != "missing":
		status.text = loaded.error
	queue_redraw()

func _create_menu() -> void:
	_clear_menu()
	menu_items.add_child(_label("A new Warrior", 28))
	name_input = LineEdit.new()
	name_input.placeholder_text = "Character name"
	name_input.max_length = 32
	name_input.custom_minimum_size.y = 42
	menu_items.add_child(name_input)
	if FileAccess.file_exists(store.directory.path_join("journey.json")) or FileAccess.file_exists(store.directory.path_join("journey.backup.json")):
		menu_items.add_child(_label("Starting replaces your current journey.", 16))
	_button("Begin journey", _begin_game)
	_button("Back", _show_title)
	name_input.grab_focus()

func _begin_game() -> void:
	var candidate := SaveStore.new_character(name_input.text)
	var saved := store.save_game(candidate)
	if not saved.ok:
		status.text = saved.error
		return
	_enter_game(candidate)

func _continue_game() -> void:
	var loaded := store.load_game()
	if not loaded.ok:
		status.text = loaded.error
		return
	_enter_game(loaded.data)
	if loaded.recovered:
		status.text = "Recovered your previous save."

func _enter_game(data: Dictionary) -> void:
	state = data.duplicate(true)
	actor = Vector2(state.location.x, state.location.y)
	destination = actor
	playing = true
	paused = false
	autosave_elapsed = 0
	menu.hide()
	identity.text = "%s  ·  Warrior  ·  Solo" % state.hero.name
	status.text = "WASD / arrows or click to move     ·     Esc to pause     ·     F5 to save"
	queue_redraw()

func _pause_game() -> void:
	paused = true
	destination = actor
	_clear_menu()
	menu_items.add_child(_label("Paused", 30))
	_button("Resume", _resume_game)
	_button("Save journey", _save_game)
	_button("Save & return to title", _save_and_title)

func _resume_game() -> void:
	paused = false
	menu.hide()

func _save_game() -> bool:
	state.location.x = actor.x
	state.location.y = actor.y
	var result := store.save_game(state)
	status.text = "Journey saved." if result.ok else result.error
	return result.ok

func _save_and_title() -> void:
	if _save_game():
		_show_title()

func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if paused:
				_resume_game()
			else:
				_pause_game()
		elif event.keycode == KEY_F5:
			_save_game()
	if not paused and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		destination = _bounded(get_global_mouse_position())

func _process(delta: float) -> void:
	if not playing or paused:
		return
	var direction := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if direction != Vector2.ZERO:
		actor = _bounded(actor + direction.normalized() * SPEED * delta)
		destination = actor
	else:
		actor = actor.move_toward(destination, SPEED * delta)
	autosave_elapsed += delta
	if autosave_elapsed >= 30.0:
		autosave_elapsed = 0
		_save_game()
	queue_redraw()

func _bounded(point: Vector2) -> Vector2:
	return point.clamp(SaveStore.BOUNDS.position, SaveStore.BOUNDS.end - Vector2.ONE)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if not playing or _save_game():
			get_tree().quit()
		else:
			_pause_game()
			_button("Quit without saving", func(): get_tree().quit())
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and playing:
		_pause_game()

func _draw() -> void:
	draw_rect(Rect2(36, 110, 1128, 520), Color("202e29"))
	draw_rect(Rect2(40, 114, 1120, 512), Color("334238"), false, 2)
	# Placeholder staging ground, not recovered map terrain or navigable obstacles.
	var road := PackedVector2Array([Vector2(80, 410), Vector2(360, 410), Vector2(710, 300), Vector2(1120, 300)])
	draw_polyline(road, Color("545646"), 85, true)
	draw_polyline(road, Color("65624e"), 56, true)
	for i in range(24):
		var p := Vector2(92 + (i * 173) % 1010, 174 + (i * 97) % 410)
		draw_circle(p, 3 + i % 4, Color("415142"))
	draw_circle(Vector2(230, 340), 36, Color("202c27"))
	draw_circle(Vector2(230, 340), 17, Color("b0753f"))
	draw_circle(Vector2(230, 340), 9, Color("e2b767"))
	if playing:
		if actor.distance_to(destination) > 5:
			draw_arc(destination, 10, 0, TAU, 24, Color("bba46f"), 2)
		draw_ellipse_shadow(actor + Vector2(0, 16))
		draw_circle(actor, 18, Color("18252c"))
		draw_circle(actor, 14, Color("b3b9b1"))
		draw_arc(actor, 20, 0, TAU, 32, Color("dfc783"), 2)
		draw_line(actor + Vector2(15, 5), actor + Vector2(27, -20), Color("e2dfcf"), 4, true)
		draw_circle(actor + Vector2(-14, 3), 9, Color("637d8a"))

func draw_ellipse_shadow(center: Vector2) -> void:
	draw_set_transform(center, 0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 24, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)

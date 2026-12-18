extends Node2D
## Developer-only interactive probe. Never reads or writes campaign saves/rewards.
const Session = preload("res://scripts/combat_session.gd")
var fight := Session.new(17, "normal", "gnoll")
var hero := Vector2(700, 380)
var destination := hero
var message := "Click a target; Q: Shield Slam. WASD / ground click: move. R: reset."
var elapsed := 0.0
var capture := false
func _ready() -> void:
	fight.add_enemy("guard_2", "gnoll", "normal", Vector2(890, 430))
	capture = "--capture" in OS.get_cmdline_user_args()
	if capture:
		hero = Vector2(810, 380)
		destination = hero
		fight.select_target("guard_2")
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Q:
			message = fight.cast_slam(hero)
		elif event.keycode == KEY_R:
			fight.reset()
			hero = Vector2(700, 380)
			destination = hero
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for enemy in fight.actors.values():
			if event.position.distance_to(enemy.position) < 28 and fight.select_target(enemy.id):
				return
		fight.cancel_attack()
		destination = event.position.clamp(Vector2(60, 150), Vector2(1140, 600))
func _process(delta: float) -> void:
	var step := minf(delta, .05)
	if fight.health > 0:
		var direction := Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)))
		var desired := hero
		if direction != Vector2.ZERO:
			fight.cancel_attack()
			desired += direction.normalized() * 275 * step
			destination = desired
		elif fight.needs_approach(hero):
			desired = hero.move_toward(fight.target_position(), minf(275 * step, hero.distance_to(fight.target_position()) - (fight.stats.attack_range - 8)))
			destination = desired
		else:
			desired = hero.move_toward(destination, 275 * step)
		hero = fight.constrain_move(hero, desired.clamp(Vector2(60, 150), Vector2(1140, 600)))
		fight.step(step, hero)
	for event in fight.events:
		message = event.text
	fight.events.clear()
	queue_redraw()
	elapsed += step
	if capture and elapsed > .2:
		capture = false
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/home/vibehacker/.cache/tkok-two-enemies.png")
		get_tree().quit()
func _draw() -> void:
	draw_rect(Rect2(40, 140, 1120, 480), Color("24382e"))
	draw_string(ThemeDB.fallback_font, Vector2(50, 45), "Internal two-enemy probe — isolated from campaign saves", HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
	draw_string(ThemeDB.fallback_font, Vector2(50, 85), "HP %d / %d    Mana %d    Target: %s" % [fight.health, fight.stats.max_health, fight.mana, fight.target_id], HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	draw_string(ThemeDB.fallback_font, Vector2(50, 120), message, HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
	for enemy in fight.actors.values():
		if enemy.windup > 0:
			draw_arc(enemy.position, 100, 0, TAU, 48, Color("e8a05d"), 2)
		draw_circle(enemy.position, 20, Color("9a7652") if enemy.health > 0 else Color("49443c"))
		if fight.target_id == enemy.id:
			draw_arc(enemy.position, 27, 0, TAU, 32, Color("ffe393"), 2)
		draw_string(ThemeDB.fallback_font, enemy.position + Vector2(-60, -35), "%s · %d HP" % [enemy.id, enemy.health], HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	draw_circle(hero, 18, Color("b9c9d4"))
	draw_string(ThemeDB.fallback_font, Vector2(50, 660), "Click enemy · Q slam · WASD move · R reset · No rewards or save access", HORIZONTAL_ALIGNMENT_LEFT, -1, 18)

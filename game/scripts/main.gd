extends Node2D

const Campaign = preload("res://scripts/campaign.gd")
const SaveStore = preload("res://scripts/save_store.gd")
const CombatSession = preload("res://scripts/combat_session.gd")
const Difficulty = preload("res://scripts/difficulty_rules.gd")
const Progression = preload("res://scripts/progression.gd")
const Supplies = preload("res://scripts/supplies.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Talents = preload("res://scripts/warrior_talents.gd")
const Build = preload("res://scripts/character_build.gd")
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
var combat: RefCounted
var combat_hud: Label
var actions: HBoxContainer
var skill_buttons := {}
var slam_button: Button
var accumulator := 0.0
var floating: Array[Dictionary] = []
var pending_object := ""
var active_object := ""
var area_label: Label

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
	var build_label := _label("EARLY CAMPAIGN · WARRIOR", 13)
	build_label.position = Vector2(810, 36)
	ui.add_child(build_label)
	status = _label("", 14)
	status.position = Vector2(42, 701)
	ui.add_child(status)
	area_label = _label("", 17)
	area_label.position = Vector2(56, 122)
	ui.add_child(area_label)
	combat_hud = _label("", 17)
	combat_hud.position = Vector2(42, 635)
	ui.add_child(combat_hud)
	actions = HBoxContainer.new()
	actions.position = Vector2(42, 660)
	actions.add_theme_constant_override("separation", 10)
	ui.add_child(actions)
	for entry in [["Q · Slam", _cast_slam], ["1 · Charge", func(): _cast_skill("charge")], ["2 · Bellow", func(): _cast_skill("bellow")], ["3 · Whirlslash", func(): _cast_skill("whirl")], ["R · Rest", _rest], ["C · Character", _character_menu], ["T · Talents", _talent_menu], ["J · Journal", _journal_menu]]:
		var button := Button.new()
		button.text = entry[0]
		button.custom_minimum_size = Vector2(125, 32)
		button.add_theme_font_size_override("font_size", 14)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(entry[1])
		actions.add_child(button)
	for i in range(3):
		skill_buttons[["charge", "bellow", "whirl"][i]] = actions.get_child(i + 1)
	slam_button = actions.get_child(0)
	slam_button.tooltip_text = "Shield Slam · 10 mana · 3.5-second cooldown"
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
	menu.position = Vector2(390, 145)
	menu.custom_minimum_size = Vector2(420, 0)
	menu.size = Vector2(420, 0)
	menu.show()

func _show_title() -> void:
	playing = false
	paused = false
	identity.text = "Offline adventure"
	combat_hud.hide()
	area_label.hide()
	actions.hide()
	_clear_menu()
	menu_items.add_child(_label("Your journey", 30))
	var loaded := store.load_game()
	_button("Continue", _continue_game, not loaded.ok)
	_button("New Warrior", _create_menu)
	_button("Difficulties & challenges", _challenge_guide)
	_button("Quit", func(): get_tree().quit())
	status.text = "Begin on Normal. Earn XP and gold, develop your Warrior, and save your journey."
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
	menu_items.add_child(_label("Normal · Level 1 · Solo", 18))
	if FileAccess.file_exists(store.directory.path_join("journey.json")) or FileAccess.file_exists(store.directory.path_join("journey.backup.json")):
		menu_items.add_child(_label("Starting replaces your current journey.", 16))
	_button("Begin journey", _begin_game)
	_button("Back", _show_title)
	name_input.grab_focus()

func _begin_game() -> void:
	var candidate := SaveStore.new_character(name_input.text, "normal")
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
	if loaded.data.difficulty != "normal":
		status.text = "This older journey uses %s. Its save is preserved; campaign support is still to come." % Difficulty.title(loaded.data.difficulty)
		return
	_enter_game(loaded.data)
	if loaded.recovered:
		status.text = "Recovered your previous save."

func _enter_game(data: Dictionary) -> void:
	state = data.duplicate(true)
	combat = CombatSession.new(-1, state.difficulty, Campaign.enemy(state.location.area_id))
	combat.encounter_id = state.location.area_id
	combat.stats = Build.stats(state.progression)
	if state.location.area_id == "forest_glade":
		combat.add_enemy("enemy_2", "gnoll", state.difficulty, Vector2(940, 490))
	combat.restore(state.combat, state.campaign.encounters.get(state.location.area_id, {}))
	floating.clear()
	pending_object = ""
	active_object = ""
	accumulator = 0
	actor = Vector2(state.location.x, state.location.y)
	destination = actor
	playing = true
	paused = false
	autosave_elapsed = 0
	menu.hide()
	status.text = "Click people or exits to interact · E Interact · J Journal · C Character · Q/1/2/3 Skills · T Talents · R Rest · Esc Pause"
	area_label.text = Campaign.area_name(state.location.area_id)
	area_label.show()
	combat_hud.show()
	actions.show()
	_update_hud()
	queue_redraw()

func _challenge_guide() -> void:
	_clear_menu()
	menu.position = Vector2(210, 135)
	menu.custom_minimum_size.x = 780
	menu_items.add_child(_label("Difficulties & challenges", 28))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(724, 370)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	menu_items.add_child(scroll)
	var guide := _label(Difficulty.GUIDE, 17)
	guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(guide)
	_button("Back", _show_title)

func _pause_game() -> void:
	paused = true
	destination = actor
	actions.hide()
	_clear_menu()
	menu_items.add_child(_label("Paused", 30))
	_button("Resume", _resume_game)
	_button("Save journey", _save_game)
	_button("Save & return to title", _save_and_title)

func _resume_game() -> void:
	paused = false
	menu.hide()
	actions.show()

func _save_game() -> bool:
	if not combat.can_save():
		status.text = "Save after the fight or after escaping. Your previous save is intact."
		return false
	state.location.x = actor.x
	state.location.y = actor.y
	state.combat = combat.snapshot()
	_sync_encounter(state)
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
			if combat.health <= 0:
				return
			if paused:
				_resume_game()
			else:
				_pause_game()
		elif event.keycode == KEY_C and combat.health > 0:
			_character_menu()
		elif event.keycode == KEY_I and combat.health > 0:
			_inventory_menu()
		elif event.keycode == KEY_T and combat.health > 0:
			_talent_menu()
		elif not paused and event.keycode in [KEY_4, KEY_5, KEY_6]:
			_use_supply(["health", "mana", "spirit"][[KEY_4, KEY_5, KEY_6].find(event.keycode)])
		elif not paused and event.keycode in [KEY_1, KEY_2, KEY_3]:
			_cast_skill(["charge", "bellow", "whirl"][[KEY_1, KEY_2, KEY_3].find(event.keycode)])
		elif event.keycode == KEY_J and combat.health > 0:
			_journal_menu()
		elif not paused and event.keycode == KEY_E:
			_interact_nearest()
		elif event.keycode == KEY_F5:
			_save_game()
		elif not paused and event.keycode == KEY_Q:
			_cast_slam()
		elif not paused and event.keycode == KEY_R:
			_rest()
	if not paused and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_command_click(get_global_mouse_position())

func _command_click(point: Vector2) -> void:
	if combat.health <= 0:
		return
	pending_object = ""
	for entry in Campaign.visible_objects(state):
		if point.distance_to(entry[2]) <= 35:
			combat.cancel_attack()
			combat.cancel_charge()
			pending_object = entry[0]
			destination = entry[2]
			return
	for enemy in combat.actors.values():
		if point.distance_to(enemy.position) <= 35 and enemy.health > 0:
			combat.select_target(enemy.id)
			return
	combat.cancel_attack()
	combat.cancel_charge()
	destination = _bounded(point)

func _process(delta: float) -> void:
	if not playing or paused:
		return
	accumulator += minf(delta, .25)
	while accumulator >= 1.0 / 60.0 and not paused:
		_tick(1.0 / 60.0)
		accumulator -= 1.0 / 60.0
	_update_hud()
	queue_redraw()

func _tick(delta: float) -> void:
	var previous_position := actor
	var direction := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if direction != Vector2.ZERO:
		pending_object = ""
		combat.cancel_attack()
		combat.cancel_charge()
		actor = _bounded(actor + direction.normalized() * SPEED * delta)
		destination = actor
	elif not combat.charge_target_id.is_empty():
		actor = combat.charge_move(actor, delta)
		destination = actor
	elif combat.needs_approach(actor):
		actor = combat.navigate(actor, combat.target_position(), SPEED * delta, "hero", combat.stats.attack_range - 8)
		destination = actor
	else:
		actor = combat.navigate(actor, destination, SPEED * delta)
	actor = combat.constrain_move(previous_position, actor)
	combat.step(delta, actor)
	_drain_events()
	if not pending_object.is_empty() and actor.distance_to(destination) <= 80:
		var object := pending_object
		pending_object = ""
		_interact(object)
	for entry in floating:
		entry.life -= delta
	floating = floating.filter(func(entry): return entry.life > 0)
	autosave_elapsed += delta
	if autosave_elapsed >= 30.0 and combat.can_save():
		autosave_elapsed = 0
		_save_game()
	if combat.health <= 0:
		_defeat_menu()

func _cast_slam() -> void:
	if not playing or paused:
		return
	var error: String = combat.cast_slam(actor)
	if not error.is_empty():
		status.text = error
	_drain_events()
	_update_hud()
	queue_redraw()

func _cast_skill(id: String) -> void:
	if not playing or paused:
		return
	var error: String = combat.cast_skill(id, actor)
	if not error.is_empty():
		status.text = error
	_drain_events()
	_update_hud()
	queue_redraw()

func _rest() -> void:
	if not playing or paused:
		return
	if not combat.can_save() or actor.distance_to(combat.CAMP) > 110:
		status.text = "Escape the fight and return to the campfire before resting."
		return
	_restart_encounter(false)

func _restart_encounter(recover: bool) -> void:
	# Commit the new spawn cycle and retained rewards before changing the world.
	var candidate := state.duplicate(true)
	var area: String = state.location.area_id
	if area in Campaign.ENCOUNTERS:
		var cycle: int = int(candidate.campaign.encounters[area].cycle) + 1
		candidate.campaign.encounters[area] = Campaign.fresh_encounter(area, cycle)
		candidate.campaign.defeated[area] = false
	candidate.location.x = 270.0 if recover else actor.x
	candidate.location.y = 380.0 if recover else actor.y
	candidate.combat = {"health": combat.stats.max_health, "mana": combat.stats.max_mana,
		"supplies": combat.supply_timers.duplicate(true), "skill_cooldowns": Talents.cooldowns(), "slam_remaining": 0.0, "spider_defeated": area not in Campaign.ENCOUNTERS}
	var saved := store.save_game(candidate)
	if not saved.ok:
		status.text = saved.error
		return
	_enter_game(candidate)
	status.text = "Rested. Health and mana restored; enemies have returned. Your progress is retained."

func _drain_events() -> void:
	for event in combat.events:
		if event.get("kind") == "enemy_killed":
			_reward_enemy(event)
			continue
		if event.target == "world":
			status.text = event.text
		else:
			floating.append({"text": event.text, "point": actor if event.target == "hero" else combat.actors.get(event.get("target_id", event.target), combat.primary).position,
				"life": 1.3, "hero": event.target == "hero"})
	combat.events.clear()

func _update_hud() -> void:
	var level := Progression.level(int(state.progression.xp))
	identity.text = "%s · Warrior Lv %d · Normal · Gold %d · XP %d%s" % [state.hero.name, level, state.progression.gold, state.progression.xp, " / %d" % Progression.XP_FLOORS[level] if level < Progression.MAX_LEVEL else " (current level cap)"]
	combat_hud.text = "HP %d / %d    Mana %d / %d    AP %.2f    Armor %.2f" % [combat.health, combat.stats.max_health, combat.mana, combat.stats.max_mana, combat.stats.attack_power, combat.stats.armor]
	combat_hud.text += "    4 HP:%d  5 MP:%d  6 Spirit:%d" % [state.progression.supplies.health, state.progression.supplies.mana, state.progression.supplies.spirit]
	if combat.supply_timers.potion > 0:
		combat_hud.text += "  Potions %.1fs" % combat.supply_timers.potion
	if combat.supply_timers.spirit_remaining > 0:
		combat_hud.text += "  Spirit %ds" % combat.supply_timers.spirit_remaining
	slam_button.text = "Q · Slam · %.1fs" % combat.slam_remaining if combat.slam_remaining > 0 else "Q · Slam"
	slam_button.disabled = combat.stats.talents.slam == 0
	for id in skill_buttons:
		var button: Button = skill_buttons[id]
		var key: String = {"charge": "1 · Charge", "bellow": "2 · Bellow", "whirl": "3 · Whirl"}[id]
		button.text = key + (" · %.1fs" % combat.skill_cooldowns[id] if combat.skill_cooldowns[id] > 0 else "")
		button.disabled = combat.stats.talents[id] == 0
		button.tooltip_text = Talents.DEFINITIONS[id].help

func _reward_enemy(event: Dictionary) -> void:
	var area: String = state.location.area_id
	if area not in Campaign.ENCOUNTERS:
		return
	var record: Dictionary = state.campaign.encounters[area]
	var id: String = event.get("actor_id", "")
	var enemy = combat.actors.get(id)
	if enemy == null or event.get("area") != area or event.get("cycle", -1) != record.cycle or event.get("enemy") != enemy.kind or enemy.health > 0:
		return
	if not record.actors.has(id) or record.actors[id]:
		return
	# Defeat is the reward receipt; both are written with progression in one file.
	record.actors[id] = true
	state.campaign.defeated[area] = Campaign.cleared(record)
	var old_level := Progression.level(int(state.progression.xp))
	var reward := Progression.apply_kill(state.progression, enemy.kind, combat.reward_rng.randf_range(.8, 1.2))
	var level := Progression.level(int(state.progression.xp))
	var loot := _roll_equipment()
	if level > old_level:
		combat.stats = Build.stats(state.progression)
		combat.health = combat.stats.max_health
		combat.mana = combat.stats.max_mana
	var earned := "%s defeated · +%d XP · +%d gold" % [enemy.name, reward.xp, reward.gold]
	if not loot.is_empty():
		earned += " · " + loot
	if level > old_level:
		earned += " · Level %d! Press C to assign attributes." % level
	if _save_game():
		status.text = earned

func _roll_equipment() -> String:
	# Standalone ordinary tier0 drop policy, isolated from hit/reward randomness.
	if combat.loot_rng.randf() >= .2:
		return ""
	var definitions := Equipment.catalog()
	var definition: String = definitions.keys()[combat.loot_rng.randi_range(0, definitions.size() - 1)]
	var roll: float = combat.loot_rng.randf()
	var quality := 6 if roll < .15 else (3 if roll < .5 else 0)
	var inventory: Dictionary = state.progression.inventory
	var error := Equipment.add(inventory, definition, quality, true)
	if not error.is_empty():
		var value := Equipment.sell_price({"definition": definition, "quality": quality})
		state.progression.gold = mini(Progression.MAX_GOLD, int(state.progression.gold) + value)
		return "Bags and reserve full: loot sold for %d gold" % value
	return "Equipment found — I" + (" (reserve)" if inventory.items.size() >= Equipment.CAPACITY and not inventory.pending.is_empty() else "")

func _sync_encounter(data: Dictionary) -> void:
	if data.location.area_id in Campaign.ENCOUNTERS:
		data.campaign.defeated[data.location.area_id] = Campaign.cleared(data.campaign.encounters[data.location.area_id])

func _candidate() -> Dictionary:
	var candidate := state.duplicate(true)
	candidate.location.x = actor.x
	candidate.location.y = actor.y
	candidate.combat = combat.snapshot()
	_sync_encounter(candidate)
	return candidate

func _interact_nearest() -> void:
	var nearest := ""
	var distance := 81.0
	for entry in Campaign.visible_objects(state):
		if actor.distance_to(entry[2]) < distance:
			distance = actor.distance_to(entry[2])
			nearest = entry[0]
	if nearest.is_empty():
		status.text = "Move closer to a person or road exit, then press E."
	else:
		_interact(nearest)

func _interact(object: String) -> void:
	if not playing or combat.health <= 0:
		return
	if not combat.can_save():
		status.text = "Finish the fight or escape before talking or traveling."
		return
	for entry in Campaign.visible_objects(state):
		if entry[0] != object or actor.distance_to(entry[2]) > 80:
			continue
		active_object = object
		if object == "merchant":
			_shop_menu()
			return
		paused = true
		destination = actor
		actions.hide()
		_clear_menu()
		menu_items.add_child(_label(entry[1], 26))
		var description := _label(Campaign.description(state, object), 18)
		description.custom_minimum_size.x = 364
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		menu_items.add_child(description)
		for option in Campaign.options(state, object):
			_button(option[1], func(): _campaign_action(option[0]))
		_button("Return to game", _resume_game)
		return

func _campaign_action(action: String) -> void:
	if not playing or not combat.can_save():
		return
	var allowed := false
	for entry in Campaign.visible_objects(state):
		if entry[0] == active_object and actor.distance_to(entry[2]) <= 80:
			allowed = Campaign.options(state, active_object).any(func(option): return option[0] == action)
	if not allowed:
		return
	var candidate := _candidate()
	var message := ""
	var object := active_object
	var traveling := action.begins_with("travel_")
	if traveling:
		var next_area := action.trim_prefix("travel_")
		candidate.location = {"area_id": next_area, "x": 270.0, "y": 380.0}
		candidate.combat.spider_defeated = candidate.campaign.defeated.get(next_area, true)
		message = "Arrived: " + Campaign.area_name(next_area)
		if next_area == "vormur_temple" and candidate.campaign.quests.temple in [1, 2]:
			candidate.campaign.quests.temple = 2
			var arrival := Campaign.claim(candidate, "temple")
			message += " · " + (arrival.text if arrival.ok else arrival.error)
	else:
		var result := Campaign.apply(candidate, action)
		if not result.ok:
			status.text = result.error
			return
		message = result.text
	var next_level := Progression.level(int(candidate.progression.xp))
	if next_level > Progression.level(int(state.progression.xp)):
		var next_stats := Build.stats(candidate.progression)
		candidate.combat.health = next_stats.max_health
		candidate.combat.mana = next_stats.max_mana
		message += " · Level %d! Press C to assign attributes." % next_level
	var saved := store.save_game(candidate)
	if not saved.ok:
		status.text = saved.error
		return
	_enter_game(candidate)
	status.text = message
	if not traveling:
		_interact(object)

func _journal_menu() -> void:
	if not playing or combat.health <= 0:
		return
	paused = true
	destination = actor
	pending_object = ""
	actions.hide()
	_clear_menu()
	menu.position = Vector2(285, 155)
	menu.custom_minimum_size.x = 630
	menu_items.add_child(_label("Quest journal", 28))
	var journal := _label(Campaign.journal(state), 18)
	journal.custom_minimum_size.x = 574
	journal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(574, 350)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	journal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(journal)
	menu_items.add_child(scroll)
	_button("Return to game", _resume_game)

func _character_menu() -> void:
	if not playing or combat.health <= 0:
		return
	paused = true
	destination = actor
	actions.hide()
	_clear_menu()
	menu.position = Vector2(320, 130)
	menu.custom_minimum_size.x = 560
	var level := Progression.level(int(state.progression.xp))
	menu_items.add_child(_label("%s · Level %d Warrior" % [state.hero.name, level], 24))
	menu_items.add_child(_label("Unspent attributes: %d" % Progression.unspent(state.progression), 19))
	menu_items.add_child(_label("STR %d   AGI %d   INT %d\nHealth %d   Mana %d   Armor %.2f\nAttack power %.2f   Gold %d" % [combat.stats.strength, combat.stats.agility, combat.stats.intellect, combat.stats.max_health, combat.stats.max_mana, combat.stats.armor, combat.stats.attack_power, state.progression.gold], 17))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	menu_items.add_child(grid)
	for index in range(9):
		var button := Button.new()
		button.text = "%s (%d) +" % [Progression.STAT_NAMES[index], state.progression.allocated[index]]
		button.tooltip_text = Progression.STAT_HELP[index]
		button.custom_minimum_size = Vector2(160, 40)
		button.disabled = Progression.unspent(state.progression) == 0 or not combat.can_save()
		button.pressed.connect(func(): _allocate_stat(index))
		grid.add_child(button)
	menu_items.add_child(_label("Four attribute points per level. Assign outside combat.", 16))
	_button("Inventory · I", _inventory_menu)
	_button("Return to game", _resume_game)

func _allocate_stat(index: int) -> void:
	if index < 0 or index >= 9 or not combat.can_save() or Progression.unspent(state.progression) <= 0:
		return
	var candidate := state.duplicate(true)
	candidate.progression.allocated[index] += 1
	var next_stats := Build.stats(candidate.progression)
	candidate.combat = combat.snapshot()
	_sync_encounter(candidate)
	candidate.combat.health = minf(next_stats.max_health, combat.health + next_stats.max_health - combat.stats.max_health)
	candidate.combat.mana = minf(next_stats.max_mana, combat.mana + next_stats.max_mana - combat.stats.max_mana)
	candidate.location.x = actor.x
	candidate.location.y = actor.y
	var saved := store.save_game(candidate)
	if not saved.ok:
		status.text = saved.error
		return
	state = candidate
	combat.stats = next_stats
	combat.restore(state.combat, state.campaign.encounters.get(state.location.area_id, {}))
	status.text = "Attribute assigned and journey saved."
	_update_hud()
	_character_menu()

func _talent_menu() -> void:
	if not playing or combat.health <= 0:
		return
	paused = true
	destination = actor
	pending_object = ""
	actions.hide()
	_clear_menu()
	menu.position = Vector2(240, 125)
	menu.custom_minimum_size.x = 720
	var level := Progression.level(int(state.progression.xp))
	menu_items.add_child(_label("Warrior talents · %d points available" % Talents.unspent(state.progression.talents, level), 24))
	menu_items.add_child(_label("One starting point, then one every even level. Learn outside combat.", 16))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(664, 330)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 12)
	scroll.add_child(rows)
	menu_items.add_child(scroll)
	for id in Talents.DEFINITIONS:
		var d: Dictionary = Talents.DEFINITIONS[id]
		var button := Button.new()
		button.text = "%s  %d/%d · Level %d · Learn" % [d.name, state.progression.talents[id], d.max, d.level]
		var error := Talents.learn_error(state.progression.talents, level, id)
		button.disabled = not error.is_empty() or not combat.can_save()
		button.tooltip_text = error
		button.pressed.connect(func(): _learn_talent(id))
		rows.add_child(button)
		var help := _label(d.help, 15)
		help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		help.custom_minimum_size.x = 640
		rows.add_child(help)
	_button("Reset talents at camp · free through level 10", _reset_talents, not combat.can_save() or actor.distance_to(combat.CAMP) > 110)
	_button("Return to game", _resume_game)

func _learn_talent(id: String) -> void:
	if not playing or not combat.can_save():
		return
	var level := Progression.level(int(state.progression.xp))
	var error := Talents.learn_error(state.progression.talents, level, id)
	if not error.is_empty():
		status.text = error
		return
	var candidate := _candidate()
	candidate.progression.talents[id] += 1
	_commit_build(candidate)

func _reset_talents() -> void:
	if not playing or not combat.can_save() or actor.distance_to(combat.CAMP) > 110:
		return
	var candidate := _candidate()
	candidate.progression.talents = Talents.fresh(false)
	_commit_build(candidate)

func _commit_build(candidate: Dictionary, panel: String = "talents") -> bool:
	var next_stats := Build.stats(candidate.progression)
	# Preserve missing resources symmetrically; reject a reduction that would kill.
	candidate.combat.health = combat.health + next_stats.max_health - combat.stats.max_health
	candidate.combat.mana = combat.mana + next_stats.max_mana - combat.stats.max_mana
	if candidate.combat.health <= 0 or candidate.combat.mana < 0:
		status.text = "Rest before changing to a build with lower maximum resources."
		return false
	var result := store.save_game(candidate)
	if not result.ok:
		status.text = result.error
		return false
	_enter_game(candidate)
	if panel == "inventory":
		_inventory_menu()
	elif panel == "shop":
		_shop_menu()
	else:
		_talent_menu()
	status.text = "Build saved. Changing equipment or talents preserves missing resources."
	return true

func _near_merchant() -> bool:
	return playing and state.location.area_id == "tol_calm" and actor.distance_to(Vector2(580, 190)) <= 80 and combat.can_save()

func _inventory_menu() -> void:
	if not playing or combat.health <= 0:
		return
	paused = true
	destination = actor
	pending_object = ""
	actions.hide()
	_clear_menu()
	menu.position = Vector2(180, 125)
	menu.custom_minimum_size.x = 840
	var inventory: Dictionary = state.progression.inventory
	menu_items.add_child(_label("Equipment · %d/%d owned · %d in reserve · %d gold" % [inventory.items.size(), Equipment.CAPACITY, inventory.pending.size(), state.progression.gold], 23))
	menu_items.add_child(_label("Change gear outside combat. Sell near the Tol'Calm merchant. Empty offhand uses your class shield.", 15))
	_supply_buttons(false)
	var rows := _scroll_rows(Vector2(784, 290))
	if inventory.items.is_empty():
		rows.add_child(_label("No equipment yet. Visit the Tol'Calm merchant or defeat ordinary enemies.", 16))
	for item in inventory.items:
		var slot: String = Equipment.catalog()[item.definition].slot
		var equipped: bool = inventory.equipped[slot] == item.uid
		var info := _label(("EQUIPPED · " if equipped else "") + Equipment.describe(item), 16)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.custom_minimum_size.x = 750
		rows.add_child(info)
		var buttons := HBoxContainer.new()
		rows.add_child(buttons)
		for entry in [["Unequip" if equipped else "Equip", "unequip" if equipped else "equip"], ["Sell · %d gold" % Equipment.sell_price(item), "sell"]]:
			var button := Button.new()
			button.text = entry[0]
			button.disabled = not combat.can_save() or (entry[1] == "sell" and (equipped or not _near_merchant()))
			button.pressed.connect(func(): _inventory_action(entry[1], int(item.uid)))
			buttons.add_child(button)
	for item in inventory.pending:
		var button := Button.new()
		button.text = "Collect reserve · " + Equipment.catalog()[item.definition].name
		button.disabled = not combat.can_save() or inventory.items.size() >= Equipment.CAPACITY
		button.pressed.connect(func(): _inventory_action("collect", int(item.uid)))
		rows.add_child(button)
	if _near_merchant():
		_button("Merchant stock", _shop_menu)
	_button("Return to game", _resume_game)

func _scroll_rows(size_hint: Vector2) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = size_hint
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 12)
	scroll.add_child(rows)
	menu_items.add_child(scroll)
	return rows

func _shop_menu() -> void:
	if not _near_merchant():
		return
	paused = true
	destination = actor
	pending_object = ""
	actions.hide()
	_clear_menu()
	menu.position = Vector2(180, 125)
	menu.custom_minimum_size.x = 840
	menu_items.add_child(_label("Tol'Calm outfitter · %d gold" % state.progression.gold, 25))
	menu_items.add_child(_label("Reliable level-one equipment. Purchases enter your inventory; equip them with I.", 16))
	_supply_buttons(true)
	var rows := _scroll_rows(Vector2(784, 290))
	for definition in Equipment.catalog():
		var item := {"definition": definition, "quality": 0}
		var info := _label(Equipment.describe(item), 16)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.custom_minimum_size.x = 750
		rows.add_child(info)
		var button := Button.new()
		button.text = "Buy · %d gold" % Equipment.price(item)
		button.disabled = state.progression.gold < Equipment.price(item) or state.progression.inventory.items.size() >= Equipment.CAPACITY
		button.pressed.connect(func(): _buy_equipment(definition))
		rows.add_child(button)
	_button("Inventory / Sell · I", _inventory_menu)
	_button("Return to game", _resume_game)

func _supply_buttons(buying: bool) -> void:
	var row := HBoxContainer.new()
	menu_items.add_child(row)
	for id in Supplies.DEFINITIONS:
		var d: Dictionary = Supplies.DEFINITIONS[id]
		var button := Button.new()
		button.custom_minimum_size = Vector2(250, 32)
		button.text = ("Buy %s · %dg" % [d.name, d.price]) if buying else ("%s · Use %s (%d)" % [d.key, id.capitalize(), state.progression.supplies[id]])
		button.tooltip_text = d.help
		button.disabled = (state.progression.gold < d.price or state.progression.supplies[id] >= Supplies.STACK_LIMIT) if buying else state.progression.supplies[id] == 0
		button.pressed.connect(func(): _buy_supply(id) if buying else _use_supply(id))
		row.add_child(button)

func _buy_supply(id: String) -> void:
	if not _near_merchant() or not Supplies.DEFINITIONS.has(id):
		return
	var price: int = Supplies.DEFINITIONS[id].price
	if state.progression.gold < price or state.progression.supplies[id] >= Supplies.STACK_LIMIT:
		return
	var candidate := _candidate()
	candidate.progression.gold -= price
	candidate.progression.supplies[id] += 1
	if _commit_build(candidate, "shop"):
		status.text = "Supply purchased and saved. Use 4/5/6 or the inventory buttons."

func _use_supply(id: String) -> void:
	if not playing or combat.health <= 0:
		return
	var owned: Dictionary = state.progression.supplies.duplicate(true)
	var resources := {"health": combat.health, "mana": combat.mana, "supplies": combat.supply_timers.duplicate(true)}
	var error := Supplies.use(id, owned, resources, combat.stats)
	if not error.is_empty():
		status.text = error
		return
	if combat.can_save():
		var candidate := _candidate()
		candidate.progression.supplies = owned
		candidate.combat.health = resources.health
		candidate.combat.mana = resources.mana
		candidate.combat.supplies = resources.supplies
		var saved := store.save_game(candidate)
		if not saved.ok:
			status.text = saved.error
			return
		state = candidate
	else:
		# During combat, consumption belongs to the pending encounter transaction.
		state.progression.supplies = owned
	combat.health = resources.health
	combat.mana = resources.mana
	combat.supply_timers = resources.supplies
	_update_hud()
	if paused:
		_inventory_menu()
	status.text = Supplies.DEFINITIONS[id].name + " used."

func _buy_equipment(definition: String) -> void:
	if not _near_merchant() or not Equipment.catalog().has(definition):
		return
	var price := Equipment.price({"definition": definition, "quality": 0})
	if state.progression.gold < price:
		return
	var candidate := _candidate()
	var error := Equipment.add(candidate.progression.inventory, definition)
	if not error.is_empty():
		status.text = error
		return
	candidate.progression.gold -= price
	if _commit_build(candidate, "shop"):
		status.text = "Equipment purchased and saved. Press I to equip it."

func _inventory_action(action: String, uid: int) -> void:
	if not playing or not combat.can_save():
		return
	var candidate := _candidate()
	var inventory: Dictionary = candidate.progression.inventory
	if action == "collect":
		if inventory.items.size() >= Equipment.CAPACITY:
			return
		var found := false
		for item in inventory.pending:
			if item.uid == uid:
				inventory.items.append(item)
				inventory.pending.erase(item)
				found = true
				break
		if not found:
			return
	else:
		var item := Equipment.find_item(inventory, uid)
		if item.is_empty():
			return
		var d: Dictionary = Equipment.catalog()[item.definition]
		match action:
			"equip":
				if Progression.level(int(candidate.progression.xp)) < d.level:
					return
				inventory.equipped[d.slot] = uid
			"unequip":
				if inventory.equipped[d.slot] != uid:
					return
				inventory.equipped[d.slot] = 0
			"sell":
				if not _near_merchant() or uid in inventory.equipped.values():
					return
				candidate.progression.gold = mini(Progression.MAX_GOLD, int(candidate.progression.gold) + Equipment.sell_price(item))
				inventory.items.erase(item)
			_:
				return
	_commit_build(candidate, "inventory")

func _defeat_menu() -> void:
	paused = true
	combat.cancel_attack()
	actions.hide()
	_clear_menu()
	menu_items.add_child(_label("Defeated", 30))
	menu_items.add_child(_label("Your earned XP, gold and attributes are retained.", 16))
	_button("Retry from camp", _retry)
	_button("Return to title", _show_title)

func _retry() -> void:
	_restart_encounter(true)

func _bounded(point: Vector2) -> Vector2:
	return point.clamp(SaveStore.BOUNDS.position, SaveStore.BOUNDS.end - Vector2.ONE)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if not playing or _save_game():
			get_tree().quit()
		else:
			if combat.health <= 0:
				_defeat_menu()
			else:
				_pause_game()
			_button("Quit without saving", func(): get_tree().quit())
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and playing and not paused:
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
		for entry in Campaign.visible_objects(state):
			var point: Vector2 = entry[2]
			draw_circle(point, 19, Color("627e83") if entry[0] in ["home", "forest", "temple", "cave"] else Color("aa9560"))
			draw_arc(point, 23, 0, TAU, 24, Color("d9c58f"), 2)
			draw_string(ThemeDB.fallback_font, point + Vector2(-72, -31), entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("e4dfcd"))
		if combat.enemy_id != "none":
			for enemy in combat.actors.values():
				_draw_enemy(enemy)
		if actor.distance_to(destination) > 5:
			draw_arc(destination, 10, 0, TAU, 24, Color("bba46f"), 2)
		draw_ellipse_shadow(actor + Vector2(0, 16))
		draw_circle(actor, 18, Color("18252c"))
		draw_circle(actor, 14, Color("b3b9b1"))
		draw_arc(actor, 20, 0, TAU, 32, Color("dfc783"), 2)
		draw_line(actor + Vector2(15, 5), actor + Vector2(27, -20), Color("e2dfcf"), 4, true)
		draw_circle(actor + Vector2(-14, 3), 9, Color("637d8a"))
		if combat.hero_windup > 0:
			draw_arc(actor, 28, -PI / 2, -PI / 2 + TAU * (1.0 - combat.hero_windup / combat.stats.attack_windup), 24, Color("f6d990"), 3)
		if combat.whirl_windup > 0:
			draw_arc(actor, 175, 0, TAU, 48, Color("f6d990"), 2)
		_draw_bar(actor + Vector2(-25, -36), 50, combat.health / combat.stats.max_health, Color("73b97a"))
		for entry in floating:
			draw_string(ThemeDB.fallback_font, entry.point + Vector2(-35, -78 - (1.3 - entry.life) * 28), entry.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("f6b3a1") if entry.hero else Color("f4df9b"))

func _draw_bar(point: Vector2, width: float, ratio: float, color: Color) -> void:
	draw_rect(Rect2(point, Vector2(width, 6)), Color("121c1d"))
	draw_rect(Rect2(point, Vector2(width * clampf(ratio, 0, 1), 6)), color)

func _draw_enemy(enemy: RefCounted) -> void:
	var p: Vector2 = enemy.position
	if enemy.health <= 0:
		draw_circle(p, 18, Color("3b3830"))
		draw_string(ThemeDB.fallback_font, p + Vector2(-38, -30), "Defeated", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("aeaa97"))
		return
	if combat.selected and combat.target_id == enemy.id:
		draw_arc(p, 30, 0, TAU, 32, Color("dec584"), 2)
	if enemy.windup > 0:
		draw_circle(p, CombatSession.SPIDER_RANGE, Color(1, .45, .15, .12))
		draw_arc(p, CombatSession.SPIDER_RANGE, 0, TAU, 48, Color("d58c4d"), 2)
	if enemy.kind == "gnoll":
		draw_circle(p, 20, Color("ad805c"))
		draw_line(p + Vector2(15, 4), p + Vector2(35, -22), Color("a0a9a5"), 7)
	for side in ([-1, 1] if enemy.kind == "spider" else []):
		for leg in range(4):
			var joint := p + Vector2(side * 28, (leg - 1.5) * 12)
			draw_polyline(PackedVector2Array([p, joint, joint + Vector2(side * 7, 12)]), Color("967b65"), 3, true)
	draw_circle(p, 19, Color("786655"))
	draw_circle(p + Vector2(-7, -5), 3, Color("f3b774"))
	draw_circle(p + Vector2(7, -5), 3, Color("f3b774"))
	_draw_bar(p + Vector2(-35, -39), 70, enemy.health / enemy.max_health, Color("ca8060"))
	draw_string(ThemeDB.fallback_font, p + Vector2(-55, -49), "%s · %d HP" % [enemy.name, enemy.health], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("e4dfcd"))

func draw_ellipse_shadow(center: Vector2) -> void:
	draw_set_transform(center, 0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 24, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)

extends RefCounted
## Source-backed effects, standalone stack limits and transactional use policy.
const DEFINITIONS := {
	"health": {"name": "Small health potion", "price": 15, "key": "4", "help": "Restore 125 HP. Shared potion cooldown: 15s."},
	"mana": {"name": "Small mana potion", "price": 22, "key": "5", "help": "Restore 65 MP. Shared potion cooldown: 24s."},
	"spirit": {"name": "Elixir of Spirit", "price": 60, "key": "6", "help": "For 600s, restore 2 + 2% max MP every 3s. Refresh replaces the duration. 15s elixir cooldown."}}
const STACK_LIMIT := 99
static func stacks() -> Dictionary:
	return {"health": 0, "mana": 0, "spirit": 0}
static func timers() -> Dictionary:
	return {"potion": 0.0, "elixir": 0.0, "spirit_remaining": 0.0, "spirit_tick": 0.0}
static func number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))
static func valid_stacks(data: Variant) -> bool:
	if not data is Dictionary or data.size() != DEFINITIONS.size():
		return false
	for id in DEFINITIONS:
		var value: Variant = data.get(id)
		if not number(value) or value != floorf(value) or value < 0 or value > STACK_LIMIT:
			return false
	return true
static func valid_timers(data: Variant) -> bool:
	if not data is Dictionary or data.size() != 4:
		return false
	var limits := {"potion": 24.0, "elixir": 15.0, "spirit_remaining": 600.0, "spirit_tick": 3.0}
	for key in limits:
		if not number(data.get(key)) or data[key] < 0 or data[key] > limits[key]:
			return false
	return (data.spirit_remaining == 0 and data.spirit_tick == 0) or (data.spirit_remaining > 0 and data.spirit_tick > 0)

static func use(id: String, owned: Dictionary, resources: Dictionary, stats: Dictionary) -> String:
	if not DEFINITIONS.has(id) or owned.get(id, 0) <= 0:
		return "No supply of that type. Visit the Tol'Calm outfitter."
	if resources.health <= 0:
		return "Recover at camp first."
	var time: Dictionary = resources.supplies
	if id == "spirit":
		if time.elixir > 0:
			return "Your elixir is still recharging."
		time.elixir = 15.0
		time.spirit_remaining = 600.0
		time.spirit_tick = 3.0
	else:
		if time.potion > 0:
			return "Health and mana potions share a cooldown."
		if id == "health":
			if resources.health >= stats.max_health:
				return "Health is already full."
			resources.health = minf(stats.max_health, resources.health + 125)
			time.potion = 15.0
		else:
			if resources.mana >= stats.max_mana:
				return "Mana is already full."
			resources.mana = minf(stats.max_mana, resources.mana + 65)
			time.potion = 24.0
	owned[id] -= 1
	return ""

static func step(delta: float, time: Dictionary, mana: float, max_mana: float) -> float:
	if not is_finite(delta) or delta <= 0:
		return mana
	time.potion = maxf(0, time.potion - delta)
	time.elixir = maxf(0, time.elixir - delta)
	var active := minf(delta, time.spirit_remaining)
	if active > 0:
		time.spirit_remaining = maxf(0, time.spirit_remaining - active)
		time.spirit_tick -= active
		while time.spirit_tick <= .000000001:
			mana = minf(max_mana, mana + 2 + .02 * max_mana)
			time.spirit_tick += 3
		if time.spirit_remaining <= .000000001:
			time.spirit_remaining = 0.0
			time.spirit_tick = 0.0
	return mana

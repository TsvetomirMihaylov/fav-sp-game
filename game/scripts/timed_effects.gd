extends RefCounted
## Encounter-local effects. Refresh replaces the record; base stats never change.
## Modifiers are snapshotted on application, read at hit resolution, expired first.
const LIMITS := {"attack_reduction": 1.0, "physical_reduction": 1.0, "crit_power_bonus": 1000.0, "movement_reduction": 1.0, "attack_speed_reduction": .9, "stun": 1.0, "reflect": 1.0}
var _actors: Dictionary = {}

func apply(actor_id: String, key: String, duration: float, modifiers: Dictionary) -> bool:
	if actor_id.is_empty() or key.is_empty() or not is_finite(duration) or duration <= 0 or modifiers.is_empty():
		return false
	for name in modifiers:
		var value: Variant = modifiers[name]
		if name not in LIMITS or not (value is float or value is int):
			return false
		if not is_finite(float(value)) or value < 0 or value > LIMITS[name]:
			return false
	if not _actors.has(actor_id):
		_actors[actor_id] = {}
	_actors[actor_id][key] = {"remaining": duration, "modifiers": modifiers.duplicate(true)}
	return true

func advance(delta: float) -> void:
	if not is_finite(delta) or delta <= 0:
		return
	for actor_id in _actors.keys():
		for key in _actors[actor_id].keys():
			var effect: Dictionary = _actors[actor_id][key]
			effect.remaining = maxf(0, effect.remaining - delta)
			if effect.remaining <= .000000001:
				_actors[actor_id].erase(key)
		if _actors[actor_id].is_empty():
			_actors.erase(actor_id)

func factors(actor_id: String) -> Dictionary:
	var result := {"attack_multiplier": 1.0, "physical_multiplier": 1.0, "crit_power_bonus": 0.0, "movement_multiplier": 1.0, "attack_speed_multiplier": 1.0, "stunned": false, "reflect": 0.0}
	var entries: Dictionary = _actors.get(actor_id, {})
	var keys := entries.keys()
	keys.sort()
	for key in keys:
		var modifiers: Dictionary = entries[key].modifiers
		result.attack_multiplier *= 1.0 - float(modifiers.get("attack_reduction", 0))
		result.physical_multiplier *= 1.0 - float(modifiers.get("physical_reduction", 0))
		result.crit_power_bonus += float(modifiers.get("crit_power_bonus", 0))
		result.movement_multiplier *= 1.0 - float(modifiers.get("movement_reduction", 0))
		result.attack_speed_multiplier *= 1.0 - float(modifiers.get("attack_speed_reduction", 0))
		result.stunned = result.stunned or modifiers.get("stun", 0) > 0
		result.reflect = maxf(result.reflect, modifiers.get("reflect", 0))
	return result

func remove(actor_id: String, key: String) -> void:
	if _actors.has(actor_id):
		_actors[actor_id].erase(key)
		if _actors[actor_id].is_empty():
			_actors.erase(actor_id)

func clear_actor(actor_id: String) -> void:
	_actors.erase(actor_id)

func clear() -> void:
	_actors.clear()

func is_empty() -> bool:
	return _actors.is_empty()

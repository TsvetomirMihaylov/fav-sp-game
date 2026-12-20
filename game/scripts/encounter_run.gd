extends RefCounted
## Internal earned-character boundary. No campaign boss entry/rewards until P05.
const Store = preload("res://scripts/save_store.gd")
const Boss = preload("res://scripts/broodmother_session.gd")
var session: RefCounted
var character: Dictionary = {}
var receipt: Dictionary = {}
var returned := false
var delivered := false
var abandoned := false

func enter(data: Dictionary, seed_value: int = -1) -> bool:
	if session != null or not Store.validate(data).is_empty() or data.difficulty != "normal":
		return false
	character = data.duplicate(true)
	session = Boss.new(seed_value, character.progression, character.combat)
	return true

func update(delta: float, movement: Vector2 = Vector2.ZERO) -> void:
	if session == null or returned or not is_finite(delta) or delta <= 0:
		return
	session.step(delta, movement)
	_collect()

func abandon() -> void:
	if session == null or returned or not session.phase.result.is_empty():
		return
	abandoned = true
	session.finish("Abandoned")
	_collect()

func _collect() -> void:
	if not receipt.is_empty() or session.phase.result.is_empty():
		return
	var victory: bool = session.phase.result in ["normal", "vx", "uvx"]
	receipt = {"encounter": "broodmother", "outcome": "victory" if victory else ("abandon" if abandoned else "defeat"),
		"objective": session.phase.result}

func take_outcome() -> Dictionary:
	if session == null or delivered:
		return {}
	_collect()
	if receipt.is_empty():
		return {}
	delivered = true
	return receipt.duplicate(true) # Consumer may apply one transaction; no invented boss reward.

func return_character() -> Dictionary:
	if session == null or returned:
		return {}
	_collect()
	if receipt.is_empty():
		return {}
	returned = true
	var result := character.duplicate(true)
	if receipt.outcome == "victory":
		result.combat.health = session.health
		result.combat.mana = session.mana
		result.combat.slam_remaining = session.slam_cooldown
		result.progression.supplies = session.owned_supplies.duplicate(true)
		result.combat.supplies = session.supply_timers.duplicate(true)
		result.combat.skill_cooldowns = session.skill_cooldowns.duplicate(true)
	# Failed/abandoned internal attempts roll back to the entry snapshot.
	# Public death/travel policy and reward commit are deliberately P04/P05.
	return result

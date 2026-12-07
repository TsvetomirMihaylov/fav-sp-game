extends RefCounted
## Normal solo spell delivery. Source OLM/OMM, D3U/D4U, CRV..CVV, E6O/FFO.
## The one-second locked web windup is a standalone solo adaptation.

const MISSILE_SPEED := 1200.0
const WEB_RANGE := 1200.0
const WEB_HALF_ANGLE := deg_to_rad(27.5)
const RETURN_RANGE := 2000.0
const WEB_WINDUP := 1.0
const EPSILON := .000001

var elapsed := 0.0
var web_cast: Dictionary = {}
var missiles: Array[Dictionary] = []
var debuffs: Dictionary = {}
var notice := ""

func clear() -> void:
	elapsed = 0
	web_cast.clear()
	missiles.clear()
	debuffs.clear()
	notice = ""

func launch_acid(origin: Vector2) -> void:
	missiles.append({"kind": "acid", "position": origin})
	notice = "Acid ball incoming — poison follows you. Watch your health."

func begin_web(origin: Vector2, target: Vector2, radial: bool = false) -> void:
	var direction := origin.direction_to(target)
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	web_cast = {"origin": origin, "direction": direction, "radial": radial,
		"deadline": elapsed + (0.0 if radial else WEB_WINDUP)}
	notice = "Return web incoming — prepare for a root." if radial else "Web spray — move sideways out of the cone before it fires!"

static func in_web_cone(origin: Vector2, direction: Vector2, target: Vector2) -> bool:
	var offset := target - origin
	return offset.length() <= WEB_RANGE and (offset.is_zero_approx() or absf(direction.angle_to(offset)) <= WEB_HALF_ANGLE + EPSILON)

func remaining(kind: String) -> float:
	return maxf(0, float(debuffs[kind].expires) - elapsed) if debuffs.has(kind) else 0.0

func rooted() -> bool:
	return remaining("web") > EPSILON

func casting_web() -> bool:
	return not web_cast.is_empty()

func _apply(kind: String, duration: float, damage: float) -> void:
	# FFO refreshes the same buff and restarts its periodic clock; no extra stack.
	debuffs[kind] = {"expires": elapsed + duration, "next_tick": elapsed + 1.0, "damage": damage}

func step(delta: float, hero: Vector2, phase: int) -> float:
	if not is_finite(delta) or delta <= 0:
		return 0
	elapsed += delta
	var damage := 0.0
	for kind in debuffs.keys():
		var effect: Dictionary = debuffs[kind]
		# E6O dispatches the last periodic hit before natural expiry.
		while effect.next_tick <= minf(elapsed, effect.expires) + EPSILON:
			damage += effect.damage
			effect.next_tick += 1.0
		if elapsed + EPSILON >= effect.expires:
			debuffs.erase(kind)
	if not web_cast.is_empty() and elapsed + EPSILON >= web_cast.deadline:
		var hits := hero.distance_to(web_cast.origin) <= RETURN_RANGE if web_cast.radial else in_web_cone(web_cast.origin, web_cast.direction, hero)
		if hits:
			missiles.append({"kind": "web", "position": web_cast.origin})
		else:
			notice = "Web spray avoided."
		web_cast.clear()
	for missile in missiles.duplicate():
		# A selected target is tracked in flight, not a stale ground location.
		missile.position = missile.position.move_toward(hero, MISSILE_SPEED * delta)
		if missile.position.distance_to(hero) > EPSILON:
			continue
		if missile.kind == "acid":
			# D4U has no immediate splash hit with only one hero in the arena.
			_apply("acid", 7.0, 18.4)
			notice = "Acid poison: 7 seconds. Moving does not remove it."
		else:
			# Source reads the current phase when the projectile/buff lands.
			var factor := .2 if phase == 3 else 1.0
			damage += 32.0 * factor
			_apply("web", 5.0, 19.2 * factor)
			notice = "Webbed for 5 seconds — attacks and potions still work."
		missiles.erase(missile)
	return damage

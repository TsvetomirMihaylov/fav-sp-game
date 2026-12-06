extends RefCounted
## Deterministic encounter timeline and objective state, independent of rendering.
## WKR/V0R/CWV/CXV/CYV and V8R/V9R/WGR/WAR; see docs/broodmother-prototype.md.

const ORIGIN := Vector2(22624, 1760)
const ARENA := Rect2(0, 0, 1856, 1952)
const ENTRY := Vector2(320, 992)
const BOSS_START := Vector2(1284.3, 963.9)
const RETURN_POINT := Vector2(944, 784)
const EGG_POINTS := [Vector2(496, 752), Vector2(816, 560), Vector2(1232, 560),
	Vector2(1552, 976), Vector2(1424, 1456), Vector2(1168, 1552),
	Vector2(656, 1424), Vector2(480, 1200)]
const ADD_POINTS := [Vector2(944, 1392), Vector2(656, 752), Vector2(1136, 624), Vector2(1456, 752)]

var nightmare := false
var active := false
var phase := 0
var elapsed := 0.0
var phase_deadline := INF
var acid_deadline := INF
var web_deadline := INF
var egg_deadline := INF
var add_deadline := INF
var egg_index := 0
var egg_phases := 0
var phase_score := 0 # Source HOE: arena exit sets -1; later phase entries increment.
var eggs_intact := true
var result := ""
var failure := ""
var events: Array[Dictionary] = []

func _init(is_nightmare: bool = false) -> void:
	nightmare = is_nightmare

func start() -> void:
	active = true
	phase = 1
	elapsed = 0
	phase_deadline = 35
	acid_deadline = 10
	web_deadline = 15
	egg_deadline = INF
	add_deadline = INF
	egg_index = 0
	egg_phases = 0
	phase_score = 0
	eggs_intact = true
	result = ""
	failure = ""
	events.clear()
	_emit("phase")

func step(delta: float) -> void:
	if not active or not is_finite(delta) or delta <= 0:
		return
	var until := elapsed + delta
	while active:
		var next := minf(phase_deadline, minf(acid_deadline, minf(web_deadline, minf(egg_deadline, add_deadline))))
		if next > until:
			break
		elapsed = next
		# Phase boundaries take priority over an old phase's coincident callback.
		if phase_deadline == next:
			_transition()
		elif acid_deadline == next:
			_emit("acid")
			acid_deadline += 10
		elif web_deadline == next:
			_emit("web")
			web_deadline += 11
		elif egg_deadline == next:
			events.append({"type": "egg", "time": elapsed, "index": egg_index})
			egg_index += 1
			egg_deadline = elapsed + .75 if egg_index < 8 else INF
		else:
			_emit("adds")
			add_deadline += 6
	elapsed = until

func _transition() -> void:
	phase = phase % 3 + 1
	acid_deadline = INF
	web_deadline = INF
	egg_deadline = INF
	add_deadline = INF
	if phase == 1:
		phase_deadline = elapsed + 35
		acid_deadline = elapsed + 10
		web_deadline = elapsed + 11
	elif phase == 2:
		phase_deadline = elapsed + 35
		egg_index = 0
		egg_phases += 1
		phase_score += 1
		egg_deadline = elapsed + .75
		add_deadline = elapsed + 6
	else:
		phase_deadline = elapsed + 5
	_emit("phase")
	if phase == 3:
		_emit("hatch")
		_emit("return_web")

func egg_killed() -> void:
	if active:
		eggs_intact = false

func hatchling_killed() -> void:
	if active and nightmare:
		end_attempt("A protected hatchling was killed.")

func hatchling_left_arena() -> void:
	if active and nightmare:
		phase_score = -1

func boss_defeated() -> String:
	if not active:
		return result
	if nightmare and (not eggs_intact or phase_score <= 1):
		end_attempt("Ultra VX conditions were not met.")
	else:
		result = "uvx" if nightmare else ("vx" if eggs_intact else "normal")
		active = false
		events.clear()
	return result

func end_attempt(reason: String) -> void:
	active = false
	result = "failed"
	failure = reason
	events.clear()

func objective_text() -> String:
	if result == "failed":
		return "Attempt ended: " + failure
	if result != "":
		return "Practice result: " + result.to_upper()
	if nightmare:
		return "UVX · eggs %s · phase score %d / 2 · protect hatchlings" % ["intact" if eggs_intact else "broken", phase_score]
	return "VX eligible · preserve every egg" if eggs_intact else "VX lost · an egg was destroyed"

func _emit(kind: String) -> void:
	events.append({"type": kind, "time": elapsed, "phase": phase})

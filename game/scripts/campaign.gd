extends RefCounted
## Source contracts: docs/opening-quests-v8e.md. Geometry is a standalone adaptation.
const Progress = preload("res://scripts/progression.gd")
const AREAS := ["tol_calm", "vormur_forest", "vormur_temple", "prototype_camp"]
const AREA_NAMES := ["Tol'Calm", "Vormur Forest", "Vormur Temple", "Tol'Calm Cave approach"]
const QUESTS := ["elder", "temple", "portal", "mail"]
const TITLES := ["Village Elder", "Vormur Temple", "Restoring the Portal", "First Class Mail"]
const LEVELS := [1, 2, 2, 2]
const ENCOUNTERS := ["vormur_forest", "prototype_camp"]

static func fresh() -> Dictionary:
	return {"quests": {"elder": 0, "temple": 0, "portal": 0, "mail": 0},
		"defeated": {"vormur_forest": false, "prototype_camp": false}}

static func valid(data: Variant) -> bool:
	if not data is Dictionary or not data.get("quests") is Dictionary or not data.get("defeated") is Dictionary:
		return false
	if data.quests.size() != QUESTS.size() or data.defeated.size() != ENCOUNTERS.size():
		return false
	for id in QUESTS:
		if not Progress.whole(data.quests.get(id)) or data.quests[id] < 0 or data.quests[id] > 3:
			return false
	for id in ENCOUNTERS:
		if not data.defeated.get(id) is bool:
			return false
	var q: Dictionary = data.quests
	return q.elder != 2 and (q.temple == 0 or q.elder == 3) and ((q.portal == 0 and q.mail == 0) or q.temple > 0)

static func area_name(id: String) -> String:
	return AREA_NAMES[AREAS.find(id)] if id in AREAS else "Unknown"

static func enemy(id: String) -> String:
	return "gnoll" if id == "vormur_forest" else ("spider" if id == "prototype_camp" else "none")

static func objects(area: String) -> Array:
	match area:
		"tol_calm":
			return [
				["guard", "Royal Guard", Vector2(430, 250)],
				["elder", "Village Elder", Vector2(210, 190)],
				["portal_home", "Portal Master", Vector2(720, 245)],
				["wife", "Loric's Wife", Vector2(460, 500)],
				["forest", "To Vormur Forest", Vector2(1040, 520)],
				["cave", "To cave approach", Vector2(1040, 190)]]
		"vormur_forest":
			return [["home", "To Tol'Calm", Vector2(125, 530)],
				["temple", "To Vormur Temple", Vector2(1040, 530)]]
		"vormur_temple":
			return [["portal_temple", "Portal Master", Vector2(510, 250)],
				["loric", "Loric", Vector2(750, 460)],
				["arrival", "Temple entrance", Vector2(400, 480)],
				["forest", "To Vormur Forest", Vector2(1040, 530)]]
		_:
			return [["home", "To Tol'Calm", Vector2(125, 530)]]

static func options(data: Dictionary, object: String) -> Array:
	var q: Dictionary = data.campaign.quests
	match object:
		"guard":
			return [["accept_elder", "Accept: Village Elder"]] if q.elder == 0 else []
		"elder":
			if q.elder == 1:
				return [["claim_elder", "Speak with the Elder"]]
			return [["accept_temple", "Accept: Vormur Temple"]] if q.elder == 3 and q.temple == 0 else []
		"portal_home":
			var result := []
			if q.temple > 0 and q.portal == 0:
				result.append(["accept_portal", "Accept: Restoring the Portal"])
			if q.portal == 2:
				result.append(["claim_portal", "Report back and claim reward"])
			if q.portal >= 2:
				result.append(["travel_vormur_temple", "Use portal to Vormur Temple"])
			return result
		"wife":
			if q.temple > 0 and q.mail == 0:
				return [["accept_mail", "Accept: First Class Mail"]]
			return [["claim_mail", "Report back and claim reward"]] if q.mail == 2 else []
		"portal_temple":
			if q.portal == 1:
				return [["deliver_portal", "Deliver the Sealed Scroll"]]
			return [["travel_tol_calm", "Use portal to Tol'Calm"]] if q.portal >= 2 else []
		"loric":
			return [["deliver_mail", "Deliver the letter"]] if q.mail == 1 else []
		"arrival":
			return [["claim_temple", "Complete: Vormur Temple"]] if q.temple in [1, 2] else []
		"home":
			return [["travel_tol_calm", "Travel to Tol'Calm"]]
		"forest":
			return [["travel_vormur_forest", "Travel through Vormur Forest"]]
		"temple":
			return [["travel_vormur_temple", "Enter Vormur Temple"]]
		"cave":
			return [["travel_prototype_camp", "Travel to the cave approach"]]
	return []

static func description(data: Dictionary, object: String) -> String:
	match object:
		"guard": return "The Village Elder is on the hill to the northwest. Speak with him to begin your journey."
		"elder": return "Our people need help. Travel through Vormur Forest to the temple. Speak with the Portal Master and Loric's wife before you leave."
		"portal_home": return "Deliver my Sealed Scroll to the Vormur Portal Master, then return to me. The portal opens once the scroll arrives."
		"wife": return "Please take this letter to Loric at Vormur Temple, then come back with word from him."
		"portal_temple": return "The Sealed Scroll will restore the link to Tol'Calm. Report back to its Portal Master for your reward."
		"loric": return "Thank you for coming. If you have a letter for me, deliver it here and take word back to my wife."
		"arrival": return "You have reached Vormur Temple. This journey's reward requires level 2."
		"cave": return "A Spider roams the cave approach. The deeper cave and Broodmother's campaign encounter are still being built."
		_: return "Follow the road. Rest at a campfire to recover and repopulate this area's encounter."

static func reward(id: String, hero_level: int) -> Dictionary:
	var index := QUESTS.find(id)
	var quest_level: int = LEVELS[index]
	var factor := .4 if id in ["elder", "temple"] else 1.0
	var base_xp := int(quest_level * 2.5) + 35
	var base_gold := int((int(quest_level * 19.25) + 41) / 2.0)
	return {"xp": maxi(0, int(base_xp * factor * (1.0 + .18 * (quest_level - hero_level)) + .4999)),
		"gold": int(base_gold * factor + .4999)}

static func claim(data: Dictionary, id: String) -> Dictionary:
	var current: int = data.campaign.quests[id]
	if current != 2 and not (id == "elder" and current == 1):
		return {"ok": false, "error": "This quest is not ready to claim."}
	var level := Progress.level(int(data.progression.xp))
	if level < LEVELS[QUESTS.find(id)]:
		return {"ok": false, "error": "Reach level %d to claim this quest reward." % LEVELS[QUESTS.find(id)]}
	var earned := reward(id, level)
	earned.xp = mini(earned.xp, Progress.XP_FLOORS[-1] - int(data.progression.xp))
	data.progression.xp += earned.xp
	data.progression.gold = mini(Progress.MAX_GOLD, int(data.progression.gold) + earned.gold)
	data.campaign.quests[id] = 3
	return {"ok": true, "text": "%s · +%d XP · +%d gold" % [TITLES[QUESTS.find(id)], earned.xp, earned.gold]}

static func apply(data: Dictionary, action: String) -> Dictionary:
	var id := action.get_slice("_", 1)
	if not id in QUESTS:
		return {"ok": false, "error": "Unknown quest."}
	var q: Dictionary = data.campaign.quests
	if action.begins_with("accept_"):
		if q[id] != 0 or (id == "temple" and q.elder != 3) or (id in ["portal", "mail"] and q.temple == 0):
			return {"ok": false, "error": "This quest is not available."}
		q[id] = 1
		return {"ok": true, "text": "Quest accepted: " + TITLES[QUESTS.find(id)]}
	if action.begins_with("deliver_") and id in ["portal", "mail"] and q[id] == 1:
		q[id] = 2
		return {"ok": true, "text": "Delivered. Return to the sender for your reward."}
	if action == "claim_temple" and q.temple == 1:
		q.temple = 2
	if action.begins_with("claim_"):
		return claim(data, id)
	return {"ok": false, "error": "This quest action is not available."}

static func journal(data: Dictionary) -> String:
	var lines: Array[String] = []
	var objectives := ["Speak with the Village Elder in Tol'Calm.", "Reach Vormur Temple at level 2.",
		"Deliver the Sealed Scroll to the Vormur Portal Master.", "Deliver the letter to Loric at Vormur Temple."]
	for i in range(QUESTS.size()):
		var stage: int = data.campaign.quests[QUESTS[i]]
		if stage == 0:
			continue
		var objective: String = objectives[i]
		if stage == 3:
			objective = "Completed · reward claimed."
		elif stage == 2:
			objective = "Return to the Tol'Calm Portal Master." if i == 2 else ("Return to Loric's wife in Tol'Calm." if i == 3 else "Reach level 2 and visit the temple entrance.")
		lines.append("%s [level %d]\n%s" % [TITLES[i], LEVELS[i], objective])
	if lines.is_empty():
		return "Speak with the Royal Guard in Tol'Calm to begin."
	return "\n\n".join(lines)

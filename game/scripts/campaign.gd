extends RefCounted
## Source contracts: docs/opening-quests-v8e.md. Geometry is a standalone adaptation.
const Gathering = preload("res://scripts/gathering.gd")
const Progress = preload("res://scripts/progression.gd")
const AREAS := ["tol_calm", "vormur_forest", "vormur_temple", "prototype_camp", "forest_glade", "cave_nursery"]
const AREA_NAMES := ["Tol'Calm", "Vormur Forest", "Vormur Temple", "Tol'Calm Cave approach", "Vormur Forest glade", "Tol'Calm Cave nursery"]
const QUESTS := ["elder", "temple", "portal", "mail", "herbs", "proving", "eggs"]
const TITLES := ["Village Elder", "Vormur Temple", "Restoring the Portal", "First Class Mail", "Medicinal Purposes", "Proving Your Worth", "Eggtastic"]
const LEVELS := [1, 2, 2, 2, 3, 8, 6]
const ENCOUNTERS := ["vormur_forest", "prototype_camp", "forest_glade", "cave_nursery"]

static func fresh() -> Dictionary:
	return {"quests": {"elder": 0, "temple": 0, "portal": 0, "mail": 0, "herbs": 0, "proving": 0, "eggs": 0},
		"gathering": Gathering.fresh(), "encounters": fresh_encounters(),
		"defeated": {"vormur_forest": false, "prototype_camp": false, "forest_glade": false, "cave_nursery": false}}

# Standalone population: two separated Gnolls in the herb glade.
static func actor_ids(area: String) -> Array:
	return ["enemy_1", "enemy_2"] if area == "forest_glade" else (["enemy_1"] if area in ENCOUNTERS else [])

static func fresh_encounter(area: String, cycle: int = 0, cleared: bool = false) -> Dictionary:
	var actors := {}
	for id in actor_ids(area):
		actors[id] = cleared
	return {"cycle": cycle, "actors": actors}

static func fresh_encounters() -> Dictionary:
	var result := {}
	for area in ENCOUNTERS:
		result[area] = fresh_encounter(area)
	return result

static func cleared(record: Dictionary) -> bool:
	return record.actors.values().all(func(dead): return dead == true)

static func valid_encounters(data: Dictionary) -> bool:
	if not data.get("encounters") is Dictionary or data.encounters.size() != ENCOUNTERS.size():
		return false
	for area in ENCOUNTERS:
		var record: Variant = data.encounters.get(area)
		if not record is Dictionary or not Progress.whole(record.get("cycle")) or record.cycle < 0 or record.cycle > 2147483647:
			return false
		if not record.get("actors") is Dictionary or record.actors.size() != actor_ids(area).size():
			return false
		for id in actor_ids(area):
			if not record.actors.get(id) is bool:
				return false
		if data.defeated[area] != cleared(record):
			return false
	return true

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
	if not valid_encounters(data):
		return false
	var q: Dictionary = data.quests
	if not Gathering.valid(data.get("gathering"), q) or q.proving > 1 or (q.proving > 0 and q.portal < 2) or (q.eggs > 0 and q.proving == 0):
		return false
	return q.elder != 2 and (q.temple == 0 or q.elder == 3) and ((q.portal == 0 and q.mail == 0) or q.temple > 0)

static func area_name(id: String) -> String:
	return AREA_NAMES[AREAS.find(id)] if id in AREAS else "Unknown"

static func enemy(id: String) -> String:
	return "gnoll" if id in ["vormur_forest", "forest_glade"] else ("spider" if id in ["prototype_camp", "cave_nursery"] else "none")

static func objects(area: String) -> Array:
	match area:
		"tol_calm":
			return [
				["guard", "Royal Guard", Vector2(430, 250)],
				["merchant", "Tol'Calm outfitter", Vector2(580, 190)],
				["elder", "Village Elder", Vector2(210, 190)],
				["portal_home", "Portal Master", Vector2(720, 245)],
				["wife", "Loric's Wife", Vector2(460, 500)],
				["jarod", "Priest Jarod", Vector2(740, 500)],
				["forest", "To Vormur Forest", Vector2(1040, 520)],
				["cave", "To cave approach", Vector2(1040, 190)]]
		"vormur_forest":
			return [["glade", "To herb glade", Vector2(420, 190)], ["home", "To Tol'Calm", Vector2(125, 530)],
				["temple", "To Vormur Temple", Vector2(1040, 530)]]
		"vormur_temple":
			return [["thadious", "Priest Thadious", Vector2(760, 190)],
				["cleric", "Cleric", Vector2(230, 190)], ["portal_temple", "Portal Master", Vector2(510, 250)],
				["loric", "Loric", Vector2(750, 460)],
				["arrival", "Temple entrance", Vector2(400, 480)],
				["forest", "To Vormur Forest", Vector2(1040, 530)]]
		"forest_glade":
			return [["forest", "To Vormur Forest", Vector2(125, 530)]] + Gathering.objects(area)
		"cave_nursery":
			return [["cave", "To cave approach", Vector2(125, 530)]] + Gathering.objects(area)
		_:
			return [["nursery", "To cave nursery", Vector2(1040, 530)], ["home", "To Tol'Calm", Vector2(125, 530)]]

static func visible_objects(data: Dictionary) -> Array:
	return objects(data.location.area_id).filter(func(entry): return not entry[0].begins_with("pickup_") or Gathering.available(data, entry[0]))

static func options(data: Dictionary, object: String) -> Array:
	var q: Dictionary = data.campaign.quests
	if object.begins_with("pickup_"):
		return [[object, "Collect sample"]] if Gathering.available(data, object) else []
	match object:
		"thadious", "jarod":
			var id := "herbs" if object == "thadious" else "eggs"
			if q[id] == 0 and (id == "herbs" or q.proving > 0):
				return [["accept_" + id, "Accept: " + TITLES[QUESTS.find(id)]]]
			if q[id] == 1 and Gathering.held(data.campaign.gathering, id) > 0:
				return [["turnin_" + id, "Deliver carried samples"]]
			return [["claim_" + id, "Claim quest reward"]] if q[id] == 2 else []
		"cleric":
			return [["accept_proving", "Accept: Proving Your Worth"]] if q.portal >= 2 and q.proving == 0 else []
		"glade": return [["travel_forest_glade", "Enter the herb glade"]]
		"nursery": return [["travel_cave_nursery", "Enter the cave nursery"]] if q.proving > 0 else []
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
	if object.begins_with("pickup_"):
		return "Collect this sample for your active quest, then deliver it to the priest. Each location can be collected once."
	match object:
		"thadious": return "Bring me six herb samples from Vormur Forest. You can deliver them a few at a time. The reward requires level 3."
		"jarod": return "Once you accept the Cleric's cave mission, bring me five mutated eggs from Tol'Calm Cave. The reward requires level 6."
		"cleric": return "Restore the portal, then accept the mission to slay Broodmother. This grants access to the cave nursery and Priest Jarod's research. The boss encounter is still being built."
		"nursery": return "The Cleric at Vormur Temple grants cave access through Proving Your Worth. Mutated eggs lie deeper inside."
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
	if action.begins_with("pickup_") or action.begins_with("turnin_"):
		return Gathering.apply(data, action)
	var id := action.get_slice("_", 1)
	if not id in QUESTS:
		return {"ok": false, "error": "Unknown quest."}
	var q: Dictionary = data.campaign.quests
	if action.begins_with("accept_"):
		if q[id] != 0 or (id == "temple" and q.elder != 3) or (id in ["portal", "mail"] and q.temple == 0) or (id == "proving" and q.portal < 2) or (id == "eggs" and q.proving == 0):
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
		"Deliver the Sealed Scroll to the Vormur Portal Master.", "Deliver the letter to Loric at Vormur Temple.", "", "Slay Broodmother. Campaign boss entry is still being built.", ""]
	for i in range(QUESTS.size()):
		var stage: int = data.campaign.quests[QUESTS[i]]
		if stage == 0:
			continue
		var objective: String = objectives[i]
		if QUESTS[i] in Gathering.IDS:
			var id: String = QUESTS[i]
			objective = "%d / %d delivered · %d carried. Return to %s." % [data.campaign.gathering[id].delivered, Gathering.COUNTS[Gathering.IDS.find(id)], Gathering.held(data.campaign.gathering, id), "Priest Thadious" if id == "herbs" else "Priest Jarod"]
		if stage == 3:
			objective = "Completed · reward claimed."
		elif stage == 2 and not QUESTS[i] in Gathering.IDS:
			objective = "Return to the Tol'Calm Portal Master." if i == 2 else ("Return to Loric's wife in Tol'Calm." if i == 3 else "Reach level 2 and visit the temple entrance.")
		lines.append("%s [level %d]\n%s" % [TITLES[i], LEVELS[i], objective])
	if lines.is_empty():
		return "Speak with the Royal Guard in Tol'Calm to begin."
	return "\n\n".join(lines)

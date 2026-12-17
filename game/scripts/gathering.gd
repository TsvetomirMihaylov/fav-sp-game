extends RefCounted
## Finite quest pickups: picked locations never respawn on rest or travel.
const Progress = preload("res://scripts/progression.gd")
const IDS := ["herbs", "eggs"]
const COUNTS := [6, 5]
static func fresh() -> Dictionary:
	return {"herbs": {"picked": [false, false, false, false, false, false], "delivered": 0},
		"eggs": {"picked": [false, false, false, false, false], "delivered": 0}}
static func held(data: Dictionary, id: String) -> int:
	return data[id].picked.count(true) - int(data[id].delivered)
static func valid(data: Variant, quests: Dictionary) -> bool:
	if not data is Dictionary or data.size() != 2:
		return false
	for i in range(2):
		var id: String = IDS[i]
		if not data.get(id) is Dictionary:
			return false
		var entry: Dictionary = data[id]
		if not entry.get("picked") is Array or entry.picked.size() != COUNTS[i]:
			return false
		for flag in entry.picked:
			if not flag is bool:
				return false
		if not Progress.whole(entry.get("delivered")) or entry.delivered < 0 or entry.delivered > entry.picked.count(true):
			return false
		if quests[id] == 0 and entry.picked.count(true) > 0:
			return false
		if (quests[id] >= 2) != (entry.delivered == COUNTS[i]):
			return false
	return true
static func objects(area: String) -> Array:
	var id := "herbs" if area == "forest_glade" else "eggs"
	if not area in ["forest_glade", "cave_nursery"]:
		return []
	var result := []
	var points := [Vector2(350, 220), Vector2(560, 480), Vector2(720, 190), Vector2(1000, 490), Vector2(1040, 220), Vector2(350, 510)]
	for i in range(COUNTS[IDS.find(id)]):
		result.append(["pickup_%s_%d" % [id, i], "%s %d" % ["Herb sample" if id == "herbs" else "Mutated egg", i + 1], points[i]])
	return result
static func available(data: Dictionary, object: String) -> bool:
	var id := object.get_slice("_", 1)
	var index := int(object.get_slice("_", 2))
	return id in IDS and index >= 0 and index < COUNTS[IDS.find(id)] and data.campaign.quests[id] == 1 and not data.campaign.gathering[id].picked[index]
static func apply(data: Dictionary, action: String) -> Dictionary:
	var id := action.get_slice("_", 1)
	if action.begins_with("pickup_") and available(data, action):
		data.campaign.gathering[id].picked[int(action.get_slice("_", 2))] = true
		return {"ok": true, "text": "Collected · %d carried. Return to %s." % [held(data.campaign.gathering, id), "Priest Thadious" if id == "herbs" else "Priest Jarod"]}
	if action.begins_with("turnin_") and id in IDS and data.campaign.quests[id] == 1:
		var count := held(data.campaign.gathering, id)
		if count > 0:
			data.campaign.gathering[id].delivered += count
			if data.campaign.gathering[id].delivered == COUNTS[IDS.find(id)]:
				data.campaign.quests[id] = 2
			return {"ok": true, "text": "Delivered %d · Total %d / %d" % [count, data.campaign.gathering[id].delivered, COUNTS[IDS.find(id)]]}
	return {"ok": false, "error": "There is nothing to collect or deliver."}

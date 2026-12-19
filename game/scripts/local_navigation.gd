extends RefCounted
## Shortest visible route around actor circles inside the current rectangular area.
## Rebuilt from live positions; dead actors disappear immediately from blockers.
const BOUNDS := Rect2(80, 160, 1040, 440)
const CLEARANCE := 40.0
const WAYPOINT_RADIUS := 44.0
const SAMPLES := 12

static func inside(point: Vector2) -> bool:
	return BOUNDS.has_point(point)

static func visible(a: Vector2, b: Vector2, blockers: Array[Vector2]) -> bool:
	var travel := b - a
	var length_squared := travel.length_squared()
	for center in blockers:
		var offset := a - center
		# An overlapping start may move outward, never deeper through the blocker.
		if offset.length_squared() < CLEARANCE * CLEARANCE - .01:
			if offset.dot(travel) < 0:
				return false
			continue
		var t := 0.0 if length_squared == 0 else clampf((center - a).dot(travel) / length_squared, 0, 1)
		if (a + travel * t).distance_squared_to(center) < CLEARANCE * CLEARANCE - .01:
			return false
	return true

static func route(start: Vector2, destination: Vector2, blockers: Array[Vector2]) -> Array[Vector2]:
	if not inside(start) or not inside(destination):
		return []
	if visible(start, destination, blockers):
		return [destination]
	# A blocked endpoint is unreachable; never choose a path through its actor.
	if not visible(destination, destination, blockers):
		return []
	for center in blockers:
		if destination.distance_to(center) < CLEARANCE:
			return []
	var points: Array[Vector2] = [start, destination]
	for center in blockers:
		for i in range(SAMPLES):
			var point := center + Vector2.from_angle(TAU * i / SAMPLES) * WAYPOINT_RADIUS
			if not inside(point):
				continue
			var clear := true
			for other in blockers:
				if point.distance_to(other) < CLEARANCE:
					clear = false
					break
			if clear:
				points.append(point)
	var distances: Array[float] = []
	var previous: Array[int] = []
	var visited: Array[bool] = []
	for point in points:
		distances.append(INF)
		previous.append(-1)
		visited.append(false)
	distances[0] = 0
	for iteration in range(points.size()):
		var current := -1
		for i in range(points.size()):
			if not visited[i] and (current == -1 or distances[i] < distances[current]):
				current = i
		if current == -1 or is_inf(distances[current]):
			return []
		if current == 1:
			var result: Array[Vector2] = []
			while current != 0:
				result.push_front(points[current])
				current = previous[current]
			return result
		visited[current] = true
		for i in range(points.size()):
			if visited[i] or not visible(points[current], points[i], blockers):
				continue
			var cost := distances[current] + points[current].distance_to(points[i])
			if cost < distances[i]:
				distances[i] = cost
				previous[i] = current
	return []

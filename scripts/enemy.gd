class_name Enemy

const MAX_UNITS := 10

static func is_boss(level: int) -> bool:
	return level % 5 == 0

static func budget(level: int) -> int:
	var earned := 300
	for i in range(1, level):
		earned += 100 + 20 * i
	var power := minf(0.65 + 0.02 * level, 0.95)
	if is_boss(level):
		power *= 1.1
	return roundi(earned * power / 100.0)

static func team(level: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = level * 7919
	var coins := budget(level)
	var size := mini(coins, mini(2 + floori(level / 3.0), MAX_UNITS))
	var units := []
	for i in size:
		units.append({"kind": MergeRules.BASICS[rng.randi() % 4], "tier": 1})
	var spare := coins - size
	while not units.is_empty():
		var low: Dictionary = units[0]
		for u in units:
			if u.tier < low.tier:
				low = u
		var cost: int = 1 << (low.tier - 1)
		if cost > spare:
			break
		spare -= cost
		low.tier += 1
	return units

static func placement(level: int, size: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = level * 7919 + 13
	var rows := [0, 1, 2, 3]
	var out := []
	for i in size:
		if i % 4 == 0:
			for k in range(3, 0, -1):
				var j := rng.randi_range(0, k)
				var t: int = rows[k]
				rows[k] = rows[j]
				rows[j] = t
		out.append({"col": floori(i / 4.0), "row": rows[i % 4]})
	return out

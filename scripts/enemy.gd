class_name Enemy

const MAX_UNITS := 10
const EXPECTED_WIN := 0.75
const COL_WEIGHTS := [0.4, 0.3, 0.2, 0.1]
const ROW_WEIGHTS := [0.15, 0.35, 0.35, 0.15]

static func is_boss(level: int) -> bool:
	return level % 5 == 0

static func base_reward(level: int) -> int:
	return 100 + 20 * level

static func budget(level: int) -> int:
	var earned := 300
	for i in range(1, level):
		earned += roundi(base_reward(i) * EXPECTED_WIN)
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
	var used := {}
	var out := []
	for i in size:
		var col := 0
		var row := 0
		while true:
			col = _weighted(rng, COL_WEIGHTS)
			row = _weighted(rng, ROW_WEIGHTS)
			if not used.has("%d:%d" % [col, row]):
				break
		used["%d:%d" % [col, row]] = true
		out.append({"col": col, "row": row})
	return out

static func _weighted(rng: RandomNumberGenerator, weights: Array) -> int:
	var r := rng.randf()
	var acc := 0.0
	for i in weights.size():
		acc += weights[i]
		if r < acc:
			return i
	return weights.size() - 1

class_name Combat

const BEATS := {"tide": "ember", "ember": "gale", "gale": "stone", "stone": "tide"}
const STRONG := 1.4
const WEAK := 0.75
const ARMOR := 0.8

static func counter(attacker: Array, defender: Array) -> float:
	if defender.size() > 1:
		return 1.0
	var d: String = defender[0]
	var best := 0.0
	for e in attacker:
		var m := 1.0
		if BEATS[e] == d:
			m = STRONG
		elif BEATS[d] == e:
			m = WEAK
		best = maxf(best, m)
	return best

static func pick_target(me, foes: Array):
	var best = null
	var best_score := INF
	for f in foes:
		if f.hp <= 0:
			continue
		var score: float = f.hp if "gale" in me.elements else f.col * 10 + absi(f.row - me.row)
		if score < best_score:
			best = f
			best_score = score
	return best

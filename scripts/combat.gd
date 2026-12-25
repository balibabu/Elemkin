class_name Combat

const BEATS := {"tide": "ember", "ember": "gale", "gale": "stone", "stone": "tide"}
const STRONG := 1.4
const WEAK := 0.75
const ARMOR := 0.8
const HIT_RADIUS := 58.0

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

static func pick_target(me: Dictionary, foes: Array) -> Dictionary:
	var best := {}
	var best_score := INF
	for f in foes:
		if f.hp <= 0.0:
			continue
		var score: float = f.hp if "gale" in me.elements else (me.pos as Vector2).distance_to(f.pos)
		if score < best_score:
			best = f
			best_score = score
	return best

static func first_contact(from: Vector2, to: Vector2, bodies: Array) -> Dictionary:
	var best := {}
	var best_t := INF
	var dir := to - from
	for b in bodies:
		var t := segment_circle(from, dir, b.pos, HIT_RADIUS)
		if t < best_t:
			best_t = t
			best = b
	return best

static func segment_circle(from: Vector2, dir: Vector2, center: Vector2, radius: float) -> float:
	var m := from - center
	var a := dir.dot(dir)
	var c := m.dot(m) - radius * radius
	if c <= 0.0:
		return 0.0
	if a <= 0.0:
		return INF
	var b := 2.0 * m.dot(dir)
	var disc := b * b - 4.0 * a * c
	if disc < 0.0:
		return INF
	var t := (-b - sqrt(disc)) / (2.0 * a)
	return t if t >= 0.0 and t <= 1.0 else INF

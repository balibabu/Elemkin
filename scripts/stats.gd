class_name Stats

const TIER_MULT := 2.25
const PURE_BONUS := 1.25
const ATK_MULT := 2.0

const BASE := {
	"tide": {"hp": 100.0, "atk": 10.0, "spd": 1.2},
	"ember": {"hp": 80.0, "atk": 12.0, "spd": 1.2},
	"stone": {"hp": 160.0, "atk": 8.0, "spd": 1.5},
	"gale": {"hp": 70.0, "atk": 8.0, "spd": 0.7},
}

const ELEMENTS := {
	"tide": ["tide"], "ember": ["ember"], "stone": ["stone"], "gale": ["gale"],
	"steam": ["tide", "ember"], "bloom": ["tide", "stone"], "frost": ["tide", "gale"],
	"magma": ["ember", "stone"], "storm": ["ember", "gale"], "dust": ["stone", "gale"],
	"mirage": ["tide", "ember", "stone", "gale"],
	"gaia": ["stone", "tide", "ember", "gale"],
	"nova": ["ember", "tide", "stone", "gale"],
}

const NAMES := {
	"tide": "Axolotl", "ember": "Fox", "stone": "Turtle", "gale": "Bird",
	"steam": "Steam", "bloom": "Bloom", "frost": "Frost", "magma": "Magma",
	"storm": "Storm", "dust": "Dust", "mirage": "Mirage", "gaia": "Gaia", "nova": "Nova",
}

static func elements(kind: String) -> Array:
	return ELEMENTS[kind]

static func has(kind: String, element: String) -> bool:
	return element in ELEMENTS[kind]

static func display(kind: String) -> String:
	return NAMES[kind]

static func base(kind: String) -> Dictionary:
	var hp := 0.0
	var atk := 0.0
	var spd := 0.0
	for e in ELEMENTS[kind]:
		var b: Dictionary = BASE[e]
		hp += b.hp
		atk += b.atk
		spd += b.spd
	var n := float(ELEMENTS[kind].size())
	return {"hp": hp / n, "atk": atk / n, "spd": spd / n}

static func stats(kind: String, tier: int) -> Dictionary:
	var b := base(kind)
	var m := pow(TIER_MULT, tier - 1)
	if MergeRules.BASICS.has(kind) and tier >= 3:
		m *= PURE_BONUS
	return {"hp": roundf(b.hp * m), "atk": b.atk * pow(ATK_MULT, tier - 1), "spd": b.spd}

static func attack(u: Dictionary) -> float:
	return float(u.atk) if u.has("atk") else float(stats(u.kind, int(u.tier)).atk)

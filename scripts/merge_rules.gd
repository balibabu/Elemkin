class_name MergeRules

const BASICS := ["tide", "ember", "stone", "gale"]
const RECIPES := {
	"ember+tide": "steam", "stone+tide": "bloom", "gale+tide": "frost",
	"ember+stone": "magma", "ember+gale": "storm", "gale+stone": "dust",
	"dust+steam": "mirage", "bloom+storm": "gaia", "frost+magma": "nova",
}

static func merge(a: Dictionary, b: Dictionary) -> Dictionary:
	if a.tier != b.tier:
		return {}
	var atk := Stats.attack(a) + Stats.attack(b)
	var hp := Stats.health(a) + Stats.health(b)
	if a.kind == b.kind:
		return {"kind": a.kind, "tier": a.tier + 1, "atk": atk, "hp": hp}
	var pair := [a.kind, b.kind]
	pair.sort()
	var key := "+".join(PackedStringArray(pair))
	var needed := 2 if a.kind in BASICS else 3
	if RECIPES.has(key) and a.tier == needed:
		return {"kind": RECIPES[key], "tier": a.tier + 1, "atk": atk, "hp": hp}
	return {}

static func recipe_lines() -> Array[String]:
	var out: Array[String] = []
	for key in RECIPES:
		var parts: PackedStringArray = key.split("+")
		var a: String = parts[0]
		var b: String = parts[1]
		var tier := 2 if BASICS.has(a) else 3
		out.append("%s = %s %d + %s %d" % [Stats.display(RECIPES[key]), Stats.display(a), tier, Stats.display(b), tier])
	return out

class_name Sprites

const CELL := 256
const ICON_CELL := 128
const ANIMS := {"idle": [0, 1, 0, 2], "attack": [3, 4], "hurt": [5]}
const BASE_ROWS := {"tide": 0, "ember": 3, "stone": 6, "gale": 9}
const FUSIONS := ["steam", "bloom", "frost", "magma", "storm", "dust", "mirage", "gaia", "nova"]
const ICONS := {"tide": 0, "ember": 1, "stone": 2, "gale": 3, "coin": 4, "heart": 5, "attack": 6, "egg": 7, "star": 8, "tile": 9}

static func sheet(kind: String) -> Texture2D:
	if BASE_ROWS.has(kind):
		return load("res://art/elemkin_base.png")
	return load("res://art/elemkin_fusions.png")

static func row(kind: String, tier: int) -> int:
	if BASE_ROWS.has(kind):
		return BASE_ROWS[kind] + mini(tier, 3) - 1
	return FUSIONS.find(kind)

static func cell(tex: Texture2D, col: int, r: int) -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(col * CELL, r * CELL, CELL, CELL)
	return at

static func frames(kind: String, tier: int) -> SpriteFrames:
	var tex := sheet(kind)
	var r := row(kind, tier)
	var sf := SpriteFrames.new()
	for anim in ANIMS:
		sf.add_animation(anim)
		sf.set_animation_speed(anim, 6.0)
		sf.set_animation_loop(anim, anim == "idle")
		for col in ANIMS[anim]:
			sf.add_frame(anim, cell(tex, col, r))
	return sf

static func face(kind: String, tier: int) -> Texture2D:
	return cell(sheet(kind), 0, row(kind, tier))

static func icon(name: String) -> Texture2D:
	var at := AtlasTexture.new()
	at.atlas = load("res://art/elemkin_icons.png")
	at.region = Rect2(ICONS[name] * ICON_CELL, 0, ICON_CELL, ICON_CELL)
	return at

static func shot(kind: String) -> Texture2D:
	return icon(Stats.elements(kind)[0])

static func add_stars(parent: Node2D, tier: int) -> void:
	var n := Stats.stars(tier)
	for k in n:
		var s := Sprite2D.new()
		s.texture = icon("star")
		s.scale = Vector2(0.2, 0.2)
		s.position = Vector2((k - (n - 1) * 0.5) * 34.0, 80.0)
		parent.add_child(s)

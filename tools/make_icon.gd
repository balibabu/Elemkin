extends SceneTree

const OUT := "res://art/"
const SIZE := 1024
const CELL := 256
const FULL := Rect2i(0, 0, CELL, CELL)
const ROWS := {"tide": 2, "ember": 5, "stone": 8, "gale": 11}
const BADGE_SVG := "<svg xmlns='http://www.w3.org/2000/svg' width='256' height='256' viewBox='0 0 256 256'>
<circle cx='128' cy='128' r='118' fill='#241b3a' stroke='#ffd23f' stroke-width='12'/>
<polygon points='44,74 74,74 90,138 106,74 136,74 112,186 68,186' fill='#241b3a' stroke='#241b3a' stroke-width='16' stroke-linejoin='round'/>
<path d='M230 96 C224 72 174 66 168 90 C162 112 200 112 214 128 C230 148 208 190 164 176 C150 171 142 162 138 150' fill='none' stroke='#241b3a' stroke-width='44' stroke-linecap='round'/>
<polygon points='44,74 74,74 90,138 106,74 136,74 112,186 68,186' fill='#ffd23f'/>
<path d='M230 96 C224 72 174 66 168 90 C162 112 200 112 214 128 C230 148 208 190 164 176 C150 171 142 162 138 150' fill='none' stroke='#ffd23f' stroke-width='28' stroke-linecap='round'/>
</svg>"

var base: Image
var badge: Image

func _initialize() -> void:
	base = Image.load_from_file(ProjectSettings.globalize_path("res://art/elemkin_base.png"))
	badge = Image.new()
	badge.load_svg_from_buffer(BADGE_SVG.to_utf8_buffer(), 1.3)
	var forest := _forest()
	var full := _scene(forest, 2.0, 290, 734, 610, 512, 1.0)
	full.save_png(ProjectSettings.globalize_path(OUT + "icon_1024.png"))
	var rounded := _round(full, 220)
	rounded.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	rounded.save_png(ProjectSettings.globalize_path(OUT + "icon_192.png"))
	var clear := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var front := _scene(clear, 1.2, 365, 659, 600, 512, 0.55)
	front.resize(432, 432, Image.INTERPOLATE_LANCZOS)
	front.save_png(ProjectSettings.globalize_path(OUT + "icon_fg_432.png"))
	forest.resize(432, 432, Image.INTERPOLATE_LANCZOS)
	forest.save_png(ProjectSettings.globalize_path(OUT + "icon_bg_432.png"))
	quit()

func _forest() -> Image:
	var bg := Image.load_from_file(ProjectSettings.globalize_path("res://art/background_meadow.png"))
	var canvas := bg.get_region(Rect2i(420, 0, 1080, 1080))
	canvas.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	canvas.convert(Image.FORMAT_RGBA8)
	var c := Vector2(SIZE, SIZE) / 2.0
	for y in SIZE:
		for x in SIZE:
			var d := (Vector2(x, y) - c).length() / (SIZE * 0.72)
			var f := 1.0 - 0.3 * smoothstep(0.5, 1.0, d)
			var col := canvas.get_pixel(x, y)
			col.r *= f
			col.g *= f
			col.b *= f
			canvas.set_pixel(x, y, col)
	return canvas

func _scene(canvas: Image, s: float, lx: int, rx: int, cy: int, by: int, bs: float) -> Image:
	var img: Image = canvas.duplicate()
	var cast := [["tide", lx, false], ["ember", rx, true]]
	for c in cast:
		_shadow(img, _face(c[0]), c[1], cy, s)
	for c in cast:
		var sprite := _scaled(_face(c[0]), s)
		if c[2]:
			sprite.flip_x()
		_stamp(img, sprite, c[1], cy)
	if bs > 0.0:
		_stamp(img, _scaled(badge, bs), 512, by)
	return img

func _face(kind: String) -> Image:
	return base.get_region(Rect2i(FULL.position + Vector2i(0, ROWS[kind] * CELL), FULL.size))

func _round(img: Image, r: int) -> Image:
	var out := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	for y in SIZE:
		for x in SIZE:
			var col := img.get_pixel(x, y)
			if not _inside(x, y, r):
				col.a = 0.0
			out.set_pixel(x, y, col)
	return out

func _inside(x: int, y: int, r: int) -> bool:
	var cx := clampf(x, r, SIZE - r)
	var cy := clampf(y, r, SIZE - r)
	return Vector2(x - cx, y - cy).length() <= r

func _scaled(cell: Image, s: float) -> Image:
	var img := cell.duplicate()
	img.resize(int(cell.get_width() * s), int(cell.get_height() * s), Image.INTERPOLATE_LANCZOS)
	return img

func _stamp(canvas: Image, img: Image, cx: int, cy: int) -> void:
	canvas.blend_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i(cx - img.get_width() / 2, cy - img.get_height() / 2))

func _shadow(canvas: Image, cell: Image, cx: int, cy: int, s: float) -> void:
	var img := _scaled(cell, s)
	for y in img.get_height():
		for x in img.get_width():
			var col := img.get_pixel(x, y)
			if col.a > 0.0:
				img.set_pixel(x, y, Color(0.05, 0.03, 0.1, col.a * 0.35))
	_stamp(canvas, img, cx + 6, cy + 16)

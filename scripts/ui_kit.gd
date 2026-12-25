class_name UiKit

const INK := Color("241b3a")
const PANEL := Color(0.16, 0.13, 0.28, 0.94)
const ACCENT := Color("ffd23f")
const GOOD := Color("5fd39a")
const BAD := Color("e8523f")
const SKY := Color("4fa3e3")
const AMBER := Color("f6a623")
const SLATE := Color("6e6a85")
const RIM := 10

static func flat(bg: Color, radius := 14, margin := 14, border := Color.TRANSPARENT, border_w := 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = margin
	sb.content_margin_right = margin
	sb.content_margin_top = margin * 0.6
	sb.content_margin_bottom = margin * 0.6
	if border_w > 0:
		sb.border_color = border
		sb.set_border_width_all(border_w)
	return sb

static func button(text: String, font := 30, bg := PANEL, fg := Color.WHITE) -> Button:
	var b := Button.new()
	b.text = text
	style_button(b, font, bg, fg)
	return b

static func style_button(b: Button, font := 30, bg := PANEL, fg := Color.WHITE) -> Button:
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("normal", flat(bg))
	b.add_theme_stylebox_override("hover", flat(bg.lightened(0.12)))
	b.add_theme_stylebox_override("pressed", flat(bg.darkened(0.2)))
	b.add_theme_stylebox_override("disabled", flat(Color(bg, 0.45)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", font)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", ACCENT if fg == INK else fg.lightened(0.3))
	b.add_theme_color_override("font_disabled_color", Color(fg, 0.45))
	return b

static func candy(bg: Color, rim := RIM) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(24)
	sb.border_color = bg.darkened(0.45)
	sb.border_width_bottom = rim
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10 + rim
	sb.shadow_color = Color(0.05, 0.03, 0.12, 0.4)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 6)
	return sb

static func paint_candy(b: Button, bg: Color, fg := Color.WHITE) -> void:
	b.add_theme_stylebox_override("normal", candy(bg))
	b.add_theme_stylebox_override("hover", candy(bg.lightened(0.1)))
	b.add_theme_stylebox_override("pressed", candy(bg.darkened(0.12), 2))
	b.add_theme_stylebox_override("disabled", candy(Color(bg, 0.5)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(state, fg)
	b.add_theme_color_override("font_outline_color", bg.darkened(0.6))
	b.add_theme_constant_override("outline_size", 0 if fg == INK else 6)

static func candy_button(text: String, bg: Color, size: Vector2, font := 32, fg := Color.WHITE) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", font)
	paint_candy(b, bg, fg)
	return b

static func label(text: String, font := 30, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", 6)
	return l

static func icon_rect(tex: Texture2D, size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.custom_minimum_size = size
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

static func spacer(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

class_name HelpPages

const CARD := Color(0.27, 0.22, 0.44, 0.96)
const TITLES := ["HOW TO PLAY", "COUNTER WHEEL", "RECIPES", "CREATURES", "REWARDS"]

static func build(i: int) -> Control:
	var page := Control.new()
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	match i:
		0:
			basics(page)
		1:
			counter(page)
		2:
			recipes(page)
		3:
			creatures(page)
		4:
			rewards(page)
	return page

static func basics(page: Control) -> void:
	var v := _fill(page)
	v.add_child(_cap("Buy  ·  Merge  ·  Fight"))
	var row := _row()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(row)
	row.add_child(_card(Vector2(280, 640), [
		_title("1  BUY", UiKit.GOOD), _art([_face("tide", 1, 170)]), _art([_icon("coin", 44), UiKit.label("100", 36, UiKit.ACCENT)]), _cap("Tap the shop"),
	]))
	row.add_child(_card(Vector2(280, 640), [
		_title("2  MERGE", UiKit.SKY), _art([_face("tide", 1, 120), UiKit.label("+", 52, UiKit.ACCENT), _face("tide", 1, 120)]), UiKit.label("=", 44, UiKit.ACCENT), _art([_face("tide", 2, 150)]), _cap("Drag one onto another"),
	]))
	row.add_child(_card(Vector2(280, 640), [
		_title("3  FIGHT", UiKit.AMBER), _pill("FIGHT"), _art([_icon("attack", 120)]), _cap("Your team fights on its own"),
	]))
	row.add_child(_card(Vector2(280, 640), [
		_title("4  SELL", UiKit.BAD), _art([_face("ember", 1, 130), UiKit.label(">", 52, UiKit.ACCENT), _icon("coin", 70)]), _cap("Drag here for half value"),
	]))

static func counter(page: Control) -> void:
	var v := _fill(page)
	v.add_child(_cap("Each one beats the next"))
	var wheel := Control.new()
	wheel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wheel.custom_minimum_size = Vector2(1184, 600)
	wheel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(wheel)
	var c := Vector2(592, 320)
	var order := ["tide", "ember", "gale", "stone"]
	var dirs := [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]
	for i in 4:
		var pos: Vector2 = c + dirs[i] * 215.0
		var f := _face(order[i], 1, 170)
		f.position = pos - Vector2(85, 85)
		wheel.add_child(f)
		var to: Vector2 = c + dirs[(i + 1) % 4] * 215.0
		var arrow := UiKit.label(">", 72, UiKit.ACCENT)
		arrow.size = Vector2(60, 60)
		arrow.pivot_offset = Vector2(30, 30)
		arrow.position = (pos + to) / 2.0 - Vector2(30, 30)
		arrow.rotation = (to - pos).angle()
		wheel.add_child(arrow)
	v.add_child(_row([_icon("attack", 40), UiKit.label("x1.4 strong", 30, UiKit.GOOD), _spacer(40), _icon("heart", 40), UiKit.label("x0.75 weak", 30, UiKit.BAD)]))
	v.add_child(_cap("Fusions have no weakness"))

static func recipes(page: Control) -> void:
	var v := _fill(page)
	var same := _card(Vector2(1184, 120), [_row([
		_cap("Same + same"), _face("tide", 1, 90), UiKit.label("+", 40, UiKit.ACCENT), _face("tide", 1, 90), UiKit.label("=", 40, UiKit.ACCENT), _face("tide", 2, 100), _cap("= next tier"),
	])])
	v.add_child(same)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 14)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(grid)
	for key in MergeRules.RECIPES:
		var parts: PackedStringArray = key.split("+")
		var tier := 2 if MergeRules.BASICS.has(parts[0]) else 3
		var result: String = MergeRules.RECIPES[key]
		grid.add_child(_card(Vector2(380, 190), [
			_row([_face(result, tier + 1, 100), _title(Stats.display(result), UiKit.ACCENT)]),
			_row([_face(parts[0], tier, 70), UiKit.label("+", 32, UiKit.ACCENT), _face(parts[1], tier, 70)]),
		]))

static func creatures(page: Control) -> void:
	var v := _fill(page)
	var row := _row()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(row)
	row.add_child(_card(Vector2(520, 720), [
		_row([_face("ember", 2, 220), _vbox([_title("Fox", Color.WHITE), _row([_icon("attack", 44), UiKit.label("24", 36)]), _row([_icon("heart", 44), UiKit.label("160", 36, UiKit.BAD)])])]),
		_cap("Attack adds up on merge"),
		_row([_icon("attack", 40), UiKit.label("10", 34), UiKit.label("+", 34, UiKit.ACCENT), _icon("attack", 40), UiKit.label("15", 34), UiKit.label("=", 34, UiKit.ACCENT), _icon("attack", 40), UiKit.label("25", 34, UiKit.GOOD)]),
	]))
	var list := _vbox()
	list.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(list)
	list.add_child(_card(Vector2(620, 200), [_row([_face("ember", 1, 120), _vbox([_title("Ember", UiKit.AMBER), _cap("Burns the target")])])]))
	list.add_child(_card(Vector2(620, 200), [_row([_face("stone", 1, 120), _vbox([_title("Stone", UiKit.GOOD), _cap("Takes 20% less damage")])])]))
	list.add_child(_card(Vector2(620, 200), [_row([_face("gale", 1, 120), _vbox([_title("Gale", UiKit.SKY), _cap("Hits the weakest enemy")])])]))

static func rewards(page: Control) -> void:
	var v := _fill(page)
	v.add_child(_cap("Win or lose, you always earn coins"))
	var row := _row()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(row)
	row.add_child(_card(Vector2(360, 600), [_title("WIN", UiKit.GOOD), _art([_icon("coin", 150)]), _cap("70 to 100%"), _cap("More survivors, more coins")]))
	row.add_child(_card(Vector2(360, 600), [_title("LOSS", UiKit.BAD), _art([_icon("coin", 150)]), _cap("10 to 50%"), _cap("Fewer enemies left, more coins")]))
	row.add_child(_card(Vector2(360, 600), [_title("EGG", UiKit.ACCENT), _art([_icon("egg", 150)]), _cap("3 wins in a row"), _cap("Hatch a free creature")]))

static func _fill(page: Control) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 14)
	page.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return v

static func _row(items: Array = []) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	for it in items:
		h.add_child(it)
	return h

static func _vbox(items: Array = []) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 8)
	for it in items:
		v.add_child(it)
	return v

static func _card(size: Vector2, items: Array) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = size
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UiKit.flat(CARD, 22, 16, Color(1, 1, 1, 0.12), 2))
	p.add_child(_vbox(items))
	return p

static func _art(items: Array) -> HBoxContainer:
	var h := _row(items)
	h.custom_minimum_size = Vector2(0, 150)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	return h

static func _spacer(w: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, 0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func _title(text: String, color: Color) -> Label:
	var l := UiKit.label(text, 32, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

static func _cap(text: String) -> Label:
	var l := UiKit.label(text, 28)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

static func _icon(name: String, px: float) -> TextureRect:
	return UiKit.icon_rect(Sprites.icon(name), Vector2(px, px))

static func _face(kind: String, tier: int, px: float) -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(px, px)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := UiKit.icon_rect(Sprites.face(kind, tier), Vector2(px, px))
	box.add_child(t)
	var l := UiKit.label(str(tier), 26, UiKit.ACCENT)
	l.position = Vector2(px - 40, -6)
	l.size = Vector2(40, 36)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(l)
	return box

static func _pill(text: String) -> Label:
	var l := UiKit.label(text, 36, UiKit.INK)
	l.add_theme_stylebox_override("normal", UiKit.candy(UiKit.ACCENT))
	l.custom_minimum_size = Vector2(260, 84)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l

class_name ShopPanel
extends PanelContainer

signal buy(kind: String, tier: int)

const FULL_TIP := "Drag a creature onto another to merge.\nDrag one onto SELL for half its value."
const NO_ROOM_TIP := "Field full! Merge creatures, or drag one onto SELL, to make room."
const ONE_CELL_TIP := "Only one free cell. Merging needs two of a kind,\nso sell a creature if you get stuck."

var buttons := {}
var tier2_header: Label
var tier2_grid: GridContainer
var tip: Label
var sell_zone: PanelContainer
var sell_label: Label

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", UiKit.flat(UiKit.PANEL, 20))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 12)
	add_child(v)
	var title := UiKit.label("SHOP", 36, UiKit.ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var g1 := _grid()
	for kind in MergeRules.BASICS:
		g1.add_child(_buy_button(kind, 1))
	v.add_child(g1)
	tier2_header = UiKit.label("TIER 2", 30, UiKit.ACCENT)
	tier2_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tier2_header)
	tier2_grid = _grid()
	for kind in MergeRules.BASICS:
		tier2_grid.add_child(_buy_button(kind, 2))
	v.add_child(tier2_grid)
	tip = UiKit.label(FULL_TIP, 24, Color(1, 1, 1, 0.75))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(tip)
	sell_zone = PanelContainer.new()
	sell_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sell_zone.custom_minimum_size = Vector2(0, 96)
	sell_label = UiKit.label("SELL", 34)
	sell_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sell_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sell_zone.add_child(sell_label)
	v.add_child(sell_zone)
	set_sell_value(0)

func _grid() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 14)
	return g

func _buy_button(kind: String, tier: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(216, 112)
	UiKit.style_button(b, 26)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 10
	h.offset_right = -10
	h.add_theme_constant_override("separation", 10)
	b.add_child(h)
	h.add_child(UiKit.icon_rect(Sprites.face(kind, tier), Vector2(96, 96)))
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(col)
	col.add_child(UiKit.label(Stats.display(kind), 28))
	var price_row := HBoxContainer.new()
	price_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_row.add_theme_constant_override("separation", 6)
	col.add_child(price_row)
	price_row.add_child(UiKit.icon_rect(Sprites.icon("coin"), Vector2(28, 28)))
	price_row.add_child(UiKit.label(str(GameState.price(tier)), 28, UiKit.ACCENT))
	b.pressed.connect(func() -> void: buy.emit(kind, tier))
	buttons["%s:%d" % [kind, tier]] = b
	return b

func refresh() -> void:
	var free := GameState.first_free() >= 0
	for key in buttons:
		var parts: PackedStringArray = key.split(":")
		var ok := free and GameState.coins >= GameState.price(int(parts[1]))
		var b: Button = buttons[key]
		b.disabled = not ok
		b.modulate = Color.WHITE if ok else Color(1, 1, 1, 0.55)
	var t2 := GameState.level >= GameState.T2_SHOP_LEVEL
	tier2_header.visible = t2
	tier2_grid.visible = t2
	var free_cells := GameState.slots() - GameState.count()
	tip.text = FULL_TIP if free_cells >= 2 else (ONE_CELL_TIP if free_cells == 1 else NO_ROOM_TIP)
	tip.add_theme_color_override("font_color", Color(1, 1, 1, 0.75) if free_cells >= 2 else UiKit.ACCENT)

func set_sell_value(value: int) -> void:
	sell_label.text = "SELL  +%d" % value if value > 0 else "SELL"
	sell_label.add_theme_color_override("font_color", UiKit.INK if value > 0 else Color.WHITE)
	sell_zone.add_theme_stylebox_override("panel", UiKit.flat(UiKit.ACCENT if value > 0 else Color(0.45, 0.18, 0.25, 0.85), 16))

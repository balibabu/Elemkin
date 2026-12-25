class_name HelpPanel
extends Control

const SHEET := Vector2(1240, 1020)
const SWIPE := 80.0

var pages: Array[Control] = []
var index := 0
var heading: Label
var counter: Label
var prev: Button
var next: Button
var press_at := Vector2.ZERO

func _init() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(_on_dim_input)
	add_child(dim)
	var sheet := PanelContainer.new()
	sheet.custom_minimum_size = SHEET
	sheet.position = Vector2((1920.0 - SHEET.x) / 2.0, 30)
	sheet.size = SHEET
	sheet.add_theme_stylebox_override("panel", UiKit.flat(UiKit.PANEL, 26, 28, UiKit.ACCENT, 3))
	add_child(sheet)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	sheet.add_child(v)
	v.add_child(_header())
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(SHEET.x - 56.0, 820)
	stage.mouse_filter = Control.MOUSE_FILTER_PASS
	stage.gui_input.connect(_on_stage_input)
	v.add_child(stage)
	for i in HelpPages.TITLES.size():
		var page := HelpPages.build(i)
		stage.add_child(page)
		pages.append(page)
	v.add_child(_nav())
	_show(0)

func _header() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heading = UiKit.label("", 44, UiKit.ACCENT)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(heading)
	var close := UiKit.candy_button("Close", UiKit.SLATE, Vector2(200, 72), 28)
	close.pressed.connect(hide)
	h.add_child(close)
	return h

func _nav() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 24)
	prev = UiKit.candy_button("<", UiKit.SKY, Vector2(120, 72), 36)
	prev.pressed.connect(func() -> void: _show(index - 1))
	h.add_child(prev)
	counter = UiKit.label("", 32)
	counter.custom_minimum_size = Vector2(160, 72)
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	counter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(counter)
	next = UiKit.candy_button(">", UiKit.SKY, Vector2(120, 72), 36)
	next.pressed.connect(func() -> void: _show(index + 1))
	h.add_child(next)
	return h

func _show(i: int) -> void:
	index = clampi(i, 0, pages.size() - 1)
	for p in pages.size():
		pages[p].visible = p == index
	heading.text = HelpPages.TITLES[index]
	counter.text = "%d / %d" % [index + 1, pages.size()]
	prev.disabled = index == 0
	next.disabled = index == pages.size() - 1

func _on_stage_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			press_at = event.position
		elif absf(event.position.x - press_at.x) > SWIPE:
			_show(index + 1 if event.position.x < press_at.x else index - 1)

func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide()

func toggle() -> void:
	visible = not visible

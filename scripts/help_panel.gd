class_name HelpPanel
extends Control

func _init() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(_on_dim_input)
	add_child(dim)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(420, 30)
	scroll.size = Vector2(1080, 1020)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UiKit.flat(UiKit.PANEL, 22, 26, UiKit.ACCENT, 3))
	scroll.add_child(panel)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)
	for item in lines():
		var heading := item.begins_with("#")
		v.add_child(UiKit.label(item.trim_prefix("#"), 30 if heading else 24, UiKit.ACCENT if heading else Color.WHITE))
	v.add_child(UiKit.spacer(10))
	var close := UiKit.button("Close", 32)
	close.pressed.connect(hide)
	v.add_child(close)

func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide()

func toggle() -> void:
	visible = not visible

static func lines() -> Array[String]:
	var out: Array[String] = [
		"#HOW TO PLAY",
		"Buy creatures, drag one onto another to merge, then press FIGHT. Drag a creature onto SELL to get half its value back.",
		"The front column, nearest the enemy, takes the hits first. Put your Stone Turtles there.",
		"Everyone revives after every fight and a loss still pays, so you never lose your team.",
		"Every 3 wins in a row you earn an egg. Tap the egg button to hatch a free creature.",
		"#COUNTER WHEEL",
		"Tide beats Ember, Ember beats Gale, Gale beats Stone, Stone beats Tide.",
		"A strong hit does x1.4 damage and a weak hit x0.75. Burn ignores counters and Stone's armour.",
		"Fusions and legendaries have no weakness and hit with whichever of their elements works best.",
		"#RECIPES",
		"Merge two tier 2 basics, or two tier 3 partner fusions. Identical creatures always merge into the next tier.",
	]
	out.append_array(MergeRules.recipe_lines())
	var tail: Array[String] = [
		"#ABILITIES",
		"Tide: every 4th hit heals your most hurt ally by 1.5 x attack.",
		"Ember: burn for 20% of attack each second for 3 s. Refreshes, never stacks.",
		"Stone: takes 20% less damage. Gale: hits the enemy with the lowest HP, skipping the front line.",
		"Stats double and a quarter per tier. Pure basics get a further x1.25 from tier 3.",
		"#SURGE",
		"Every hit your side lands fills the Surge bar by 5%. When it is full, tap SURGE to heal your whole team by 25%.",
		"After 30 s all damage rises 10% per second, so no fight lasts forever. x2 doubles the speed.",
	]
	out.append_array(tail)
	return out

extends CanvasLayer

signal buy_requested(kind: String, tier: int)
signal fight_requested
signal surge_requested
signal hatch_requested
signal speed_toggled(on: bool)
signal menu_requested

var root: Control
var sell_zone: Control
var sell_label: Label
var coins_label: Label
var level_label: Label
var streak_label: Label
var egg_button: Button
var speed_button: Button
var fight_button: Button
var surge_button: Button
var surge_bar: ProgressBar
var hint_label: Label
var result_label: Label
var preview_label: Label
var shop: ShopPanel
var help_panel: HelpPanel

func _ready() -> void:
	root = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_build_top_bar()
	_build_center()
	_build_bottom()
	help_panel = HelpPanel.new()
	root.add_child(help_panel)

func _build_top_bar() -> void:
	var bar := HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.position = Vector2(24, 16)
	bar.size = Vector2(1872, 76)
	bar.add_theme_constant_override("separation", 18)
	root.add_child(bar)
	bar.add_child(UiKit.icon_rect(Sprites.icon("coin"), Vector2(52, 52)))
	coins_label = UiKit.label("0", 40)
	bar.add_child(coins_label)
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_stylebox_override("panel", UiKit.flat(UiKit.PANEL, 12))
	level_label = UiKit.label("Level 1", 32)
	badge.add_child(level_label)
	bar.add_child(badge)
	streak_label = UiKit.label("", 28, UiKit.ACCENT)
	bar.add_child(streak_label)
	bar.add_child(_spacer())
	egg_button = UiKit.button("0", 30)
	egg_button.icon = Sprites.icon("egg")
	egg_button.expand_icon = true
	egg_button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	egg_button.custom_minimum_size = Vector2(130, 68)
	egg_button.pressed.connect(func() -> void: hatch_requested.emit())
	bar.add_child(egg_button)
	speed_button = UiKit.button("x2", 30)
	speed_button.toggle_mode = true
	speed_button.custom_minimum_size = Vector2(80, 68)
	speed_button.toggled.connect(func(on: bool) -> void: speed_toggled.emit(on))
	bar.add_child(speed_button)
	var help_button := UiKit.button("?", 30)
	help_button.custom_minimum_size = Vector2(68, 68)
	help_button.pressed.connect(func() -> void: help_panel.toggle())
	bar.add_child(help_button)
	var menu_button := UiKit.button("Menu", 30)
	menu_button.custom_minimum_size = Vector2(130, 68)
	menu_button.pressed.connect(func() -> void: menu_requested.emit())
	bar.add_child(menu_button)
	preview_label = UiKit.label("", 30)
	preview_label.position = Vector2(1200, 204)
	preview_label.size = Vector2(540, 50)
	preview_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(preview_label)
	hint_label = UiKit.label("", 28)
	hint_label.position = Vector2(360, 108)
	hint_label.size = Vector2(1200, 70)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(hint_label)

func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _build_center() -> void:
	shop = ShopPanel.new()
	shop.position = Vector2(740, 150)
	shop.size = Vector2(440, 810)
	shop.buy.connect(func(kind: String, tier: int) -> void: buy_requested.emit(kind, tier))
	root.add_child(shop)
	surge_button = UiKit.button("SURGE", 46, UiKit.GOOD, UiKit.INK)
	surge_button.position = Vector2(790, 450)
	surge_button.size = Vector2(340, 150)
	surge_button.disabled = true
	surge_button.visible = false
	surge_button.pressed.connect(func() -> void: surge_requested.emit())
	root.add_child(surge_button)
	surge_bar = ProgressBar.new()
	surge_bar.show_percentage = false
	surge_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surge_bar.max_value = 100.0
	surge_bar.position = Vector2(18, 112)
	surge_bar.size = Vector2(304, 24)
	surge_bar.add_theme_stylebox_override("background", UiKit.flat(Color(0, 0, 0, 0.45), 8, 0))
	surge_bar.add_theme_stylebox_override("fill", UiKit.flat(UiKit.ACCENT, 8, 0))
	surge_button.add_child(surge_bar)

func _build_bottom() -> void:
	fight_button = UiKit.button("FIGHT", 44, UiKit.ACCENT, UiKit.INK)
	fight_button.position = Vector2(810, 980)
	fight_button.size = Vector2(300, 84)
	fight_button.pressed.connect(func() -> void: fight_requested.emit())
	root.add_child(fight_button)
	sell_zone = PanelContainer.new()
	sell_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sell_zone.position = Vector2(180, 980)
	sell_zone.size = Vector2(250, 84)
	sell_label = UiKit.label("SELL", 30)
	sell_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sell_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sell_zone.add_child(sell_label)
	root.add_child(sell_zone)
	set_sell_value(0)
	result_label = UiKit.label("", 72)
	result_label.position = Vector2(360, 400)
	result_label.size = Vector2(1200, 260)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result_label.visible = false
	root.add_child(result_label)

func refresh() -> void:
	coins_label.text = str(GameState.coins)
	level_label.text = "Level %d" % GameState.level
	streak_label.text = "Streak %d/3" % (GameState.streak % 3) if GameState.streak > 0 else ""
	egg_button.text = str(GameState.eggs)
	egg_button.disabled = GameState.eggs == 0 or GameState.first_free() < 0
	fight_button.disabled = GameState.count() == 0
	var boss := Enemy.is_boss(GameState.level)
	preview_label.text = "BOSS  ·  Level %d" % GameState.level if boss else "Enemy  ·  Level %d" % GameState.level
	preview_label.add_theme_color_override("font_color", UiKit.BAD if boss else Color.WHITE)
	shop.refresh()

func set_phase(prepare: bool) -> void:
	shop.visible = prepare
	fight_button.visible = prepare
	sell_zone.visible = prepare
	surge_button.visible = not prepare
	result_label.visible = false
	if not prepare:
		set_surge(0.0)

func set_surge(value: float) -> void:
	surge_bar.value = value
	surge_button.disabled = value < 100.0
	surge_button.text = "SURGE!" if value >= 100.0 else "SURGE"

func set_speed(on: bool) -> void:
	speed_button.set_pressed_no_signal(on)
	speed_button.text = "x1" if on else "x2"

func set_hint(text: String) -> void:
	hint_label.text = text
	hint_label.visible = text != ""

func set_sell_value(value: int) -> void:
	sell_label.text = "SELL  +%d" % value if value > 0 else "SELL"
	sell_label.add_theme_color_override("font_color", UiKit.INK if value > 0 else Color.WHITE)
	sell_zone.add_theme_stylebox_override("panel", UiKit.flat(UiKit.ACCENT if value > 0 else Color(0.45, 0.18, 0.25, 0.85), 16))

func show_result(win: bool, reward: int, egg: bool) -> void:
	var text := "VICTORY  +%d" % reward if win else "DEFEAT  +%d" % reward
	if egg:
		text += "\nYou earned an egg!"
	result_label.text = text
	result_label.add_theme_color_override("font_color", UiKit.GOOD if win else UiKit.BAD)
	result_label.visible = true
	result_label.modulate = Color(1, 1, 1, 0)
	var tw := result_label.create_tween()
	tw.tween_property(result_label, "modulate:a", 1.0, 0.3)
	tw.tween_interval(1.6)
	tw.tween_property(result_label, "modulate:a", 0.0, 0.5)

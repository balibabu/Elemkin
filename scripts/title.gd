extends Node2D

const CONFIRM_MSEC := 3000
const MEADOW_BG := preload("res://art/background_meadow.png")

var new_button: Button
var help_panel: HelpPanel
var confirm_at := 0

func _ready() -> void:
	Engine.time_scale = 1.0
	var bg := CoverBg.new()
	bg.texture = MEADOW_BG
	add_child(bg)
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_anchors_preset(Control.PRESET_CENTER)
	root.offset_left = -960
	root.offset_top = -540
	root.offset_right = 960
	root.offset_bottom = 540
	var layer := CanvasLayer.new()
	layer.name = "Menu"
	add_child(layer)
	layer.add_child(root)
	root.name = "Root"
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	v.position = Vector2(660, 60)
	v.size = Vector2(600, 920)
	root.add_child(v)
	var title := UiKit.label("ELEMKIN", 120, UiKit.ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var sub := UiKit.label("Merge creatures. Counter the enemy. Win.", 30)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	var faces := HBoxContainer.new()
	faces.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faces.alignment = BoxContainer.ALIGNMENT_CENTER
	faces.add_theme_constant_override("separation", 12)
	for kind in MergeRules.BASICS:
		faces.add_child(UiKit.icon_rect(Sprites.face(kind, 3), Vector2(140, 140)))
	v.add_child(faces)
	v.add_child(UiKit.spacer(10))
	var has_save := GameState.has_save()
	if has_save:
		var cont := UiKit.button("Continue  ·  Level %d" % GameState.level, 36, UiKit.GOOD, UiKit.INK)
		cont.pressed.connect(_start)
		v.add_child(cont)
	new_button = UiKit.button("New Game" if not has_save else "New Game (resets progress)", 34)
	new_button.pressed.connect(_on_new)
	v.add_child(new_button)
	var help := UiKit.button("How to play", 30)
	help.pressed.connect(func() -> void: help_panel.toggle())
	v.add_child(help)
	v.add_child(UiKit.spacer(6))
	v.add_child(_toggle("Music", Sfx.music_on, func(on: bool) -> void: Sfx.set_music(on)))
	v.add_child(_toggle("Sound effects", Sfx.sfx_on, func(on: bool) -> void: Sfx.set_sfx(on)))
	if OS.get_name() != "Android":
		var quit := UiKit.button("Quit", 30)
		quit.pressed.connect(func() -> void: get_tree().quit())
		v.add_child(quit)
	var footer := UiKit.label("An offline merge battler  ·  original art and sounds", 22, Color(1, 1, 1, 0.7))
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.position = Vector2(560, 1030)
	footer.size = Vector2(800, 40)
	root.add_child(footer)
	help_panel = HelpPanel.new()
	root.add_child(help_panel)

func _toggle(name: String, on: bool, apply: Callable) -> Button:
	var b := UiKit.button("%s: %s" % [name, "On" if on else "Off"], 30)
	b.toggle_mode = true
	b.set_pressed_no_signal(on)
	b.toggled.connect(func(v: bool) -> void:
		apply.call(v)
		b.text = "%s: %s" % [name, "On" if v else "Off"])
	return b

func _start() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_new() -> void:
	if not GameState.has_save():
		GameState.new_game()
		_start()
		return
	var now := Time.get_ticks_msec()
	if now < confirm_at:
		GameState.new_game()
		_start()
		return
	confirm_at = now + CONFIRM_MSEC
	new_button.text = "Tap again to confirm reset"
	get_tree().create_timer(CONFIRM_MSEC / 1000.0).timeout.connect(_reset_new_label)

func _reset_new_label() -> void:
	if is_instance_valid(new_button):
		new_button.text = "New Game (resets progress)"

extends Node2D

signal hold_started(cell: int)
signal hold_ended
signal merge_done(kind: String, tier: int)
signal sold(cell: int, u: Dictionary)

const CELL := 180
const ORIGIN := Vector2(180, 260)
const CELLS := 12

var held := -1
var views := {}
var locked := false
var sell_zone: Control = null
var pop_cell := -1

func _ready() -> void:
	refresh()

func cell_at(p: Vector2) -> int:
	var col := floori((p.x - ORIGIN.x) / CELL)
	var row := floori((p.y - ORIGIN.y) / CELL)
	if col < 0 or col > 2 or row < 0 or row > 3:
		return -1
	return row * 3 + (2 - col)

func cell_pos(i: int) -> Vector2:
	return ORIGIN + Vector2(2 - i % 3 + 0.5, floori(i / 3.0) + 0.5) * CELL

func cell_rect(i: int) -> Rect2:
	return Rect2(ORIGIN + Vector2(2 - i % 3, floori(i / 3.0)) * CELL, Vector2(CELL, CELL))

func _draw() -> void:
	var tile: Texture2D = Sprites.icon("tile")
	var font := ThemeDB.fallback_font
	for i in CELLS:
		var r := cell_rect(i)
		var usable := i < GameState.slots()
		draw_texture_rect(tile, r.grow(-8), false, Color.WHITE if usable else Color(0.1, 0.08, 0.2, 0.6))
		if not usable:
			var text := "Lv %d" % GameState.unlock_level(i)
			draw_string(font, r.position + Vector2(0, r.size.y * 0.5 + 10), text, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 26, Color(1, 1, 1, 0.55))

func refresh() -> void:
	for node in views.values():
		node.queue_free()
	views.clear()
	for i in CELLS:
		var u = GameState.field[i]
		if u != null:
			var s := AnimatedSprite2D.new()
			s.sprite_frames = Sprites.frames(u.kind, u.tier)
			s.position = cell_pos(i)
			s.scale = Vector2(0.7, 0.7)
			add_child(s)
			s.play("idle")
			views[i] = s
			if i == pop_cell:
				s.scale = Vector2(0.95, 0.95)
				var tw := s.create_tween()
				tw.tween_property(s, "scale", Vector2(0.7, 0.7), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop_cell = -1
	held = -1
	queue_redraw()

func hide_views() -> void:
	for node in views.values():
		node.hide()

func merge_all() -> int:
	var n := 0
	var again := true
	var last_result := {}
	while again:
		again = false
		for i in CELLS:
			if GameState.field[i] == null:
				continue
			for j in range(i + 1, CELLS):
				if GameState.field[j] == null:
					continue
				var result := MergeRules.merge(GameState.field[i], GameState.field[j])
				if result.is_empty():
					continue
				GameState.field[i] = result
				GameState.field[j] = null
				pop_cell = i
				last_result = result
				n += 1
				again = true
				break
			if again:
				break
	if n > 0:
		GameState.save_game()
		Sfx.play("merge")
		var kind: String = last_result.kind
		var tier := int(last_result.tier)
		refresh()
		merge_done.emit(kind, tier)
	return n

func _unhandled_input(event: InputEvent) -> void:
	if locked:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var p := get_global_mouse_position()
		if event.pressed:
			var cell := cell_at(p)
			if cell >= 0 and GameState.field[cell] != null:
				held = cell
				views[held].z_index = 10
				views[held].scale = Vector2(0.8, 0.8)
				Sfx.play("tap", -8.0)
				hold_started.emit(cell)
		elif held >= 0:
			var from := held
			held = -1
			hold_ended.emit()
			if over_sell_zone(p):
				sell(from)
			else:
				drop(from, cell_at(p))
			refresh()
	elif event is InputEventMouseMotion and held >= 0:
		views[held].global_position = get_global_mouse_position()

func over_sell_zone(p: Vector2) -> bool:
	return sell_zone != null and sell_zone.is_visible_in_tree() and sell_zone.get_global_rect().has_point(p)

func drop(from: int, to: int) -> void:
	if to < 0 or to >= GameState.slots() or to == from:
		return
	var a: Dictionary = GameState.field[from]
	var b = GameState.field[to]
	var result: Dictionary = MergeRules.merge(a, b) if b != null else {}
	if result.is_empty():
		GameState.field[to] = a
		GameState.field[from] = b
	else:
		GameState.field[to] = result
		GameState.field[from] = null
		pop_cell = to
		Sfx.play("merge")
		merge_done.emit(result.kind, result.tier)
	GameState.save_game()

func sell(cell: int) -> void:
	var u: Dictionary = GameState.field[cell]
	GameState.field[cell] = null
	GameState.coins += roundi(GameState.worth(u) / 2.0)
	GameState.save_game()
	Sfx.play("sell")
	sold.emit(cell, u)

extends Node2D

signal hold_started(cell: int)
signal hold_ended
signal merge_done(kind: String, tier: int)
signal sold(cell: int, u: Dictionary)

const COLS := 4
const CELL := 150
const ORIGIN := Vector2(60, 390)
const SPRITE_SCALE := 0.57

var held := -1
var views := {}
var locked := false
var sell_zone: Control = null
var pop_cell := -1
var show_tiles := true

func _ready() -> void:
	refresh()

func set_show_tiles(on: bool) -> void:
	show_tiles = on
	queue_redraw()

func cell_at(p: Vector2) -> int:
	var col := floori((p.x - ORIGIN.x) / CELL)
	var row := floori((p.y - ORIGIN.y) / CELL)
	if col < 0 or col >= COLS or row < 0 or row >= COLS:
		return -1
	return row * COLS + (COLS - 1 - col)

func cell_pos(i: int) -> Vector2:
	return ORIGIN + Vector2(COLS - 1 - i % COLS + 0.5, floori(i / float(COLS)) + 0.5) * CELL

func cell_rect(i: int) -> Rect2:
	return Rect2(ORIGIN + Vector2(COLS - 1 - i % COLS, floori(i / float(COLS))) * CELL, Vector2(CELL, CELL))

func _draw() -> void:
	if not show_tiles:
		return
	var tile: Texture2D = Sprites.icon("tile")
	for i in GameState.CELLS:
		draw_texture_rect(tile, cell_rect(i).grow(-8), false, Color.WHITE)

func refresh() -> void:
	for node in views.values():
		remove_child(node)
		node.queue_free()
	views.clear()
	for i in GameState.CELLS:
		var u = GameState.field[i]
		if u != null:
			var s := AnimatedSprite2D.new()
			s.sprite_frames = Sprites.frames(u.kind, u.tier)
			s.position = cell_pos(i)
			s.scale = Vector2.ONE * SPRITE_SCALE
			add_child(s)
			s.play("idle")
			var label := Sprites.tier_label(u.tier)
			label.position = Vector2(18, -100)
			s.add_child(label)
			views[i] = s
			if i == pop_cell:
				s.scale = Vector2.ONE * (SPRITE_SCALE + 0.25)
				var tw := s.create_tween()
				tw.tween_property(s, "scale", Vector2.ONE * SPRITE_SCALE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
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
		for i in GameState.CELLS:
			if GameState.field[i] == null:
				continue
			for j in range(i + 1, GameState.CELLS):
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
		var g := get_global_mouse_position()
		var p := to_local(g)
		if event.pressed:
			var cell := cell_at(p)
			if cell >= 0 and GameState.field[cell] != null:
				held = cell
				views[held].z_index = 10
				views[held].scale = Vector2.ONE * (SPRITE_SCALE + 0.1)
				Sfx.play("tap", -8.0)
				hold_started.emit(cell)
		elif held >= 0:
			var from := held
			held = -1
			hold_ended.emit()
			if over_sell_zone(g):
				sell(from)
			else:
				drop(from, cell_at(p))
			refresh()
	elif event is InputEventMouseMotion and held >= 0:
		views[held].global_position = get_global_mouse_position()

func over_sell_zone(p: Vector2) -> bool:
	return sell_zone != null and sell_zone.is_visible_in_tree() and sell_zone.get_global_rect().has_point(p)

func drop(from: int, to: int) -> void:
	if to < 0 or to >= GameState.CELLS or to == from:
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

extends Node2D

const COLS := 4
const CELL := 150
const ORIGIN := Vector2(1200, 390)
const SPRITE_SCALE := 0.57
const BOSS_SCALE := 1.15

var previews := []
var show_tiles := true

func set_show_tiles(on: bool) -> void:
	show_tiles = on
	queue_redraw()

func cell_pos(col: int, row: int) -> Vector2:
	return ORIGIN + Vector2(col + 0.5, row + 0.5) * CELL

func _draw() -> void:
	if not show_tiles:
		return
	var tile: Texture2D = Sprites.icon("tile")
	for i in COLS * COLS:
		var r := Rect2(ORIGIN + Vector2(i % COLS, floori(i / float(COLS))) * CELL, Vector2(CELL, CELL))
		draw_texture_rect(tile, r.grow(-8), false, Color(1.0, 0.85, 0.85, 0.9))

func show_team(team: Array) -> void:
	clear()
	var placement := Enemy.placement(GameState.level, team.size())
	var scale := Vector2.ONE * SPRITE_SCALE * (BOSS_SCALE if Enemy.is_boss(GameState.level) else 1.0)
	for i in team.size():
		var s := AnimatedSprite2D.new()
		s.sprite_frames = Sprites.frames(team[i].kind, team[i].tier)
		s.position = cell_pos(placement[i].col, placement[i].row)
		s.flip_h = true
		s.scale = scale
		add_child(s)
		s.play("idle")
		var label := Sprites.tier_label(team[i].tier)
		label.position = Vector2(18, -100)
		s.add_child(label)
		previews.append(s)

func clear() -> void:
	for s in previews:
		s.queue_free()
	previews.clear()

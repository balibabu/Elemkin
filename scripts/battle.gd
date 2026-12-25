class_name Battle
extends Node

signal ended(win: bool)

const STEP := 1.0 / 30.0
const MAX_FRAME := 0.5
const PACE := 0.8
const RAMP_AT := 30.0
const RAMP_STEP := 1.1
const UNIT_SCENE := preload("res://scenes/Unit.tscn")
const COLS := 4
const ARENA := Rect2(0, 0, 1920, 1080)
const BODY := Vector2(0, 20)

var time := 0.0
var acc := 0.0
var running := false
var survivors := 1.0
var remaining := 1.0
var units: Array[Unit] = []
var shots: Array[Projectile] = []
var start_worth := [0.0, 0.0]
var player_field: Node2D
var enemy_field: Node2D
var fx_layer: CanvasItem

func start(team: Array, placement: Array) -> void:
	time = 0.0
	acc = 0.0
	units.clear()
	shots.clear()
	start_worth = [0.0, 0.0]
	running = true
	for i in GameState.field.size():
		if GameState.field[i] != null:
			_spawn(GameState.field[i], 0, i % COLS, floori(i / float(COLS)), player_field.cell_pos(i))
	for i in team.size():
		var p: Dictionary = placement[i]
		_spawn(team[i], 1, p.col, p.row, enemy_field.cell_pos(p.col, p.row))
	for u in units:
		start_worth[u.side] += GameState.worth({"tier": u.tier})

func _spawn(data: Dictionary, side: int, col: int, row: int, pos: Vector2) -> void:
	var u: Unit = UNIT_SCENE.instantiate()
	u.setup(data, side, col, row, randf_range(0.0, 0.3))
	u.position = pos
	(player_field if side == 0 else enemy_field).add_child(u)
	u.died.connect(_on_unit_died)
	units.append(u)

func ramp() -> float:
	return 1.0 if time < RAMP_AT else pow(RAMP_STEP, time - RAMP_AT)

func _process(delta: float) -> void:
	if not running:
		return
	acc += minf(delta, MAX_FRAME) * PACE
	while acc >= STEP and running:
		tick(STEP)
		acc -= STEP

func tick(dt: float) -> void:
	time += dt
	for u: Unit in units.duplicate():
		if not u.alive:
			continue
		var burn: float = u.tick_burn(dt, ramp())
		if burn > 0.0:
			u.take_damage(burn)
			float_text(u.global_position, str(roundi(burn)), Color(1.0, 0.6, 0.2))
		if not u.alive:
			continue
		u.cooldown -= dt
		if u.cooldown <= 0.0:
			u.cooldown += u.spd
			fire(u)
	_check_end()

func fire(u: Unit) -> void:
	var target := pick_target(u)
	if target == null:
		return
	u.play_attack()
	Sfx.play("whoosh", -10.0)
	shots.append(Projectile.launch(self, u, target.global_position, Sprites.shot(u.kind)))

func pick_target(u: Unit) -> Unit:
	var foes := living(1 - u.side)
	if foes.is_empty():
		return null
	var choice: Dictionary = Combat.pick_target({"elements": u.elements, "pos": u.global_position}, bodies(foes))
	return choice.unit

func bodies(foes: Array[Unit]) -> Array:
	var out := []
	for f in foes:
		out.append({"hp": f.hp, "pos": f.global_position + BODY, "unit": f})
	return out

func first_contact(side: int, from: Vector2, to: Vector2) -> Unit:
	var contact: Dictionary = Combat.first_contact(from, to, bodies(living(1 - side)))
	return contact.unit if not contact.is_empty() else null

func arena() -> Rect2:
	return (fx_layer as Control).get_global_rect() if fx_layer is Control else ARENA

func strike(target: Unit, atk: float, kind: String, elements: Array, side: int) -> void:
	var dmg := atk * Combat.counter(elements, target.elements)
	if Stats.has(target.kind, "stone"):
		dmg *= Combat.ARMOR
	dmg *= ramp()
	target.take_damage(dmg)
	Sfx.play("hit", -8.0)
	var color := Color.WHITE if side == 0 else Color(1.0, 0.8, 0.8)
	float_text(target.global_position + Vector2(0, -70), str(roundi(dmg)), color)
	if Stats.has(kind, "ember"):
		target.apply_burn(atk)

func living(side: int) -> Array[Unit]:
	var out: Array[Unit] = []
	for u in units:
		if u.alive and u.side == side:
			out.append(u)
	return out

func _on_unit_died(u: Unit) -> void:
	units.erase(u)
	Sfx.play("death", -8.0)

func _check_end() -> void:
	if living(1).is_empty():
		finish(true)
	elif living(0).is_empty():
		finish(false)

func finish(win: bool) -> void:
	running = false
	survivors = _share(0)
	remaining = _share(1)
	for p in shots:
		if is_instance_valid(p):
			p.queue_free()
	shots.clear()
	for u in units:
		if is_instance_valid(u) and u.alive:
			u.fade_out()
	units.clear()
	ended.emit(win)

func _share(side: int) -> float:
	if start_worth[side] <= 0.0:
		return 1.0
	var worth := 0.0
	for u in living(side):
		worth += GameState.worth({"tier": u.tier})
	return worth / start_worth[side]

func float_text(pos: Vector2, text: String, color: Color) -> void:
	if fx_layer == null:
		return
	var l := Label.new()
	l.text = text
	l.z_index = 20
	l.position = fx_layer.get_global_transform().affine_inverse() * pos + Vector2(-80, -28)
	l.size = Vector2(160, 56)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", 40)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.14, 0.1, 0.23))
	l.add_theme_constant_override("outline_size", 8)
	fx_layer.add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 80.0, 0.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.8).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(l.queue_free)

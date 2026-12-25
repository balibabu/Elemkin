class_name Unit
extends Node2D

signal died(unit: Unit)

const BURN_TIME := 3.0
const BURN_RATIO := 0.2

var side := 0
var col := 0
var row := 0
var kind := "tide"
var tier := 1
var elements: Array = []
var hp := 1.0
var max_hp := 1.0
var atk := 1.0
var spd := 1.0
var cooldown := 0.0
var hits := 0
var alive := true
var burn_time := 0.0
var burn_tick := 0.0
var burn_atk := 0.0
var bar_fill := StyleBoxFlat.new()

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var bar: ProgressBar = $Hp

func setup(data: Dictionary, side_: int, col_: int, row_: int, delay: float) -> void:
	kind = data.kind
	tier = int(data.tier)
	elements = Stats.elements(kind)
	var s := Stats.stats(kind, tier)
	max_hp = s.hp
	hp = s.hp
	atk = s.atk
	spd = s.spd
	side = side_
	col = col_
	row = row_
	cooldown = delay

func _ready() -> void:
	sprite.sprite_frames = Sprites.frames(kind, tier)
	sprite.flip_h = side == 1
	sprite.scale = Vector2(0.7, 0.7)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")
	bar.max_value = max_hp
	bar.value = hp
	bar_fill.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("fill", bar_fill)
	_update_bar()
	var label := Sprites.tier_label(tier)
	label.position = Vector2(62, -100)
	add_child(label)

func _process(_delta: float) -> void:
	var burning := burn_time > 0.0
	sprite.self_modulate = Color(1.0, 0.75, 0.55) if burning else Color.WHITE

func _on_animation_finished() -> void:
	if alive and sprite.animation != &"idle":
		sprite.play("idle")

func play_attack() -> void:
	sprite.play("attack")

func take_damage(amount: float) -> void:
	if not alive:
		return
	hp = maxf(0.0, hp - amount)
	bar.value = hp
	_update_bar()
	_flash(Color(1.0, 0.45, 0.45))
	if hp <= 0.0:
		_die()
	elif sprite.animation != &"attack":
		sprite.play("hurt")

func heal(amount: float) -> void:
	if not alive:
		return
	hp = minf(max_hp, hp + amount)
	bar.value = hp
	_update_bar()
	_flash(Color(0.6, 1.0, 0.6))

func _update_bar() -> void:
	bar_fill.bg_color = Color.from_hsv(0.33 * hp / max_hp, 0.8, 0.95)

func apply_burn(attacker_atk: float) -> void:
	burn_atk = attacker_atk
	burn_time = BURN_TIME
	burn_tick = 1.0

func tick_burn(delta: float, ramp: float) -> float:
	if burn_time <= 0.0:
		return 0.0
	burn_time -= delta
	burn_tick -= delta
	if burn_tick <= 0.0:
		burn_tick += 1.0
		return burn_atk * BURN_RATIO * ramp
	return 0.0

func _flash(color: Color) -> void:
	sprite.modulate = color
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color.WHITE, 0.18)

func _die() -> void:
	alive = false
	sprite.play("hurt")
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "modulate:a", 0.0, 0.45)
	tw.tween_property(self, "scale", Vector2(0.5, 0.5), 0.45)
	tw.chain().tween_callback(queue_free)
	died.emit(self)

func fade_out() -> void:
	alive = false
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(queue_free)

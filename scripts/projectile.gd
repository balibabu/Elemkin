class_name Projectile
extends Sprite2D

const SPEED := 1100.0

var attacker: Unit
var target: Unit
var battle: Battle
var aim := Vector2.ZERO

static func launch(owner_battle: Battle, from: Unit, to: Unit, texture: Texture2D) -> Projectile:
	var p := Projectile.new()
	p.battle = owner_battle
	p.attacker = from
	p.target = to
	p.texture = texture
	p.scale = Vector2(0.55, 0.55)
	p.z_index = 5
	p.position = from.global_position + Vector2(0, -20)
	p.aim = to.global_position
	owner_battle.add_child(p)
	return p

func _process(delta: float) -> void:
	if not is_instance_valid(attacker) or not attacker.alive:
		queue_free()
		return
	if is_instance_valid(target) and target.alive:
		aim = target.global_position
	var offset := aim - global_position
	var step := SPEED * delta
	if offset.length() <= step:
		global_position = aim
		set_process(false)
		if is_instance_valid(target) and target.alive:
			battle.resolve_hit(attacker, target)
		queue_free()
		return
	global_position += offset.normalized() * step
	flip_h = offset.x < 0.0

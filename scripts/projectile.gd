class_name Projectile
extends Sprite2D

const SPEED := 1100.0
const MUZZLE := Vector2(40, 30)

var battle: Battle
var side := 0
var atk := 0.0
var kind := ""
var elements: Array = []
var dir := Vector2.RIGHT

static func launch(owner_battle: Battle, from: Unit, aim: Vector2, texture: Texture2D) -> Projectile:
	var p := Projectile.new()
	p.battle = owner_battle
	p.side = from.side
	p.atk = from.atk
	p.kind = from.kind
	p.elements = from.elements
	p.texture = texture
	p.scale = Vector2(0.55, 0.55)
	p.z_index = 5
	owner_battle.add_child(p)
	p.global_position = from.global_position + Vector2(MUZZLE.x * signf(aim.x - from.global_position.x), MUZZLE.y)
	p.dir = (aim - p.global_position).normalized()
	p.flip_h = p.dir.x < 0.0
	return p

func _process(delta: float) -> void:
	var from := global_position
	var to := from + dir * SPEED * delta
	var hit: Unit = battle.first_contact(side, from, to)
	global_position = to
	if hit != null:
		set_process(false)
		battle.strike(hit, atk, kind, elements, side)
		queue_free()
	elif not battle.arena().has_point(to):
		queue_free()

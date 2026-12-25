extends Node

const TARGET_LEVEL := 40
const MAX_FIGHTS := 200
const SPEED := 30.0
const COUNTER_PICKING := false

var fights := 0
var wins := 0
var losses_per_level := {}
var main: Node

func _ready() -> void:
	GameState.save_path = "user://sim_save.json"
	GameState.new_game()
	Engine.max_fps = 120
	Engine.time_scale = SPEED
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	self.main = main
	main.battle.surge_changed.connect(_on_surge)
	_run(main)

func _on_surge(value: float) -> void:
	if value >= 100.0:
		main.battle.use_surge()

func _run(main: Node) -> void:
	while GameState.level <= TARGET_LEVEL and fights < MAX_FIGHTS:
		if main.phase != main.Phase.PREPARE:
			await main.prepare_entered
		Engine.time_scale = SPEED
		_prepare(main)
		var lvl: int = GameState.level
		var before := GameState.coins
		main.fight()
		var win: bool = await main.battle.ended
		Engine.time_scale = SPEED
		fights += 1
		if win:
			wins += 1
		else:
			losses_per_level[lvl] = int(losses_per_level.get(lvl, 0)) + 1
		var duration: float = main.battle.time
		print("L%02d %s  %+4d coins -> %5d  units %2d  fight %.1fs  streak %d eggs %d" % [
			lvl, "WIN " if win else "LOSS", GameState.coins - before, GameState.coins, GameState.count(), duration, GameState.streak, GameState.eggs])
		if not win:
			print("      field: ", _field_text())
	print("SUMMARY: %d fights, %d wins (%.0f%%), reached level %d" % [fights, wins, 100.0 * wins / maxi(1, fights), GameState.level])
	var stuck := []
	for lvl in losses_per_level:
		if losses_per_level[lvl] >= 3:
			stuck.append(lvl)
	print("Levels lost 3+ times: ", stuck)
	DirAccess.remove_absolute(GameState.save_path)
	get_tree().quit()

func _prepare(main: Node) -> void:
	var team: Array = Enemy.team(GameState.level)
	var best := _best_kind(team)
	main.field.merge_all()
	if GameState.eggs > 0 and _free() >= 3:
		main.hatch()
		main.field.merge_all()
	var guard := 0
	while guard < 200:
		guard += 1
		if GameState.coins < GameState.price(1):
			break
		var free := _free()
		var k := _pick_kind(best, free)
		if k == "":
			break
		main.buy(k, 1)
		main.field.merge_all()

func _free() -> int:
	return GameState.slots() - GameState.count()

func _pick_kind(best: String, free: int) -> String:
	if free >= 3:
		return best
	if free == 2:
		return best if _pairable(best) else _pairable_kind()
	if free == 1:
		return best if _singles(best, 1) == 1 else _t1_single_kind()
	return ""

func _singles(kind: String, tier: int) -> int:
	var n := 0
	for u in GameState.field:
		if u != null and u.kind == kind and int(u.tier) == tier:
			n += 1
	return n

func _pairable(kind: String) -> bool:
	return _singles(kind, 1) == 1 or _singles(kind, 2) == 1

func _pairable_kind() -> String:
	for k in MergeRules.BASICS:
		if _pairable(k):
			return k
	return ""

func _t1_single_kind() -> String:
	for k in MergeRules.BASICS:
		if _singles(k, 1) == 1:
			return k
	return ""

func _field_text() -> String:
	var parts: Array[String] = []
	for u in GameState.field:
		if u != null:
			parts.append("%s%d" % [u.kind, u.tier])
	parts.sort()
	return " ".join(parts)


func _best_kind(team: Array) -> String:
	if not COUNTER_PICKING:
		return "tide"
	var counts := {}
	for u in team:
		counts[u.kind] = int(counts.get(u.kind, 0)) + 1
	var best := "tide"
	var best_score := -1
	for k in MergeRules.BASICS:
		var score: int = int(counts.get(Combat.BEATS[k], 0))
		if score > best_score:
			best_score = score
			best = k
	return best

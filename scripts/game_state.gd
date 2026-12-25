extends Node

const CELLS := 16
const LEGACY_CELLS := 12
const START_COINS := 300
const T2_SHOP_LEVEL := 15
const WIN_MIN := 0.7
const LOSS_MIN := 0.1
const LOSS_MAX := 0.5

var save_path := "user://save.json"
var coins := START_COINS
var level := 1
var streak := 0
var eggs := 0
var field: Array = []

func _ready() -> void:
	field.resize(CELLS)
	load_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

func slots() -> int:
	return CELLS

func reward(win: bool, survivors: float, remaining: float) -> int:
	var r := Enemy.base_reward(level)
	if win:
		return roundi(r * (WIN_MIN + (1.0 - WIN_MIN) * survivors))
	return roundi(r * (LOSS_MIN + (LOSS_MAX - LOSS_MIN) * (1.0 - remaining)))

func price(tier: int) -> int:
	return 100 << (tier - 1)

func worth(u: Dictionary) -> int:
	return price(int(u.tier))

func count() -> int:
	var n := 0
	for u in field:
		if u != null:
			n += 1
	return n

func first_free() -> int:
	for i in slots():
		if field[i] == null:
			return i
	return -1

func add(u: Dictionary) -> int:
	var i := first_free()
	if i >= 0:
		field[i] = u
		save_game()
	return i

func has_save() -> bool:
	return FileAccess.file_exists(save_path)

func new_game() -> void:
	coins = START_COINS
	level = 1
	streak = 0
	eggs = 0
	field = []
	field.resize(CELLS)
	save_game()

func save_game() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"coins": coins, "level": level, "streak": streak, "eggs": eggs, "field": field}))

func load_game() -> void:
	if not has_save():
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if d == null or not d is Dictionary or not d.has("field"):
		return
	if d.field.size() != CELLS and d.field.size() != LEGACY_CELLS:
		return
	coins = int(d.coins)
	level = int(d.level)
	streak = int(d.streak)
	eggs = int(d.get("eggs", 0))
	field = d.field
	field.resize(CELLS)
	for u in field:
		if u != null:
			u.tier = int(u.tier)

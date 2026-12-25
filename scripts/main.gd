extends Node2D

signal prepare_entered

enum Phase { PREPARE, FIGHT, RESULT }

const RESULT_DELAY := 2.4
const MEADOW_BG := preload("res://art/background_meadow.png")
const FOREST_BG := preload("res://art/elemkin_background.png")

var phase := Phase.PREPARE
var first_merge := false

@onready var background: TextureRect = $Background
@onready var field: Node2D = $Stage/Root/PlayerField
@onready var enemy_field: Node2D = $Stage/Root/EnemyField
@onready var battle: Battle = $Stage/Root/Battle
@onready var hud: Control = $Stage/Root/HUD

func _ready() -> void:
	randomize()
	Engine.time_scale = 1.0
	battle.player_field = field
	battle.enemy_field = enemy_field
	battle.fx_layer = $Stage/Root
	battle.ended.connect(_on_battle_ended)
	field.sell_zone = hud.sell_zone
	field.sold.connect(_on_sold)
	field.merge_done.connect(_on_merged)
	field.hold_started.connect(_on_hold_started)
	field.hold_ended.connect(func() -> void: hud.set_sell_value(0))
	hud.buy_requested.connect(buy)
	hud.fight_requested.connect(fight)
	hud.hatch_requested.connect(hatch)
	hud.speed_toggled.connect(set_speed)
	hud.menu_requested.connect(_go_menu)
	enter_prepare()

func enter_prepare() -> void:
	phase = Phase.PREPARE
	background.texture = FOREST_BG if Enemy.is_boss(GameState.level) else MEADOW_BG
	background.fit()
	field.locked = false
	field.set_show_tiles(true)
	enemy_field.set_show_tiles(true)
	field.refresh()
	enemy_field.show_team(Enemy.team(GameState.level))
	hud.set_phase(true)
	hud.refresh()
	hud.set_hint(_hint())
	prepare_entered.emit()

func buy(kind: String, tier: int) -> void:
	if phase != Phase.PREPARE:
		return
	var price := GameState.price(tier)
	if GameState.coins < price or GameState.first_free() < 0:
		return
	if GameState.add({"kind": kind, "tier": tier}) < 0:
		return
	GameState.coins -= price
	Sfx.play("buy")
	field.refresh()
	hud.refresh()
	hud.set_hint(_hint())

func hatch() -> void:
	if phase != Phase.PREPARE or GameState.eggs <= 0 or GameState.first_free() < 0:
		return
	GameState.eggs -= 1
	GameState.add({"kind": MergeRules.BASICS[randi() % 4], "tier": 1})
	Sfx.play("egg")
	field.pop_cell = GameState.first_free()
	field.refresh()
	hud.refresh()
	hud.set_hint(_hint())

func fight() -> void:
	if phase != Phase.PREPARE or GameState.count() == 0:
		return
	phase = Phase.FIGHT
	field.locked = true
	field.set_show_tiles(false)
	enemy_field.set_show_tiles(false)
	field.refresh()
	field.hide_views()
	enemy_field.clear()
	hud.set_phase(false)
	hud.set_hint(_hint())
	if Enemy.is_boss(GameState.level):
		Sfx.play("boss")
	var team := Enemy.team(GameState.level)
	battle.start(team, Enemy.placement(GameState.level, team.size()))

func set_speed(on: bool) -> void:
	Engine.time_scale = 2.0 if on else 1.0
	hud.set_speed(on)

func _on_battle_ended(win: bool) -> void:
	phase = Phase.RESULT
	set_speed(false)
	var reward := GameState.reward(win, battle.survivors, battle.remaining)
	GameState.coins += reward
	var egg := false
	if win:
		GameState.level += 1
		GameState.streak += 1
		if GameState.streak % 3 == 0:
			GameState.eggs += 1
			egg = true
	else:
		GameState.streak = 0
	GameState.save_game()
	Sfx.play("win" if win else "lose")
	hud.show_result(win, reward, egg)
	hud.refresh()
	await get_tree().create_timer(RESULT_DELAY).timeout
	enter_prepare()

func _on_sold(_cell: int, _u: Dictionary) -> void:
	hud.refresh()
	hud.set_hint(_hint())

func _on_merged(_kind: String, _tier: int) -> void:
	first_merge = true
	hud.refresh()
	hud.set_hint(_hint())

func _on_hold_started(cell: int) -> void:
	hud.set_sell_value(roundi(GameState.worth(GameState.field[cell]) / 2.0))

func _go_menu() -> void:
	set_speed(false)
	GameState.save_game()
	get_tree().change_scene_to_file("res://scenes/Title.tscn")

func _hint() -> String:
	if phase == Phase.FIGHT:
		if GameState.level == 1:
			return "Your team fights on its own. The front column takes the hits first."
		if GameState.level == 3:
			return "Everyone revives after the fight. Losing still pays some coins; winning with survivors pays more."
		return ""
	if GameState.level == 1:
		if GameState.count() == 0:
			return "Welcome to Elemkin! Tap a creature in the shop to buy it. You have 300 coins."
		if not first_merge and GameState.count() >= 2:
			return "Drag one creature onto another of the same kind to merge them into a tier 2."
		return "Press FIGHT when your team is ready. Everyone revives afterwards, so just try it."
	if GameState.level == 2:
		return "Study the enemy team on the right before buying. Tide beats Ember, Ember beats Gale, Gale beats Stone, Stone beats Tide. Tap ? for help."
	if GameState.level == 3:
		return "Two different tier 2 creatures fuse into one with both abilities. Try it before you fight!"
	return ""

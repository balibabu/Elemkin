extends Node

func _ready() -> void:
	get_tree().root.add_child.call_deferred(Runner.new())

class Runner extends Node:
	var fails := 0

	func _ready() -> void:
		GameState.save_path = "user://smoke_save.json"
		DirAccess.remove_absolute(GameState.save_path)
		get_tree().change_scene_to_file("res://scenes/Title.tscn")
		await get_tree().process_frame
		await get_tree().process_frame
		var title := get_tree().current_scene
		_check(title != null and title.scene_file_path == "res://scenes/Title.tscn", "title scene loaded")
		_check(title.new_button != null, "title has a new game button")
		var menu: Control = title.get_node("Menu/Root")
		_check(menu.global_position.x >= 0.0 and menu.global_position.y >= 0.0, "title menu is anchored inside the screen")
		title._on_new()
		await get_tree().process_frame
		await get_tree().process_frame
		var main := get_tree().current_scene
		_check(main != null and main.scene_file_path == "res://scenes/Main.tscn", "new game opens main scene")
		_check(Sfx.music.size() == 2 and Sfx.track == 0 and Sfx.music[0].stream.resource_path.ends_with("music_meadow.wav"), "music rotation starts with meadow")
		Sfx._crossfade()
		_check(Sfx.active == 1 and Sfx.track == 1 and Sfx.fading and Sfx.music[1].stream.resource_path.ends_with("music_bounce.wav"), "music crossfades to the next track")
		Sfx._finish_fade(Sfx.music[0])
		_check(not Sfx.fading and not Sfx.music[0].playing, "crossfade ends by stopping the old track")
		var stage: Control = main.get_node("Stage/Root")
		_check(stage.global_position.x >= 0.0 and stage.global_position.y >= 0.0 and stage.size == Vector2(1920, 1080), "play area is anchored inside the screen")
		_check(main.hud.shop.get_global_rect().position.x > stage.global_position.x, "shop sits inside the play area")
		_check(GameState.coins == 300 and GameState.level == 1, "new game starts at 300 coins, level 1")
		_check(GameState.has_save(), "new game writes a save")
		_check(main.enemy_field.previews.size() == Enemy.team(1).size(), "enemy preview drawn for level 1")
		main.hud.help_panel.toggle()
		_check(main.hud.help_panel.visible, "help panel opens")
		await get_tree().process_frame
		var sheet: Control = main.hud.help_panel.get_child(1)
		_check(sheet.size.x <= 1240.0 and sheet.size.y <= 1080.0, "help sheet fits the screen")
		_check(main.hud.help_panel.pages.size() == 5 and main.hud.help_panel.pages[0].size.x > 0.0, "help has five laid out pages")
		main.hud.help_panel._show(2)
		_check(main.hud.help_panel.heading.text == "RECIPES" and main.hud.help_panel.pages[0].visible == false, "help pages switch")
		main.hud.help_panel.toggle()
		main.buy("tide", 1)
		main.buy("tide", 1)
		main.buy("ember", 1)
		_check(GameState.count() == 3 and GameState.coins == 0, "three buys spend 300 coins")
		_check(main.hud.shop.buttons["tide:1"].disabled, "shop disabled when coins are 0")
		main.field.drop(0, 1)
		_check(GameState.field[0] == null and GameState.field[1].kind == "tide" and GameState.field[1].tier == 2 and GameState.field[1].atk == 20.0, "drag tide onto tide merges to tier 2 with added attack")
		main.field.sell(2)
		_check(GameState.count() == 1 and GameState.coins == 50, "selling a tier 1 returns 50")
		main.hatch()
		_check(GameState.eggs == 0, "no egg to hatch")
		main.fight()
		await main.battle.ended
		await get_tree().process_frame
		_check(GameState.coins > 50 and GameState.coins <= 170, "level 1 reward is added by survivors or enemies left")
		await main.prepare_entered
		_check(main.phase == main.Phase.PREPARE, "back to prepare after the result")
		_check(Engine.time_scale == 1.0, "speed reset after the fight")
		main.set_speed(true)
		_check(Engine.time_scale == 2.0 and main.hud.speed_button.button_pressed, "x2 toggles time scale")
		main.set_speed(false)
		print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
		DirAccess.remove_absolute(GameState.save_path)
		get_tree().quit(fails)

	func _check(cond: bool, what: String) -> void:
		if not cond:
			fails += 1
			print("FAIL: ", what)

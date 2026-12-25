extends SceneTree

var fails := 0

func check(cond: bool, what: String) -> void:
	if not cond:
		fails += 1
		print("FAIL: ", what)

func merge(a: String, ta: int, b: String, tb: int) -> Dictionary:
	return MergeRules.merge({"kind": a, "tier": ta}, {"kind": b, "tier": tb})

func expect(m: Dictionary, kind: String, tier: int, what: String) -> void:
	check(m.get("kind") == kind and m.get("tier") == tier, what)

func _initialize() -> void:
	expect(merge("tide", 2, "ember", 2), "steam", 3, "tide2 + ember2 = steam3")
	expect(merge("ember", 2, "tide", 2), "steam", 3, "order does not matter")
	check(merge("tide", 1, "ember", 1).is_empty(), "tide1 + ember1 swaps")
	check(merge("tide", 3, "ember", 3).is_empty(), "tide3 + ember3 swaps")
	check(merge("tide", 2, "ember", 3).is_empty(), "different tiers swap")
	expect(merge("tide", 1, "tide", 1), "tide", 2, "tide1 + tide1 = tide2")
	expect(merge("steam", 3, "dust", 3), "mirage", 4, "steam3 + dust3 = mirage4")
	check(merge("steam", 3, "bloom", 3).is_empty(), "non partner fusions swap")
	expect(merge("steam", 3, "steam", 3), "steam", 4, "identical fusions merge")
	expect(merge("mirage", 4, "mirage", 4), "mirage", 5, "identical legendaries merge")
	check(merge("tide", 3, "steam", 3).is_empty(), "basic + fusion swaps")
	for key in MergeRules.RECIPES:
		var parts: PackedStringArray = key.split("+")
		var tier := 2 if MergeRules.BASICS.has(parts[0]) else 3
		expect(merge(parts[0], tier, parts[1], tier), MergeRules.RECIPES[key], tier + 1, "recipe " + key)
	check(merge("tide", 1, "tide", 1).atk == 20.0, "identical merge adds attack 10 + 10")
	check(merge("tide", 2, "ember", 2).atk == 44.0, "fusion adds attack 20 + 24")
	check(merge("tide", 2, "ember", 2).hp == 360.0, "fusion adds health 200 + 160")
	check(merge("tide", 1, "tide", 1).hp == 200.0, "identical merge adds health 100 + 100")
	check(absf(merge("gale", 2, "stone", 2).atk - 32.0) < 0.001, "fusion adds attack 16 + 16")
	var carry := MergeRules.merge({"kind": "tide", "tier": 2, "atk": 25.0}, {"kind": "ember", "tier": 2, "atk": 30.0})
	check(carry.atk == 55.0, "merged attack carries stored values")
	var carry_hp := MergeRules.merge({"kind": "tide", "tier": 2, "hp": 250.0}, {"kind": "tide", "tier": 2, "hp": 300.0})
	check(carry_hp.hp == 550.0 and carry_hp.atk == 40.0, "merged health carries stored values, attack falls back to the table")
	var s := Stats.stats("tide", 1)
	check(s.hp == 100.0 and s.atk == 10.0 and s.spd == 1.2, "tide t1 stats")
	s = Stats.stats("tide", 2)
	check(absf(s.hp - 200.0) < 0.01 and absf(s.atk - 20.0) < 0.001 and s.spd == 1.2, "tide t2 stats")
	s = Stats.stats("tide", 3)
	check(absf(s.hp - 400.0) < 0.01 and absf(s.atk - 40.0) < 0.001, "tide t3 doubles health and attack")
	s = Stats.stats("steam", 3)
	check(absf(s.hp - 360.0) < 0.01 and absf(s.atk - 44.0) < 0.001, "steam t3 matches the sum of its parents")
	check(absf(s.spd - 1.2) < 0.0001, "steam speed averages parents")
	s = Stats.stats("dust", 3)
	check(absf(s.spd - 1.1) < 0.0001, "dust speed is avg of 1.5 and 0.7")
	s = Stats.stats("nova", 4)
	check(absf(s.hp - 820.0) < 0.01 and absf(s.atk - 76.0) < 0.001, "nova t4 averages all four")
	check(Stats.elements("mirage").size() == 4 and Stats.has("frost", "gale") and not Stats.has("frost", "ember"), "elements")
	check(Enemy.base_reward(1) == 120 and Enemy.base_reward(10) == 300, "base reward grows with level")
	check(Combat.counter(["tide"], ["ember"]) == 1.4, "tide beats ember")
	check(Combat.counter(["ember"], ["tide"]) == 0.75, "ember weak to tide")
	check(Combat.counter(["tide"], ["stone"]) == 0.75, "tide weak to stone")
	check(Combat.counter(["tide", "ember"], ["stone"]) == 1.0, "fusion picks best element: neutral")
	check(Combat.counter(["tide", "ember"], ["gale"]) == 1.4, "fusion picks best element: strong")
	check(Combat.counter(["tide"], ["tide", "ember"]) == 1.0, "fusion defender has no weakness")
	check(Combat.counter(["stone"], ["stone"]) == 1.0, "neutral")
	var me := {"elements": ["tide"], "pos": Vector2(0, 150)}
	var near := {"hp": 100.0, "pos": Vector2(300, 150)}
	var far := {"hp": 100.0, "pos": Vector2(450, 0)}
	var dead := {"hp": 0.0, "pos": Vector2(50, 150)}
	check(Combat.pick_target(me, [far, near, dead]) == near, "nearest enemy first, dead skipped")
	check(Combat.pick_target(me, [far]) == far, "only option is chosen")
	check(Combat.pick_target(me, [dead]).is_empty(), "nothing alive means no target")
	var gale := {"elements": ["gale"], "pos": Vector2(0, 150)}
	check(Combat.pick_target(gale, [near, {"hp": 50.0, "pos": Vector2(900, 900)}]) != near, "gale hits lowest hp")
	var step := Vector2(200, 0)
	check(Combat.segment_circle(Vector2.ZERO, step, Vector2(150, 0), 58.0) > 0.4 and Combat.segment_circle(Vector2.ZERO, step, Vector2(150, 0), 58.0) < 0.5, "segment enters a circle on its path")
	check(Combat.segment_circle(Vector2.ZERO, step, Vector2(100, 300), 58.0) == INF, "segment misses a distant circle")
	check(Combat.segment_circle(Vector2.ZERO, step, Vector2(10, 0), 58.0) == 0.0, "segment starting inside a circle hits at once")
	check(Combat.segment_circle(Vector2.ZERO, step, Vector2(500, 0), 58.0) == INF, "circle beyond the segment end is not hit")
	var hit: Dictionary = Combat.first_contact(Vector2.ZERO, Vector2(1000, 0), [{"pos": Vector2(700, 0), "hp": 1.0}, {"pos": Vector2(300, 0), "hp": 1.0}, {"pos": Vector2(300, 400), "hp": 1.0}])
	check(hit.pos == Vector2(300, 0), "first body along the path takes the hit")
	check(Combat.first_contact(Vector2.ZERO, Vector2(100, 0), [{"pos": Vector2(700, 0), "hp": 1.0}]).is_empty(), "no body on the path means no contact")
	check(Enemy.team(1).size() == 2, "level 1 has two enemies")
	check(Enemy.team(1) == Enemy.team(1), "enemy team is deterministic")
	check(Enemy.team(5) == Enemy.team(5) and Enemy.is_boss(5) and not Enemy.is_boss(4), "boss levels")
	for lvl in range(1, 41):
		var t := Enemy.team(lvl)
		check(t.size() <= Enemy.MAX_UNITS and t.size() >= 2, "team size at %d" % lvl)
		var pl := Enemy.placement(lvl, t.size())
		check(pl.size() == t.size(), "placement size at %d" % lvl)
		var seen := {}
		for p in pl:
			check(p.col >= 0 and p.col <= 3 and p.row >= 0 and p.row <= 3, "placement range at %d" % lvl)
			var k := "%d:%d" % [p.col, p.row]
			check(not seen.has(k), "no overlapping enemy cells at %d" % lvl)
			seen[k] = true
		var worth := 0
		for u in t:
			worth += 1 << (u.tier - 1)
		check(worth <= Enemy.budget(lvl), "enemy within budget at %d" % lvl)
	for kind in MergeRules.BASICS + Sprites.FUSIONS:
		for tier in [1, 3, 5]:
			var sf := Sprites.frames(kind, tier)
			check(sf.get_frame_count("idle") == 4 and sf.get_frame_count("attack") == 2 and sf.get_frame_count("hurt") == 1, "frames %s t%d" % [kind, tier])
			check(Sprites.face(kind, tier) != null, "face %s t%d" % [kind, tier])
	var shot := Sprites.shot("steam")
	check(shot.region == Sprites.icon("tide").region and shot.atlas == Sprites.icon("tide").atlas, "shots use first element")
	check(MergeRules.recipe_lines().size() == 9, "nine recipe lines")
	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)

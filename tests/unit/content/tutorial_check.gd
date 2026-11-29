## Tutorial steps: order, show conditions, completion, ack and skip. Run headless:
##   godot --headless --path . -s res://tests/unit/content/tutorial_check.gd
extends SceneTree

var fails := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	g.state = g.fresh_run()
	# a new run starts on the first step: tap
	check(g.tut_step().id == "tap", "first step is tap")
	g.tut_ack()
	check(g.tut_step().id == "tap", "a non-ack step ignores the guide-box tap")
	g.state.stats.taps = int(g.tune("tutTaps")) - 1
	g.tut_advance()
	check(g.tut_step().id == "tap", "tap step waits for tutTaps taps")
	g.state.stats.taps = int(g.tune("tutTaps"))
	g.tut_advance()
	check(g.tut_step().id == "upgrade", "taps done -> upgrade")
	# upgrade shows only with enough gold
	g.state.gold = 0.0
	check(not g.tut_when("upgrade"), "upgrade hidden without gold")
	g.state.gold = g.hero_cost(g.HEROES[0])
	check(g.tut_when("upgrade"), "upgrade shows when Kain is affordable")
	g.state.lv.knight = int(g.tune("tutKnightLv"))
	g.state.lv.archer = 1
	g.tut_advance()
	check(g.tut_step().id == "skill", "upgrade and hire both done -> skill (chained)")
	g.tut_ack()
	check(g.tut_step().id == "boss", "ack closes the skill step")
	g.state.stats.bossKills = 1
	g.state.gear.weapon = g.make_item("weapon", 0)
	g.tut_advance()
	check(g.tut_step().id == "dungeon", "boss kill and equipped gear skip ahead to dungeon")
	g.state.stats.dungeons = 1
	g.tut_advance()
	check(g.tut_step().id == "rebirth", "dungeon done -> rebirth hint")
	g.state.mode = "stage"; g.state.farming = false; g.state.maxStage = 45
	check(not g.tut_when("rebirth"), "rebirth hint waits until the party is stuck")
	g.state.farming = true
	check(g.tut_when("rebirth"), "stuck farming past tutRebirthStage -> rebirth hint")
	g.state.rebirths = 1
	g.tut_advance()
	check(g.tut_step().is_empty(), "first rebirth ends the tutorial")
	g.state.tut = 0
	g.tut_skip()
	check(g.tut_step().is_empty(), "skip ends the tutorial")
	# a returning player who did everything already passes straight through
	g.state = g.fresh_run({"tut": 0, "stats": {"kills": 99, "bossKills": 3, "taps": 99, "ups": 9, "casts": 9, "dungeons": 2}})
	g.state.lv.knight = 10; g.state.lv.archer = 5
	g.tut_advance()
	check(g.tut_step().id == "skill", "returning player stops only at the ack step")
	check(g.fresh_run({"tut": 4}).tut == 4, "tutorial progress kept through rebirth")
	print("tutorial: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

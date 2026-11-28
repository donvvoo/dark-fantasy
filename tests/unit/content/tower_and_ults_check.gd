## Tower of trials, ultimates and weekday dungeon rules. Run headless:
##   godot --headless --path . -s res://tests/unit/content/tower_and_ults_check.gd
extends SceneTree

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	g.state = g.fresh_run()
	var fails := 0
	# tower: every floor is harder and pays at least as much
	if not (g.tower_hp(2) > g.tower_hp(1)): fails += 1; print("FAIL tower hp should grow")
	if not (g.tower_reward(10).souls >= g.tower_reward(1).souls): fails += 1; print("FAIL tower reward should not shrink")
	# ultimates: not ready until the gauge is full, and only for hired heroes
	g.state.ult.archer = 1.0
	if g.ult_ready("archer"): fails += 1; print("FAIL unhired archer cannot be ready")
	g.state.lv.archer = 1
	if not g.ult_ready("archer"): fails += 1; print("FAIL full gauge should be ready")
	g.state.ult.knight = 0.5
	if g.ult_ready("knight"): fails += 1; print("FAIL half gauge is not ready")
	# weekday dungeon: tickets refill on a new day, and the reward names one known resource (or all three on Sunday)
	g.state.wdayTickets = 0; g.state.wdayDay = "2000-1-1"
	g.check_day()
	if g.state.wdayTickets != int(g.tune("wdayTickets")): fails += 1; print("FAIL tickets should refill")
	var r: Dictionary = g.wday_reward()
	for k in r:
		if not k in ["gold", "stones", "souls", "shards"]: fails += 1; print("FAIL odd reward key ", k)
	print("tower and ults: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

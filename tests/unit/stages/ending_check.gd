## The ending screen comes when the demon king (the last story stage) falls, not before. Run headless:
##   godot --headless --path . -s res://tests/unit/stages/ending_check.gd
extends SceneTree

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	var fails := 0
	for case in [[30, false], [40, false], [g.last_story_stage(), true]]:
		# Arrange: a boss on stage case[0]
		g.state = g.fresh_run()
		g.state.stage = case[0]; g.state.bestStage = case[0]; g.state.maxStage = case[0]
		g.spawn_enemy(true)
		# Act: it falls
		g.kill_enemy(272.0)
		# Assert
		if g.state.beatGoal != case[1]: fails += 1; print("FAIL stage %d ending %s" % [case[0], str(g.state.beatGoal)])
	print("ending: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

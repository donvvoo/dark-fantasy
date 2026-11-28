## Story scene triggers. Run headless: godot --headless --path . -s res://tests/unit/content/story_check.gd
extends SceneTree

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	g.state = g.fresh_run()
	var fails := 0
	# every scene id the game can ask for exists in the script
	for id in ["intro", "join_archer", "join_cleric", "join_pyro", "boss1", "boss2", "boss3", "boss4", "boss5", "down1", "down2", "down3", "down4", "down5"]:
		if not g.story_data.has(id): fails += 1; print("FAIL missing scene ", id)
	# a scene is queued once, never twice
	g.story("intro"); g.story("intro")
	if g.state.storyQ.size() != 1: fails += 1; print("FAIL intro queued %d times" % g.state.storyQ.size())
	# unknown ids are ignored
	g.story("nope")
	if g.state.storyQ.size() != 1: fails += 1; print("FAIL unknown scene queued")
	# hiring a hero for the first time queues its joining scene; the knight has none
	g.state.gold = 1e12
	g.buy_hero(1)
	if not g.state.storyQ.has("join_archer"): fails += 1; print("FAIL archer join scene not queued")
	# seen scenes survive a rebirth
	var kept: Dictionary = g.fresh_run({"story": g.state.story})
	if not kept.story.has("intro"): fails += 1; print("FAIL seen scenes lost on rebirth")
	print("story: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

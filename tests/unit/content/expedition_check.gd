## Expedition rules. Run headless: godot --headless --path . -s res://tests/unit/content/expedition_check.gd
extends SceneTree

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	g.state = g.fresh_run()
	var fails := 0
	# a place opens only once the best stage reaches its chapter
	var herbs: Dictionary = g.exped_by_id("herbs")
	if g.exped_open(herbs): fails += 1; print("FAIL forest expedition open at 1-1")
	g.state.bestStage = 11
	if not g.exped_open(herbs): fails += 1; print("FAIL forest expedition closed at 2-1")
	# starting sets a timer; no more than the slot count run at once
	g.start_exped("patrol"); g.start_exped("herbs")
	if g.exped_busy() != 2: fails += 1; print("FAIL two expeditions should run")
	g.state.bestStage = 25
	g.start_exped("ruins")
	if g.exped_busy() != int(g.tune("expedSlots")): fails += 1; print("FAIL slot limit ignored")
	# not claimable early; claimable once the time has passed, then the slot frees
	var souls_before: int = g.state.scrolls
	g.claim_exped("herbs")
	if g.state.scrolls != souls_before: fails += 1; print("FAIL claimed a running expedition")
	g.state.exped.herbs = g.now() - 1.0
	g.claim_exped("herbs")
	if g.state.scrolls <= souls_before or g.state.exped.has("herbs"): fails += 1; print("FAIL finished expedition not paid or not freed")
	# the bonus hero's stars raise the reward
	var r0: float = g.exped_reward(herbs).scrolls
	g.state.stars.archer = 3
	if not (g.exped_reward(herbs).scrolls > r0): fails += 1; print("FAIL star bonus missing")
	print("expedition: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

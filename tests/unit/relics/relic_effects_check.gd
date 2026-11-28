## Relic effects and texts. Run headless:
##   godot --headless --path . -s res://tests/unit/relics/relic_effects_check.gd
extends SceneTree

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	g.state = g.fresh_run()
	var fails := 0
	# Arrange: only the meadow relic owned
	g.state.relics = [0]
	# Act / Assert
	if not is_equal_approx(g.relic_mult(0), 1.3): fails += 1; print("FAIL gold relic mult ", g.relic_mult(0))
	if g.relic_mult(1) != 1.0: fails += 1; print("FAIL unowned relic should be x1")
	if g.relic_desc(0) != "금화 +30%": fails += 1; print("FAIL desc 0: ", g.relic_desc(0))
	if g.relic_desc(4) != "모든 피해 x2": fails += 1; print("FAIL desc 4: ", g.relic_desc(4))
	# Arrange: the crown doubles party damage
	var before: float = g.party_mult()
	g.state.relics = [0, 4]
	if not is_equal_approx(g.party_mult(), before * 2.0): fails += 1; print("FAIL crown should double party_mult")
	# relics survive a rebirth (kept keys)
	var kept: Dictionary = g.fresh_run({"relics": [0, 4]})
	if kept.relics != [0, 4]: fails += 1; print("FAIL relics not kept through rebirth")
	print("relic effects: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

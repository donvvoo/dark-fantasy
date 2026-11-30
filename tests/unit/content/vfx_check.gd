## pixelfx effects: the rules queue the right effect for taps, crits, kills and boss kills, and drop
## old ones; every queued name exists in assets/data/fx.json. Run headless:
##   godot --headless --path . -s res://tests/unit/content/vfx_check.gd
extends SceneTree

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	g.state = g.fresh_run()
	g.state.tut = 99
	var fails := 0
	var meta: Dictionary = JSON.parse_string(FileAccess.open("res://assets/data/fx.json", FileAccess.READ).get_as_text())
	# Arrange: an enemy in reach
	g.spawn_enemy(true)
	# Act: one tap
	g.tap_attack(272.0)
	# Assert
	var names: Array = g.state.vfx.map(func(v): return v.name)
	if not (names.has("hit") or names.has("crit")): fails += 1; print("FAIL tap queues hit/crit: ", names)
	# a kill queues a poof (normal) or a boom (boss)
	g.state.vfx = []
	g.spawn_enemy(true); g.kill_enemy(272.0)
	if not g.state.vfx.map(func(v): return v.name).has("poof"): fails += 1; print("FAIL kill -> poof")
	g.state.vfx = []
	g.state.stage = 10; g.state.farming = false; g.state.enemy = null; g.spawn_enemy(true)
	g.kill_enemy(272.0)
	if not g.state.vfx.map(func(v): return v.name).has("boom"): fails += 1; print("FAIL boss kill -> boom")
	for n in ["hit", "crit", "poof", "boom", "smite", "meteor", "bless"]:
		if not meta.has(n): fails += 1; print("FAIL fx.json missing ", n)
	# old effects drop
	g.state.vfx = [{"name": "hit", "x": 0.0, "y": 0.0, "hero": "", "t": g.VFX_MAX_T + 0.1}]
	g.state.enemy = null
	g.step(0.1, func(id): return 176.0, 272.0)
	if not g.state.vfx.is_empty(): fails += 1; print("FAIL old vfx dropped")
	print("vfx: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

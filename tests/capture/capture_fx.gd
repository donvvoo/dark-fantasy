## Captures each pixelfx effect mid-play on the battlefield (QA evidence, not shipped).
## Run: xvfb-run godot --path . --rendering-driver opengl3 -s res://tests/capture/capture_fx.gd -- <out_dir>
extends SceneTree

func _initialize() -> void:
	var out := "res://production/qa/evidence/fx"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var main = load("res://src/main.tscn").instantiate()
	root.add_child(main)
	var game = root.get_node("Game")
	for i in 5: await process_frame
	game.reset(); main.scene = "play"; game.state.storyQ = []; game.state.tut = 99
	for h in ["knight", "archer", "cleric", "pyro"]: game.state.lv[h] = 30
	for k in 30: await process_frame
	main.fade = {}
	for item in [["hit", 0.25], ["crit", 0.3], ["poof", 0.35], ["boom", 0.6], ["smite", 0.9], ["meteor", 1.6], ["bless", 0.8]]:
		game.state.vfx = [{"name": item[0], "x": main.enemy_x(), "y": -26.0 if item[0] in ["hit", "crit"] else 0.0, "hero": "knight" if item[0] == "bless" else "", "t": item[1]}]
		game.state.hitstop = 10.0   # hold the world still for the shot
		await process_frame; await process_frame
		root.get_viewport().get_texture().get_image().save_png(out.path_join("fx-%s.png" % item[0]))
		print("shot fx-%s" % item[0])
	quit()

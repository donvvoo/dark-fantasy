## Renders every story comic page fully revealed, one PNG per scene (not shipped).
## Run: xvfb-run godot --path . --rendering-driver opengl3 -s res://tests/capture/capture_comics.gd -- <out_dir>
extends SceneTree

var out_dir := "res://production/qa/evidence/comics"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	var main = load("res://src/main.tscn").instantiate()
	root.add_child(main)
	_run(main)

func _wait(n: int) -> void:
	for i in n: await process_frame

func _run(main) -> void:
	var game = root.get_node("Game")
	await _wait(5)
	game.reset()
	game.state.lv = {"knight": 1, "archer": 1, "cleric": 1, "pyro": 1}
	game.state.storyQ = []
	main.scene = "play"
	await _wait(5)
	var order := ["intro", "join_archer", "join_cleric", "join_pyro"]
	for c in range(1, 6): order += ["boss%d" % c, "down%d" % c]
	for i in order.size():
		main._open_comic(order[i])
		main.comic.shown = main.comic.panels.size()
		main.comic.t = 9.0
		await _wait(6)
		var img: Image = root.get_viewport().get_texture().get_image()
		img = img.get_region(Rect2i(0, 0, 360, 600))
		img.resize(720, 1200, Image.INTERPOLATE_NEAREST)
		img.save_png(out_dir.path_join("%02d_%s.png" % [i + 1, order[i]]))
		print("comic ", order[i])
		main.comic = {}
		main.scene = "play"
	quit()

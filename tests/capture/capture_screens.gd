## Captures the game's screens for QA evidence (not shipped).
## Run: xvfb-run godot --path . --rendering-driver opengl3 -s res://tests/capture/capture_screens.gd -- <out_dir>
extends SceneTree

var out_dir := "res://production/qa/evidence"
var main: Node

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	main = load("res://src/main.tscn").instantiate()
	root.add_child(main)
	_run()

func _wait(frames: int) -> void:
	for i in frames: await process_frame

func _shot(name: String) -> void:
	if not name.begins_with("fade"): main.fade = {}
	await _wait(3)
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join("godot-%s.png" % name))
	print("shot %s  fps %d  draw calls %d  frame ms %.1f  mem MB %d" % [name, Engine.get_frames_per_second(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, OS.get_static_memory_usage() / 1048576])

func _run() -> void:
	var game = root.get_node("Game")
	await _wait(5)
	await _shot("title")
	game.reset()
	main.scene = "play"
	await _wait(10)
	for k in 3: main._comic_tap(Vector2(180, 300))
	await _wait(20)
	await _shot("comic-intro")
	main._comic_tap(Vector2(180, 300))
	game.state.storyQ = ["join_cleric"]
	await _wait(6)
	for k in 3: main._comic_tap(Vector2(180, 300))
	await _wait(20)
	await _shot("comic-cleric")
	main._comic_tap(Vector2(180, 300))
	game.state.storyQ = ["down5"]
	await _wait(6)
	for k in 3: main._comic_tap(Vector2(180, 300))
	await _wait(20)
	await _shot("comic-ending")
	main._comic_tap(Vector2(180, 300))
	game.state.storyQ = []
	await _wait(4)
	await _shot("tut-tap")
	game.state.stats.taps = 10; game.state.gold = 200.0
	await _wait(6)
	await _shot("tut-upgrade")
	game.state.tab = "skill"
	await _wait(6)
	await _shot("tut-upgrade-tab")
	game.state.tab = "party"
	game.state.lv.knight = 3; game.state.gold = 2000.0
	await _wait(6)
	await _shot("tut-hire")
	game.state.lv.archer = 1
	await _wait(6)
	await _shot("tut-skill")
	game.tut_skip()
	for i in 8:
		game.tap_attack(main.enemy_x())
		await _wait(12)
	game.state.gold = 5000.0
	game.buy_hero(1); game.buy_hero(2)
	await _wait(60)
	await _shot("play")
	for i in 12:
		main._tap(Vector2(250, 230))
		await _wait(3)
	await _shot("hits")
	game.state.lv.pyro = max(1, game.state.lv.pyro)
	game.state.stars = {"knight": 4, "archer": 2, "cleric": 4, "pyro": 2}; game.state.rank = 4
	await _wait(40)
	await _shot("costumes")
	game.state.stars = {"knight": 2, "archer": 4, "cleric": 2, "pyro": 4}; game.state.rank = 3
	await _wait(40)
	await _shot("costumes2")
	if "anim" in OS.get_cmdline_user_args():
		game.state.lv.pyro = 1
		for i in 10:
			await _wait(4)
			await _shot("anim-%d" % i)
		quit()
		return
	game.state.gear.weapon = game.make_item("weapon", 2); game.state.gear.armor = game.make_item("armor", 3)
	game.state.drop = game.make_item("weapon", 3)
	game.state.rank = 3; game.state.spiritLv = {"fire": 2, "frost": 1, "light": 1}; game.state.spirit = "fire"
	for sk in ["rain", "sanct", "storm"]: game.state.skillLv[sk] = 1
	for tab in ([] if OS.get_cmdline_user_args().size() > 1 else ["skill", "gear", "adv", "quest", "rebirth"]):
		game.state.tab = tab
		await _shot(tab)
	game.state.tab = "adv"; game.state.advView = "rank"
	game.state.rank = 2
	await _shot("adv-rank")
	game.state.rank = 3
	game.state.bestStage = 35
	game.state.exped = {"patrol": game.now() - 5.0, "herbs": game.now() + 5400.0}
	game.state.advView = "exped"
	await _shot("exped")
	game.state.bestStage = 1; game.state.exped = {}
	game.state.eggs = 3; game.state.pets = {"p_sheep": 2, "p_fox": 1, "p_owl": 1}; game.state.pet = "p_sheep"
	game.state.advView = "pet"
	await _wait(20)
	await _shot("pets")
	game.state.relics = [0, 1, 2, 3, 5, 6]; game.state.relicLv = {"0": 3, "1": 2, "2": 2, "3": 1, "5": 4, "6": 1}
	game.state.shards = 14; game.state.relicSel = 0
	game.state.advView = "relic"
	await _shot("relics")
	game.state.relics = []; game.state.relicLv = {}
	game.state.advView = "dungeon"
	game.enter_tower()
	await _wait(60)
	await _shot("tower")
	game.leave_mode(false)
	game.state.tab = "party"
	for z in [[5, "meadow"], [15, "forest"], [25, "village"], [35, "waste"], [45, "castle"], [55, "abyss"]]:
		game.state.stage = z[0]; game.state.bestStage = z[0]
		for k in 10:
			await _wait(1)
			print("  frame %d mem MB %d" % [k, OS.get_static_memory_usage() / 1048576])
		await _shot("zone-" + z[1])
	for z in [[13, "monster-forest"], [20, "boss-ch2"], [47, "monster-castle"], [50, "boss-ch5"]]:
		game.state.stage = z[0]; game.state.bestStage = z[0]; game.state.farming = false
		game.state.enemy = null; game.spawn_enemy(true)
		await _wait(30)
		await _shot(z[1])
	main.scene = "pause"
	await _shot("settings")
	main.reset_confirm = 2.0
	await _shot("settings-reset")
	main.reset_confirm = 0.0
	game.state.story = ["intro", "join_archer", "join_cleric", "boss1", "down1"]
	main.settings_view = "comics"
	await _shot("settings-comics")
	main.settings_view = "main"
	main.scene = "play"
	main.fade = {"t": 0.4}
	await _shot("fade-mid")
	main.fade = {}
	game.state.stage = 23; game.state.bestStage = 23; game.state.relics = [0, 1]
	main.scene = "map"
	await _shot("map")
	main.scene = "play"
	game.state.autoSkill = false
	for h in ["knight", "archer", "cleric", "pyro"]:
		game.state.lv[h] = max(1, game.state.lv[h]); game.state.ult[h] = 1.0
	await _wait(20)
	await _shot("ult-ready")
	game.fire_ult("cleric", main.enemy_x())
	await _wait(24)
	await _shot("ult-cutin")
	game.state.autoSkill = true
	game.state.keys = 1
	game.enter_dungeon()
	await _wait(90)
	await _shot("dungeon")
	quit()

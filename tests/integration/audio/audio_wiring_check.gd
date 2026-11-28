## Audio wiring: every effect the game names loads from assets/audio/sfx, and the music
## follows the screen (title, field, castle, boss, side modes). Run headless:
##   godot --headless --path . -s res://tests/integration/audio/audio_wiring_check.gd
extends SceneTree

var fails := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)

func _initialize() -> void:
	var main = load("res://src/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game = root.get_node("Game")
	# every effect name resolves to a file-backed sound
	for name in main.SFX.keys() + ["hatch", "page", "ult"]:
		var st = main.sounds.get(name)
		check(st != null and st.resource_path.begins_with("res://assets/audio/sfx/"), "sound file for " + name)
	# music follows the screen
	main.scene = "title"
	check(main._bgm_wanted() == "bgm_title", "title music")
	game.reset(); main.scene = "play"
	game.state.enemy = null
	check(main._bgm_wanted() == "bgm_field", "field music in chapter 1")
	game.state.stage = 45
	check(main._bgm_wanted() == "bgm_castle", "castle music in chapter 5")
	game.state.enemy = {"boss": true}
	check(main._bgm_wanted() == "bgm_boss", "boss music")
	game.state.mode = "tower"
	check(main._bgm_wanted() == "bgm_dungeon", "side-mode music")
	for t in ["bgm_title", "bgm_field", "bgm_boss", "bgm_dungeon", "bgm_castle"]:
		check(ResourceLoader.exists("res://assets/audio/bgm/%s.ogg" % t), "track " + t)
	game.state.mode = "stage"; game.state.enemy = null
	print("audio wiring: %d failed" % fails)
	quit(1 if fails else 0)

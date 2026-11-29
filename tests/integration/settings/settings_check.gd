## Settings: volumes clamp and persist apart from the save, a reset needs two taps,
## "tutorial again" restarts the guide. Run headless:
##   godot --headless --path . -s res://tests/integration/settings/settings_check.gd
extends SceneTree

var fails := 0
var main

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)

func press(id: String) -> void:
	for b in main.settings_buttons():
		if b.id == id:
			main._settings_tap(Vector2(b.x + b.w / 2, b.y + b.h / 2))
			return
	check(false, "button " + id)

func _initialize() -> void:
	main = load("res://src/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game = root.get_node("Game")
	game.reset(); main.scene = "pause"
	# volume clamps at 0..10
	main.bgm_vol = 1
	press("vol-:bgm"); press("vol-:bgm")
	check(main.bgm_vol == 0, "bgm clamps at 0")
	main.sfx_vol = 9
	press("vol+:sfx"); press("vol+:sfx")
	check(main.sfx_vol == 10, "sfx clamps at 10")
	# persisted in settings.cfg, not the save
	main.bgm_vol = 3; main.vibrate = false; main._save_settings()
	main.bgm_vol = 7; main.vibrate = true; main._load_settings()
	check(main.bgm_vol == 3 and not main.vibrate, "settings reload from settings.cfg")
	# a reset needs a second tap
	game.state.gold = 999.0
	press("sreset")
	check(game.state.gold == 999.0 and main.scene == "pause", "first reset tap only asks")
	press("sreset")
	check(game.state.gold != 999.0 and main.scene == "title", "second tap resets to the title")
	# tutorial again
	main.scene = "pause"; game.state.tut = 99
	press("stut")
	check(game.state.tut < game.TUTORIAL.size(), "tutorial restarts")
	# comic list: unseen comics stay closed
	press("scomics")
	game.state.story = ["intro"]
	press("sc:boss5")
	check(main.scene == "pause", "an unseen comic does not open")
	press("sc:intro")
	check(main.scene == "comic", "a seen comic opens")
	main.bgm_vol = 7; main.sfx_vol = 8; main.vibrate = true; main._save_settings()
	print("settings: %d failed" % fails)
	quit(1 if fails else 0)

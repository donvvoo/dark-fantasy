## Chapter stage labels, zones and bosses. Run headless (no gdUnit needed):
##   godot --headless --path . -s res://tests/unit/stages/stage_chapters_check.gd
## Exits 0 when every case passes, 1 otherwise.
extends SceneTree

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	# Arrange: stage -> [label, zone, boss name or ""] with 10 stages per chapter, 5 chapters
	var cases := {
		1: ["1-1", 0, ""], 9: ["1-9", 0, ""], 10: ["1-10", 0, "킹 슬라임"], 11: ["2-1", 1, ""],
		20: ["2-10", 1, "고목 수호자"], 41: ["5-1", 4, ""], 50: ["5-10", 4, "마왕"],
		51: ["심연 1층", 5, ""], 60: ["심연 10층", 5, "킹 슬라임"], 110: ["심연 60층", 5, "킹 슬라임"],
	}
	var fails := 0
	for s in cases:
		# Act
		var got := [g.stage_label(s), g.zone_index(s), g.boss_for(s).name if g.is_boss_stage(s) else ""]
		# Assert
		if got != cases[s]:
			fails += 1
			print("FAIL stage %d: got %s want %s" % [s, got, cases[s]])
	print("stage chapters: %d cases, %d failed" % [cases.size(), fails])
	g.free()
	quit(1 if fails else 0)

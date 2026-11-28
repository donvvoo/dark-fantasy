## Costume tiers: Kain's outfit follows promotions, the others follow stars. Run headless:
##   godot --headless --path . -s res://tests/unit/content/costume_check.gd
extends SceneTree

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	g.state = g.fresh_run()
	var fails := 0
	var r1 := int(g.tune("knightCostumeRank1")); var r2 := int(g.tune("knightCostumeRank2"))
	# Arrange: many stars but no promotion -> Kain stays the village lad
	g.state.stars = {"knight": 9, "archer": 0, "cleric": 0, "pyro": 0}
	g.state.rank = 0
	if g.hero_sprite("knight") != "knight": fails += 1; print("FAIL stars must not dress Kain: ", g.hero_sprite("knight"))
	g.state.rank = r1
	if g.hero_sprite("knight") != "knight_t1": fails += 1; print("FAIL rank ", r1, " -> apprentice")
	g.state.rank = r2
	if g.hero_sprite("knight") != "knight_t2": fails += 1; print("FAIL rank ", r2, " -> royal knight")
	# the others still follow stars
	g.state.stars.archer = int(g.tune("costumeStars2"))
	if g.hero_sprite("archer") != "archer_t2": fails += 1; print("FAIL archer follows stars")
	if g.COSTUMES.knight[0] != "시골 청년": fails += 1; print("FAIL knight costume names")
	print("costumes: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

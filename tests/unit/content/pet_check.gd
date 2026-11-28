## Pet rules. Run headless: godot --headless --path . -s res://tests/unit/content/pet_check.gd
extends SceneTree

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	g.state = g.fresh_run()
	var fails := 0
	# no egg, no hatch
	g.hatch()
	if not g.state.pets.is_empty(): fails += 1; print("FAIL hatched without an egg")
	# the first eggs always give pets not owned yet, and the first becomes the follower
	g.state.eggs = g.PETS.size()
	for i in g.PETS.size(): g.hatch()
	if g.state.pets.size() != g.PETS.size(): fails += 1; print("FAIL first eggs should give every pet once, got %d" % g.state.pets.size())
	if g.state.pet == null: fails += 1; print("FAIL no follower set")
	# bonuses grow with level and feed the multipliers
	var gold0: float = g.gold_mult()
	g.state.pets.p_sheep = 3
	if not (g.gold_mult() > gold0): fails += 1; print("FAIL sheep should raise gold")
	if not is_equal_approx(g.crit_chance(), g.tune("critChance") + g.tune("petCrit")): fails += 1; print("FAIL fox crit")
	# pets survive a rebirth
	var kept: Dictionary = g.fresh_run({"pets": g.state.pets, "pet": g.state.pet, "eggs": 2})
	if kept.pets.size() != g.PETS.size() or kept.eggs != 2: fails += 1; print("FAIL pets or eggs lost on rebirth")
	print("pets: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

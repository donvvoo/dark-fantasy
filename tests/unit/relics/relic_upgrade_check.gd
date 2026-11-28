## Relic levels, shards, sets and the four new relics. Run headless:
##   godot --headless --path . -s res://tests/unit/relics/relic_upgrade_check.gd
extends SceneTree

var fails := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)

func _initialize() -> void:
	var g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	g.state = g.fresh_run()
	var step: float = g.tune("relicLvStep")
	var cost: int = int(g.tune("relicUpCost"))

	# upgrade: needs the relic and enough shards
	g.state.relics = [0]; g.state.relicLv = {"0": 1}; g.state.shards = cost - 1
	g.upgrade_relic(0)
	check(g.relic_lv(0) == 1, "upgrade without enough shards should do nothing")
	g.state.shards = cost
	g.upgrade_relic(0)
	check(g.relic_lv(0) == 2 and g.state.shards == 0, "upgrade to Lv2 spends relicUpCost x 1")
	check(is_equal_approx(g.relic_value(0), g.tune("relicGold") * (1.0 + step)), "Lv2 value = base x (1 + step)")
	check(g.relic_cost(0) == cost * 2, "Lv2 -> 3 costs relicUpCost x 2")
	g.state.shards = 99999
	g.upgrade_relic(3)
	check(g.relic_lv(3) == 0 and g.state.shards == 99999, "cannot upgrade a relic not owned")
	g.state.relicLv["0"] = int(g.tune("relicMaxLv"))
	g.upgrade_relic(0)
	check(g.relic_lv(0) == int(g.tune("relicMaxLv")), "no upgrade past relicMaxLv")

	# crown levels add relicCrownStep, the text stays readable
	g.state.relics = [4]; g.state.relicLv = {"4": 3}
	check(is_equal_approx(g.relic_value(4), g.tune("relicCrown") + 2 * g.tune("relicCrownStep")), "crown Lv3 value")
	check(g.relic_desc(4, 1) == "모든 피해 x2", "crown Lv1 text: " + g.relic_desc(4, 1))
	check(g.relic_desc(4) == "모든 피해 x2.5", "crown Lv3 text: " + g.relic_desc(4))

	# sets: inactive until all three are owned, then the lowest level counts
	g.state.relics = [0, 1]; g.state.relicLv = {}
	check(g.set_lv(0) == 0 and g.set_bonus("damage") == 0.0, "set needs all three relics")
	var base_mult: float = g.party_mult()
	g.state.relics = [0, 1, 2]; g.state.relicLv = {"0": 3, "1": 2, "2": 4}
	check(g.set_lv(0) == 2, "set level is the lowest relic level")
	check(is_equal_approx(g.set_bonus("damage"), g.tune("setJourney") * 2), "set bonus = setJourney x set level")

	# new relics feed their stats
	g.state.relics = [5, 7]; g.state.relicLv = {}
	check(is_equal_approx(g.boss_time(), g.tune("bossTime") + g.frost_bonus() + g.tune("relicTime")), "hourglass adds boss time")
	check(is_equal_approx(g.crit_chance(), g.tune("critChance") + g.tune("relicCrit")), "abyss eye adds crit chance")

	# sources: tower floor relics, weekday relic, shards in rewards
	g.state = g.fresh_run()
	g.state.tower = int(g.tune("relicTowerFloor"))
	g.state.mode = "tower"; g.state.ret = {"stage": 1, "kills": 0, "farming": false}
	var sh0: int = g.state.shards
	g.win_tower()
	check(g.has_relic(5), "tower floor relicTowerFloor gives the hourglass")
	check(g.state.shards > sh0, "tower win gives shards")
	check(not g.has_relic(8), "sceptre waits for relicTowerFloor2")
	g.state.mode = "wday"; g.state.ret = {"stage": 1, "kills": 0, "farming": false}
	g.win_wday()
	check(g.has_relic(6) and g.state.wdayWins == 1, "first weekday win gives the mimic tooth")
	check(g.boss_shards(10) == int(g.tune("shardBoss")), "chapter boss shards")
	var abyss10: int = g.last_story_stage() + 10 * int(g.tune("shardAbyssStep")) / 10
	check(g.boss_shards(abyss10) > int(g.tune("shardBoss")), "abyss bosses give more shards")

	# kept through rebirth
	var kept: Dictionary = g.fresh_run({"shards": 7, "relicLv": {"0": 5}})
	check(kept.shards == 7 and kept.relicLv == {"0": 5}, "shards and relic levels kept through rebirth")
	print("relic upgrades: %d failed" % fails)
	g.free()
	quit(1 if fails else 0)

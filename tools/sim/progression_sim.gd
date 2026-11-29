## Balance simulation: a bot plays the real game rules (src/core/game_state.gd) headless and logs
## how long progression takes. It observes; it does not judge — read the log against the goals.
## Run: godot --headless --path . -s res://tools/sim/progression_sim.gd -- [hours] [taps_per_sec] [out.md] [key=value ...]
## Example: ... -- 24 2 res://production/qa/balance-sim.md hpGrowth=1.45   (key=value overrides balance.json for this run)
## The bot buys the cheapest hero level, evolves, equips better gear, merges, upgrades skills and
## spirits, retries bosses, runs the crypt/tower/weekday dungeon, expeditions, hatches eggs,
## levels relics, claims quests, and rebirths when this run has not gone further for STUCK_MIN minutes.
extends SceneTree

const DT := 0.1
const THINK := 1.0           # seconds between bot decisions
const STUCK_MIN := 10.0       # rebirth after this many minutes without a new best stage (if embers > 0)
const RETRY_BOSS := 25.0      # seconds of farming before retrying a boss

var g
var trial_t := -1000.0     # last promotion attempt (a failed trial waits 5 minutes)
var log_lines: Array[String] = []
var events: Array = []

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var hours := float(args[0]) if args.size() > 0 else 12.0
	var tps := float(args[1]) if args.size() > 1 else 2.0
	var out: String = args[2] if args.size() > 2 else "res://production/qa/balance-sim.md"
	g = load("res://src/core/game_state.gd").new()
	g.load_balance()
	for a in args.slice(3):
		if "=" in a: g.balance[a.get_slice("=", 0)] = float(a.get_slice("=", 1))
	g.rng.seed = int(g.balance.get("simSeed", 12345))   # simSeed=N on the command line varies the luck
	g.state = g.fresh_run()
	g.state.tut = 99
	g.spawn_enemy(true)
	var hx := func(id): return 176.0
	var t := 0.0; var think := 0.0; var tap_acc := 0.0
	var last_best := 1; var best_t := 0.0; var farm_t := 0.0
	var seen := {}
	var snap_every := 600.0; var next_snap := 0.0
	var end := hours * 3600.0
	_row("| 시간 | 최고 | 현재 | 환생 | 잿불 | 서열 | 유물 | 조각 | 펫(알) | 탑 | 영웅 Lv (카/리/엘/노) | 별 | 초당 피해 |")
	_row("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
	while t < end:
		g.clock_skew += DT
		g.step(DT, hx, 272.0)
		tap_acc += tps * DT
		while tap_acc >= 1.0:
			tap_acc -= 1.0
			if g.targetable(): g.tap_attack(272.0)
		g.state.storyQ = []
		t += DT; think += DT
		if g.state.farming: farm_t += DT
		if think >= THINK:
			think = 0.0
			_bot(farm_t)
			if g.state.farming and farm_t > RETRY_BOSS:
				g.challenge_boss(); farm_t = 0.0
			if g.state.maxStage > last_best:   # progress in this run (resets on rebirth)
				last_best = g.state.maxStage; best_t = t
			# rebirth when stuck
			if (t - best_t) > STUCK_MIN * 60.0 and g.state.mode == "stage" and g.embers_for(g.state.maxStage) > 0:
				var gain: int = g.embers_for(g.state.maxStage)
				g.state.confirm = 0.0; g.rebirth(); g.rebirth()
				_event(t, "환생 %d회 (잿불 +%d, 최고 %s)" % [g.state.rebirths, gain, g.stage_label(g.state.bestStage)])
				best_t = t; last_best = g.state.maxStage
			_milestones(t, seen)
		if t >= next_snap:
			next_snap += snap_every
			_snapshot(t)
	_snapshot(t)
	var md := "# 밸런스 시뮬레이션 (%s시간, 탭 %s회/초)\n\n봇이 실제 게임 규칙으로 플레이한 기록. 판단 없이 관찰만 남긴다.\n\n## 주요 사건\n\n" % [str(hours), str(tps)]
	for e in events: md += "- %s — %s\n" % [_hms(e[0]), e[1]]
	md += "\n## 10분마다 상태\n\n" + "\n".join(log_lines) + "\n"
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(md); f.close()
	print(md)
	var summary := []
	for e in events:
		if e[1].begins_with("도달") or e[1].begins_with("환생"): summary.append("%s %s" % [_hms(e[0]), e[1]])
	print("SUMMARY: " + " | ".join(summary))
	g.free()
	quit()

func _bot(farm_t: float) -> void:
	var s: Dictionary = g.state
	# heroes: cheapest level first
	for k in 60:
		var best := -1; var bc := INF
		for i in g.HEROES.size():
			var c: float = g.hero_cost(g.HEROES[i])
			if c < bc: bc = c; best = i
		if best < 0 or s.gold < bc: break
		g.buy_hero(best)
	for i in g.HEROES.size():
		if g.can_evolve(g.HEROES[i].id): g.evolve(i)
	# gear
	if s.drop != null:
		var cur = s.gear[s.drop.slot]
		if cur == null or s.drop.pct > g.gear_pct(s.drop.slot): g.equip_drop()
		else: g.store_drop()
	for slot in ["weapon", "armor"]:
		if g.merge_target(slot) >= 0: g.merge(slot)
	# stones: gear first, then spirits
	for slot in ["weapon", "armor"]:
		var gg = s.gear[slot]
		if gg != null and gg.plus < g.tune("enhMax") and s.stones >= g.enh_cost(gg): g.enhance(slot)
	for sp in g.SPIRITS:
		if g.spirit_lv(sp.id) > 0 and s.stones >= g.spirit_cost(sp.id) * 2: g.upgrade_spirit(sp.id)
	if s.spirit == null:
		for sp in g.SPIRITS:
			if g.spirit_lv(sp.id) > 0: s.spirit = sp.id
	# skills
	for i in g.slots_open():
		var id = s.slots[i]
		if id != null and s.scrolls >= int(s.skillLv.get(id, 1)): g.upgrade_skill(id)
	for sk in g.SKILLS:
		if g.skill_unlocked(sk) and not s.slots.has(sk.id):
			for i in g.slots_open():
				if s.slots[i] == null: s.slots[i] = sk.id; break
	# side content (only from the road)
	if s.mode == "stage" and not (s.enemy != null and s.enemy.boss):
		if s.rank + 1 < g.RANKS.size() and s.bestStage >= g.rank_req(s.rank + 1) and s.t - trial_t > 300.0:
			trial_t = s.t; g.start_trial()
		elif s.keys > 0: g.enter_dungeon()
		elif s.wdayTickets > 0: g.enter_wday()
		elif int(s.t) % 120 == 0: g.enter_tower()
	for e in g.EXPEDS:
		if g.exped_left(e.id) == 0.0: g.claim_exped(e.id)
		elif g.exped_left(e.id) < 0 and g.exped_open(e) and g.exped_busy() < int(g.tune("expedSlots")): g.start_exped(e.id)
	while s.eggs > 0: g.hatch()
	if s.pet == null:
		for p in g.PETS:
			if g.pet_lv(p.id) > 0: s.pet = p.id
	for k in 5:
		var best := -1; var bc := 1 << 30
		for i in g.RELICS.size():
			if g.relic_can_up(i) and g.relic_cost(i) < bc: bc = g.relic_cost(i); best = i
		if best < 0: break
		g.upgrade_relic(best)
	for i in g.DAILY.size(): g.claim_daily(i)
	g.claim_daily_bonus()
	g.claim_attend()
	for a in g.ACH: g.claim_ach(a.id)

func _milestones(t: float, seen: Dictionary) -> void:
	var s: Dictionary = g.state
	for i in s.relics:
		if not seen.has("r%d" % i): seen["r%d" % i] = true; _event(t, "유물 획득: %s" % g.RELICS[i].name)
	if not seen.has("rank%d" % s.rank) and s.rank > 0: seen["rank%d" % s.rank] = true; _event(t, "승급: %s" % g.RANKS[s.rank])
	for p in g.PETS:
		if g.pet_lv(p.id) > 0 and not seen.has(p.id): seen[p.id] = true; _event(t, "펫: %s" % p.name)
	for h in ["archer", "cleric", "pyro"]:
		if s.lv[h] > 0 and not seen.has(h): seen[h] = true; _event(t, "합류: %s" % h)
	var ch: int = g.chapter_of(s.bestStage) if not g.is_abyss(s.bestStage) else 6
	if not seen.has("ch%d" % ch): seen["ch%d" % ch] = true; _event(t, "도달: %s" % g.stage_label(s.bestStage))
	for k in [10, 20, 30]:
		if s.tower > k and not seen.has("tw%d" % k): seen["tw%d" % k] = true; _event(t, "시련의 탑 %d층 돌파" % k)

func _snapshot(t: float) -> void:
	var s: Dictionary = g.state
	var lv := "%d/%d/%d/%d" % [s.lv.knight, s.lv.archer, s.lv.cleric, s.lv.pyro]
	var st := "%d/%d/%d/%d" % [s.stars.knight, s.stars.archer, s.stars.cleric, s.stars.pyro]
	var rl := 0
	for i in g.RELICS.size(): rl += g.relic_lv(i)
	var pets := 0
	for p in g.PETS: pets += g.pet_lv(p.id)
	_row("| %s | %s | %s | %d | %d | %s | %d개 (Lv합 %d) | %d | %d (%d) | %d | %s | %s | %s |" % [_hms(t), g.stage_label(s.bestStage), g.stage_label(s.stage), s.rebirths, s.embers,
		g.RANKS[s.rank], s.relics.size(), rl, s.shards, pets, s.eggs, s.tower, lv, st, g.fmt(g.total_dps())])

func _event(t: float, msg: String) -> void: events.append([t, msg])
func _row(r: String) -> void: log_lines.append(r)
func _hms(t: float) -> String: return "%d:%02d" % [int(t / 3600), int(fmod(t, 3600) / 60)]

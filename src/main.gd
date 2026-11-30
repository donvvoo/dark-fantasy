## The one scene of 검만 휘둘렀더니, 마왕을 베었다?!: draws the road, the party and the panels at
## 360x640 real pixels, turns taps and keys into requests to `Game`, plays the
## sounds `Game` asks for, and saves on Android pause, back and close.
## Rules live in src/core/game_state.gd; this script only reads them.
extends Node2D

const W := 360
const H := 640
const STEP := 1.0 / 60.0
const HUD_H := 40
const FIELD_B := 330
const PANEL_Y := 358
const TAB_Y := 584
const GROUND_Y := 300

## Two palettes: DARK for text on the navy bars and the battlefield, PANEL for text on the cream
## panels. `PAL` points at whichever is in use; _draw_panel and the popups switch it.
const PAL_DARK := {
	"ink": Color("fff3dc"), "muted": Color("c8cce8"), "dim": Color("8a90b8"), "torch": Color("ff9a3c"), "torch_hi": Color("ffd27a"),
	"gold": Color("ffd45a"), "threat": Color("ff5a5a"), "ember": Color("ff6a2a"), "holy": Color("ffe9a6"), "gem": Color("7ac8ff"),
	"soul": Color("d09cff"), "scroll": Color("f0dcb0"), "wood": Color("2a2f5a"), "wood_hi": Color("3c4478"), "wood_dk": Color("1c1f3c"),
	"trim": Color("e6b446"), "trim_hi": Color("ffe282"), "leather": Color("222446"), "leather_hi": Color("2e3462"), "good": Color("8ee27a"),
	"black": Color("141428"),
}
const PAL_PANEL := {
	"ink": Color("222446"), "muted": Color("5a5470"), "dim": Color("9a90a4"), "torch": Color("e0761a"), "torch_hi": Color("c8601a"),
	"gold": Color("b8800c"), "threat": Color("d03030"), "ember": Color("e0561a"), "holy": Color("c89a1a"), "gem": Color("2a78c8"),
	"soul": Color("8a4ad0"), "scroll": Color("8a6a40"), "wood": Color("2a2f5a"), "wood_hi": Color("3c4478"), "wood_dk": Color("1c1f3c"),
	"trim": Color("c89a3a"), "trim_hi": Color("a86a10"), "leather": Color("f7ecd2"), "leather_hi": Color("fbf3df"), "good": Color("2f8f3a"),
	"black": Color("222446"),
}
var PAL: Dictionary = PAL_DARK
const TABS := [["party", "파티", "helm"], ["skill", "스킬", "book"], ["gear", "장비", "sword"], ["adv", "모험", "door"], ["quest", "임무", "scroll"], ["rebirth", "환생", "flame"]]
const BM := {
	"coin": ["..kkkkk..", ".kyyyyyk.", "kywwyyyok", "kywyyyyok", "kyyyyyyok", "kyyyyyyok", "kyyyyyook", ".koooook.", "..kkkkk.."],
	"flame": ["...r....", "...rr...", "..rrr...", "..rorr..", ".rroorr.", ".rooyor.", "rroyyorr", "rooyyyor", "rooywyor", ".rooyor.", "..rrrr.."],
	"sword": ["..........kk", ".........kwk", "........kwsk", ".......kwsk.", "......kwsk..", ".....kwsk...", ".bb.kwsk....", "..bbwsk.....", "...bbk......", "..hkbb......", ".hh..b......", "hh.........."],
	"armor": [".kkk....kkk.", "kcwck..kccck", "kcwcckkcccck", "kcccccccccck", ".kcwccccccck", ".kcwcccccck", "..kcwccccck", "..kccccccck", "...kccccck", "....kccck", ".....kck", "......k"],
	"speaker": ["....k", "...kk", "kkkkk", "kkkkk", "kkkkk", "kkkkk", "...kk", "....k"],
	"waves": ["..w.", "...w", "w..w", ".w.w", ".w.w", "w..w", "...w", "..w."],
	"cross": ["x...x", ".x.x.", "..x..", ".x.x.", "x...x"],
	"gem": ["..kkk..", ".kbwbk.", "kbbwbbk", "kbbbbbk", ".kbbbk.", "..kbk..", "...k..."],
	"scroll": [".kkkkkk.", "kppppppk", "kplllppk", "kppppppk", "kplllppk", "kppppppk", ".kkkkkk."],
	"soul": ["...k...", "..kpk..", ".kpwpk.", "kppwppk", "kpppppk", "kpppppk", ".kpppk.", "..kkk.."],
	"key": [".kkk.....", "kyyyk....", "ky.ykkkkk", "kyyyyyyyk", ".kkk.kyk.", "......k.."],
	"star": ["..y..", ".yyy.", "yyyyy", ".yyy.", ".y.y."],
	"helm": ["..kkkkk..", ".ksswssk.", "kssswsssk", "ksssssssk", "kskkkkksk", "kskrrrksk", "ksskkkssk", ".kssssk..", "..kkkk..."],
	"book": ["kkkkkkkk.", "krrrrrrkk", "krryyrrkw", "krrrrrrkw", "krryyrrkw", "krrrrrrkw", "kkkkkkkkw", ".wwwwwwww"],
	"door": ["..kkkkk..", ".kgggggk.", "kgkkkkkgk", "kgkdddkgk", "kgkdddkgk", "kgkdddkgk", "kgkddykgk", "kgkdddkgk", "kgkkkkkgk", "kkkkkkkkk"],
	"crown": ["y...y...y", "yy.yyy.yy", "yyyyyyyyy", "yryybyyry", "yyyyyyyyy"],
}
var ICON_PAL := {
	"coin": {"k": Color("4a2e08"), "y": Color("f6c453"), "w": Color("fff2b0"), "o": Color("b97f1c")},
	"gem": {"k": Color("0b1630"), "b": Color("5fb6ff"), "w": Color("d8efff")},
	"scroll": {"k": Color("3a2510"), "p": Color("e8d3a8"), "l": Color("8a6a40")},
	"soul": {"k": Color("2a0f40"), "p": Color("c084ff"), "w": Color("f0d8ff")},
	"key": {"k": Color("3a2508"), "y": Color("f6c453")}, "star": {"y": Color("ffe08a")},
	"helm": {"k": Color("120f12"), "s": Color("b8bcc8"), "w": Color.WHITE, "r": Color("e04848")},
	"book": {"k": Color("1a0c08"), "r": Color("8e2a2a"), "y": Color("ffe08a"), "w": Color("e8d3a8")},
	"door": {"k": Color("0c0a10"), "g": Color("8a8494"), "d": Color("24183a"), "y": Color("f6c453")},
	"crown": {"y": Color("ffe08a"), "r": Color("e04848"), "b": Color("5fb6ff")},
	"sword": {"k": Color("120f12"), "w": Color.WHITE, "s": Color("c8ccd8"), "b": Color("9a7a44"), "h": Color("5a3c22")},
	"flame": {"r": Color("ff6a2a"), "o": Color("ff9a3c"), "y": Color("ffd27a"), "w": Color("fff6d8")},
}

var px: PixelDraw
var scene := "title"
var acc := 0.0
var muted := false
var toast := {}
## Rings and slashes where the player tapped the field (presentation only).
var tap_fx := []
## The comic on screen: {id, panels, shown (panels revealed), t (seconds since the last reveal)}.
var comic := {}
## Fade to black and back when the road enters a new zone (seconds: in, hold, out).
const FADE_IN := 0.55
const FADE_HOLD := 0.25
const FADE_OUT := 0.6
var fade := {}
var last_zone := -1
var pop := {}
## Popups waiting their turn (one shows at a time).
var pop_q: Array = []
var players: Array[AudioStreamPlayer] = []
var sounds := {}
var buttons_cache: Array = []

# ---- Lifecycle ----------------------------------------------------------------------------

func _ready() -> void:
	px = PixelDraw.new(self)
	get_tree().set_auto_accept_quit(false)
	get_tree().set_quit_on_go_back(false)
	Game.toasted.connect(func(m, c): toast = {"msg": m, "color": c, "t": 2.2})
	Game.popped.connect(func(t, l, c):
		var p := {"title": t, "lines": l, "color": c, "t": 3.2}
		if pop.is_empty(): pop = p
		else: pop_q.append(p))
	Game.sound.connect(_play)
	Game.results_reached.connect(func(): scene = "results")
	_build_sounds()
	_load_settings()
	_load_fx()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if scene in ["play", "pause"]: Game.save()
		NOTIFICATION_WM_CLOSE_REQUEST:
			if scene in ["play", "pause"]: Game.save()
			get_tree().quit()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			# Android back: play pauses, pause saves and quits, other screens step back.
			if scene == "play": scene = "pause"
			elif scene == "pause" and settings_view != "main": settings_view = "main"
			elif scene == "pause":
				Game.save()
				get_tree().quit()
			elif scene == "results": scene = "play"

func _process(delta: float) -> void:
	acc += minf(delta, 0.25)
	while acc >= STEP:
		acc -= STEP
		_update(STEP)
	queue_redraw()

func _update(dt: float) -> void:
	_update_bgm(dt)
	if reset_confirm > 0: reset_confirm -= dt
	if scene == "play" and Game.state.hitstop >= Game.tune("hitstopUlt") and last_stop < Game.tune("hitstopUlt"): _buzz(40)
	if scene == "play": last_stop = Game.state.hitstop
	if toast.has("t"):
		toast.t -= dt
		if toast.t <= 0: toast = {}
	if pop.has("t"):
		pop.t -= dt
		if pop.t <= 0: pop = pop_q.pop_front() if not pop_q.is_empty() else {}
	for f in tap_fx: f.t += dt
	tap_fx = tap_fx.filter(func(f): return f.t < 0.25)
	if comic.has("t"): comic.t += dt
	if fade.has("t"):
		fade.t += dt
		if fade.t > FADE_IN + FADE_HOLD + FADE_OUT: fade = {}
	if scene == "play" and Game.state.mode == "stage":
		var z := Game.zone_index(Game.state.stage)
		if last_zone >= 0 and z != last_zone: fade = {"t": 0.0}   # a new zone: fade to black and back
		last_zone = z
	if scene == "play" and fade.is_empty() and not Game.state.storyQ.is_empty() and Game.state.away == null:
		_open_comic(Game.state.storyQ.pop_front())
	if scene == "play":
		var s := Game.state
		s.shake = maxf(0.0, s.shake - dt * 28.0)
		if s.hitstop > 0: s.hitstop -= dt     # hit stop: the world holds for a few frames
		else: Game.step(dt, hero_x, enemy_x())

# ---- Input ----------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_tap(event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		_key(event.keycode)

func _tap(p: Vector2) -> void:
	match scene:
		"title":
			if p.y > 572 and Game.has_save(): Game.reset()
			elif not Game.continue_save(): Game.reset()
			scene = "play"
			_play("click")
		"pause": _settings_tap(p)
		"map": scene = "play"
		"comic": _comic_tap(p)
		"results": scene = "play"
		"play":
			var s := Game.state
			if s.away != null:
				Game.claim_away()
				return
			var b := _hit(p)
			if not b.is_empty(): _press(b.id)
			elif p.y > HUD_H and p.y < FIELD_B:
				Game.tap_attack(enemy_x())
				tap_fx.append({"p": p, "t": 0.0})

func _key(k: int) -> void:
	if scene != "play":
		if k in [KEY_ENTER, KEY_SPACE]: _tap(Vector2(W / 2, 300))
		elif k in [KEY_P, KEY_ESCAPE] and scene == "pause": scene = "play"
		return
	var s := Game.state
	if s.away != null:
		Game.claim_away()
		return
	match k:
		KEY_SPACE: Game.tap_attack(enemy_x())
		KEY_1, KEY_2, KEY_3, KEY_4:
			s.tab = "party"
			Game.buy_hero(k - KEY_1)
		KEY_Q: s.tab = "party"
		KEY_W: s.tab = "skill"
		KEY_E: s.tab = "gear"
		KEY_A: s.tab = "adv"
		KEY_F: s.tab = "quest"
		KEY_S: s.tab = "rebirth"
		KEY_Z, KEY_X, KEY_C:
			var i := [KEY_Z, KEY_X, KEY_C].find(k)
			if s.tab == "gear" and s.drop != null and i < 2:
				if i == 0: Game.equip_drop()
				else: Game.store_drop()
			elif s.slots[i] != null: Game.cast_skill(s.slots[i], enemy_x())
		KEY_B: Game.challenge_boss()
		KEY_D: Game.enter_dungeon()
		KEY_G: Game.start_trial()
		KEY_R: if s.tab == "rebirth": Game.rebirth()
		KEY_P, KEY_ESCAPE: scene = "pause"
		KEY_M: muted = not muted

func _hit(p: Vector2) -> Dictionary:
	var bs := buttons()
	for i in range(bs.size() - 1, -1, -1):
		var b: Dictionary = bs[i]
		if Rect2(b.x, b.y, b.w, b.h).has_point(p): return b
	return {}

func _press(id: String) -> void:
	var parts := id.split(":")
	var k := parts[0]
	var v := parts[1] if parts.size() > 1 else ""
	var s := Game.state
	match k:
		"pause": scene = "pause"
		"map": scene = "map"
		"ult": Game.fire_ult(v, enemy_x())
		"mute":
			muted = not muted
			_save_settings()
		"boss": Game.challenge_boss()
		"leave": Game.leave_mode(false)
		"tutok": Game.tut_ack()
		"tutskip": Game.tut_skip()
		"auto": s.autoSkill = not s.autoSkill
		"cast":
			var id2 = s.slots[int(v)]
			if id2 != null: Game.cast_skill(id2, enemy_x())
		"tab":
			s.tab = v
			_play("click")
		"buy": Game.buy_hero(int(v))
		"evo": Game.evolve(int(v))
		"sel": s.selSkill = v
		"equipsk": Game.equip_skill(s.selSkill)
		"upsk": Game.upgrade_skill(s.selSkill)
		"enh": Game.enhance(v)
		"equip": Game.equip_drop()
		"store": Game.store_drop()
		"merge": Game.merge(v)
		"dungeon": Game.enter_dungeon()
		"wday": Game.enter_wday()
		"tower": Game.enter_tower()
		"av": s.advView = v
		"hatch": Game.hatch()
		"rl": s.relicSel = int(v)
		"rlup": Game.upgrade_relic(s.relicSel)
		"pet": Game.set_pet(v)
		"ex": Game.claim_exped(v) if Game.exped_left(v) == 0.0 else Game.start_exped(v)
		"trial": Game.start_trial()
		"spirit":
			if Game.spirit_lv(v) > 0: s.spirit = v
		"spup": Game.upgrade_spirit(v)
		"rebirth": Game.rebirth()
		"qv": s.questView = v
		"qd": Game.claim_daily(int(v))
		"qbonus": Game.claim_daily_bonus()
		"qa": Game.claim_ach(v)
		"qatt": Game.claim_attend()

# ---- Layout ---------------------------------------------------------------------------------

func hero_order() -> Array:
	var out := []
	for h in Game.HEROES:
		if Game.state.lv[h.id] > 0: out.append(h.id)
	return out

func hero_x(id: String) -> float:
	var i := hero_order().find(id)
	return 176.0 if i <= 0 else 176.0 - 12.0 - i * 44.0

func enemy_x() -> float:
	var e = Game.state.enemy
	var base := 280.0 if (e != null and e.boss) else 272.0
	return base + (e.x * 120.0 if e != null else 0.0)

func buttons() -> Array:
	var s := Game.state
	var b := []
	b.append({"id": "pause", "x": W - 34, "y": 6, "w": 28, "h": 28})
	if Game.state.mode == "stage": b.append({"id": "map", "x": 136, "y": 2, "w": 100, "h": 36})
	for h in Game.HEROES:
		if Game.ult_ready(h.id): b.append({"id": "ult:" + h.id, "x": hero_x(h.id) - 20, "y": GROUND_Y - 96, "w": 40, "h": 100})
	b.append({"id": "mute", "x": W - 66, "y": 6, "w": 28, "h": 28})
	for i in 3: b.append({"id": "cast:%d" % i, "x": 8 + i * 42, "y": HUD_H + 6, "w": 38, "h": 38})
	b.append({"id": "auto", "x": 134, "y": HUD_H + 12, "w": 40, "h": 26})
	if s.farming and s.mode == "stage": b.append({"id": "boss", "x": W - 112, "y": HUD_H + 8, "w": 104, "h": 32})
	if s.mode != "stage": b.append({"id": "leave", "x": W - 82, "y": HUD_H + 8, "w": 74, "h": 30})
	for i in TABS.size(): b.append({"id": "tab:" + TABS[i][0], "label": TABS[i][1], "icon": TABS[i][2], "x": i * 60, "y": TAB_Y, "w": 60, "h": H - TAB_Y})
	var P := PANEL_Y
	match s.tab:
		"party":
			for i in Game.HEROES.size():
				var h: Dictionary = Game.HEROES[i]
				var y := P + 4 + i * 56
				b.append({"id": "buy:%d" % i, "x": W - 104, "y": y + 7, "w": 96, "h": 42})
				if s.lv[h.id] >= Game.evo_need(h.id).lv and int(s.stars[h.id]) < 5:
					b.append({"id": "evo:%d" % i, "x": W - 164, "y": y + 7, "w": 56, "h": 42})
		"skill":
			for i in Game.SKILLS.size():
				b.append({"id": "sel:" + Game.SKILLS[i].id, "x": 8 + (i % 3) * 116, "y": P + 6 + (i / 3) * 58, "w": 112, "h": 54})
			b.append({"id": "equipsk", "x": 14, "y": P + 180, "w": 160, "h": 38})
			b.append({"id": "upsk", "x": 186, "y": P + 180, "w": 160, "h": 38})
		"gear":
			for i in 2: b.append({"id": "enh:" + ["weapon", "armor"][i], "x": 14 + i * 174, "y": P + 54, "w": 158, "h": 30})
			if s.drop != null:
				b.append({"id": "equip", "x": W - 152, "y": P + 104, "w": 68, "h": 38})
				b.append({"id": "store", "x": W - 80, "y": P + 104, "w": 68, "h": 38})
			for i in 2: b.append({"id": "merge:" + ["weapon", "armor"][i], "x": W - 122, "y": P + 162 + i * 30, "w": 110, "h": 28})
		"adv":
			var views := [["dungeon", "던전·탑"], ["exped", "원정"], ["pet", "펫"], ["relic", "유물"], ["rank", "승급·정령"]]
			for i in 5: b.append({"id": "av:" + views[i][0], "label": views[i][1], "x": 8 + i * 69, "y": P + 6, "w": 65, "h": 24})
			if s.get("advView", "dungeon") == "pet":
				b.append({"id": "hatch", "x": W - 96, "y": P + 40, "w": 86, "h": 36})
				for i in Game.PETS.size(): b.append({"id": "pet:" + Game.PETS[i].id, "x": 8 + (i % 2) * 174, "y": P + 82 + (i / 2) * 48, "w": 170, "h": 44})
			elif s.get("advView", "dungeon") == "relic":
				for i in Game.RELICS.size(): b.append({"id": "rl:%d" % i, "x": 8 + (i % 3) * 44, "y": P + 36 + (i / 3) * 44, "w": 42, "h": 42})
				b.append({"id": "rlup", "x": W - 110, "y": P + 128, "w": 100, "h": 38})
			elif s.get("advView", "dungeon") == "exped":
				for i in Game.EXPEDS.size(): b.append({"id": "ex:" + Game.EXPEDS[i].id, "x": W - 96, "y": P + 39 + i * 47, "w": 86, "h": 38})
			elif s.get("advView", "dungeon") == "dungeon":
				for i in 3: b.append({"id": ["dungeon", "wday", "tower"][i], "x": W - 98, "y": P + 42 + i * 62, "w": 88, "h": 46})
			else:
				b.append({"id": "trial", "x": W - 98, "y": P + 44, "w": 88, "h": 44})
				for i in Game.SPIRITS.size():
					var sp: Dictionary = Game.SPIRITS[i]
					b.append({"id": "spirit:" + sp.id, "x": 8 + i * 116, "y": P + 104, "w": 112, "h": 50})
					b.append({"id": "spup:" + sp.id, "x": 12 + i * 116, "y": P + 154, "w": 104, "h": 26})
		"rebirth":
			b.append({"id": "rebirth", "x": 40, "y": P + 166, "w": W - 80, "h": 48})
		"quest":
			var views := [["daily", "일일 임무"], ["ach", "업적"], ["attend", "출석"]]
			for i in 3: b.append({"id": "qv:" + views[i][0], "label": views[i][1], "x": 8 + i * 116, "y": P + 6, "w": 112, "h": 24})
			if s.questView == "daily":
				for i in Game.DAILY.size(): b.append({"id": "qd:%d" % i, "x": W - 80, "y": P + 36 + i * 31, "w": 70, "h": 28})
				b.append({"id": "qbonus", "x": W - 80, "y": P + 191, "w": 70, "h": 28})
			elif s.questView == "ach":
				for i in Game.ACH.size(): b.append({"id": "qa:" + Game.ACH[i].id, "x": W - 80, "y": P + 36 + i * 31, "w": 70, "h": 28})
			else:
				b.append({"id": "qatt", "x": 60, "y": P + 186, "w": W - 120, "h": 34})
	var tb := _tut_box()
	if not tb.is_empty():   # the guide box sits on top of everything
		b.append({"id": "tutok", "x": tb.x, "y": tb.y, "w": tb.w, "h": tb.h})
		if not tb.step.get("ack", false): b.append({"id": "tutskip", "x": tb.x + tb.w - 70, "y": tb.y + tb.h - 18, "w": 70, "h": 18})
	return b

# ---- Tutorial guide ---------------------------------------------------------------------------

## The tutorial step to show now, or {} (none, or something else holds the screen).
func _tut_show() -> Dictionary:
	var s := Game.state
	if scene != "play" or s.away != null or not fade.is_empty(): return {}
	var st := Game.tut_step()
	if st.is_empty() or not Game.tut_when(st.id): return {}
	return st

## Where the hand points for a step: the button itself, or first the tab (and sub-tab) it lives on.
func _tut_target(st: Dictionary) -> Rect2:
	var s := Game.state
	var id: String = st.target
	match id:
		"field": return Rect2(enemy_x() - 28, GROUND_Y - 76, 56, 80)
		"bossbar": return Rect2(4, FIELD_B + 2, W - 8, 14)
	if id.begins_with("buy:") and s.tab != "party": id = "tab:party"
	elif id == "equip" and s.tab != "gear": id = "tab:gear"
	elif id == "rebirth" and s.tab != "rebirth": id = "tab:rebirth"
	elif id == "dungeon":
		if s.tab != "adv": id = "tab:adv"
		elif s.get("advView", "dungeon") != "dungeon": id = "av:dungeon"
	var b := _btn(id)
	return Rect2() if b.is_empty() else Rect2(b.x, b.y, b.w, b.h)

## The guide box: over the panel when the hand points into the field, else just under the HUD.
func _tut_box() -> Dictionary:
	var st := _tut_show()
	if st.is_empty(): return {}
	var r := _tut_target(st)
	if r.size == Vector2.ZERO: return {}
	var y := PANEL_Y + 6 if r.position.y < FIELD_B else HUD_H + 52
	return {"x": 8, "y": y, "w": W - 16, "h": 52, "step": st, "target": r}

func _draw_tutorial() -> void:
	var tb := _tut_box()
	if tb.is_empty(): return
	var st: Dictionary = tb.step
	var r: Rect2 = tb.target
	var t: float = Game.state.t
	# pulsing frame around the target
	var a := 0.55 + 0.45 * sin(t * 6.0)
	var c := Color(1.0, 0.86, 0.35, a)
	var g := r.grow(2 + roundi(sin(t * 6.0)))
	for k in 2:   # dark rim, then the bright pulsing frame inside it
		var cc := Color(0.1, 0.06, 0.12, 0.8) if k == 0 else c
		var q := g.grow(1) if k == 0 else g
		var th := 5 if k == 0 else 3
		px.rect(q.position.x, q.position.y, q.size.x, th, cc); px.rect(q.position.x, q.end.y - th, q.size.x, th, cc)
		px.rect(q.position.x, q.position.y, th, q.size.y, cc); px.rect(q.end.x - th, q.position.y, th, q.size.y, cc)
	# the pointing hand, bobbing toward the target from below (or above, near the bottom tabs)
	var up := r.end.y + 36 > H
	var bob := roundi(sin(t * 7.0) * 3.0)
	var hx := r.get_center().x - 8
	var hy := (r.position.y - 34 - bob) if up else (r.end.y - 6 + bob)
	px.bitmap(HAND_DOWN if up else HAND_UP, hx, hy, HAND_PAL, 2)
	# the guide box
	card(tb.x, tb.y, tb.w, tb.h, PAL_PANEL.trim, Color("fff3d0"))
	px.rect(tb.x + 4, tb.y + 5, 42, 42, PAL_PANEL.black)
	px.portrait(Game.hero_sprite(st.who), tb.x + 5, tb.y + 6, false)
	var lines: PackedStringArray = String(st.say).split("\n")
	for i in lines.size(): px.text(lines[i], tb.x + 54, tb.y + 14 + i * 15, 11, PAL_PANEL.ink, "left", false)
	px.text(("확인 ▶" if st.get("ack", false) else "건너뛰기"), tb.x + tb.w - 8, tb.y + tb.h - 9, 11, PAL_PANEL.trim_hi if st.get("ack", false) else PAL_PANEL.muted, "right", st.get("ack", false))

## A small pointing hand (12x16), finger up; flipped for pointing down.
const HAND_UP := [
	"....kk......",
	"...kwwk.....",
	"...kwwk.....",
	"...kwwk.....",
	"...kwwkkk...",
	"...kwwkwwkk.",
	".kkkwwkwwkwk",
	"kwwkwwwwwkwk",
	"kwwwwwwwwwwk",
	".kwwwwwwwwwk",
	".kwwwwwwwwwk",
	"..kwwwwwwwk.",
	"..kwwwwwwwk.",
	"...kwwwwwk..",
	"...kssssk...",
	"....kkkk....",
]
var HAND_DOWN: Array = _flipped(HAND_UP)
static func _flipped(rows: Array) -> Array:
	var r := rows.duplicate()
	r.reverse()
	return r
const HAND_PAL := {"k": Color("2a1e30"), "w": Color("fff6e6"), "s": Color("f2c48a")}

func _btn(id: String) -> Dictionary:
	for b in buttons_cache:
		if b.id == id: return b
	return {}

# ---- Sound: short synthesized tones, made once ---------------------------------------------

const SFX := {
	"tap": [760, 0.05, "square", 0.12], "crit": [980, 0.06, "square", 0.14], "swing": [300, 0.05, "square", 0.06],
	"arrow": [1200, 0.03, "triangle", 0.05], "holy": [880, 0.2, "sine", 0.08], "fire": [160, 0.25, "saw", 0.08],
	"kill": [520, 0.12, "triangle", 0.2], "kill_boss": [220, 0.3, "triangle", 0.25], "boss": [110, 0.5, "saw", 0.25],
	"fail": [90, 0.5, "saw", 0.25], "deny": [140, 0.08, "square", 0.1], "click": [400, 0.04, "square", 0.08],
	"buy": [660, 0.07, "square", 0.12], "join": [392, 0.3, "triangle", 0.25], "milestone": [784, 0.25, "triangle", 0.2],
	"drop": [880, 0.15, "square", 0.12], "equip": [700, 0.15, "triangle", 0.2], "enhance": [1046, 0.12, "triangle", 0.2], "upgrade": [1046, 0.12, "triangle", 0.2],
	"merge": [990, 0.2, "triangle", 0.2], "evolve": [880, 0.4, "triangle", 0.2], "reward": [1046, 0.25, "triangle", 0.2],
	"dungeon": [98, 0.6, "saw", 0.2], "trial": [196, 0.5, "square", 0.15], "rankup": [784, 0.5, "triangle", 0.2],
	"loot": [440, 0.2, "triangle", 0.25], "rebirth": [392, 0.8, "triangle", 0.2],
	"skill_slash": [220, 0.25, "saw", 0.2], "skill_rain": [1300, 0.15, "triangle", 0.1], "skill_sanct": [660, 0.6, "sine", 0.15],
	"skill_storm": [80, 0.6, "saw", 0.25], "skill_cry": [150, 0.4, "square", 0.2], "skill_gold": [1046, 0.3, "triangle", 0.15],
}

const SFX_DIR := "res://assets/audio/sfx/"
const BGM_DIR := "res://assets/audio/bgm/"
## Background music volume in dB (effects play at 0 dB).
const BGM_DB := -9.0

## Effects come from assets/audio/sfx/<name>.wav (made by tools/audio/sfx_synth.py); a beep stands in when a file is missing.
func _build_sounds() -> void:
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	for name in SFX:
		var d: Array = SFX[name]
		sounds[name] = _tone(d[0], d[1], d[2], d[3])
	for name in SFX.keys() + ["hatch", "page", "ult"]:
		if ResourceLoader.exists(SFX_DIR + name + ".wav"): sounds[name] = load(SFX_DIR + name + ".wav")
	bgm = AudioStreamPlayer.new()
	bgm.volume_db = BGM_DB
	add_child(bgm)

# ---- Settings (kept in user://settings.cfg, apart from the save, so a save reset keeps them) ----

const SETTINGS_PATH := "user://settings.cfg"
const COMIC_TITLES := {"intro": "프롤로그", "join_archer": "리라 합류", "join_cleric": "엘린 합류", "join_pyro": "노아 합류",
	"boss1": "1장 보스", "down1": "1장 결말", "boss2": "2장 보스", "down2": "2장 결말", "boss3": "3장 보스", "down3": "3장 결말",
	"boss4": "4장 보스", "down4": "4장 결말", "boss5": "마왕 등장", "down5": "마왕을 베다"}
## Volumes 0-10, vibration on boss kills and ultimates.
var bgm_vol := 7
var sfx_vol := 8
var vibrate := true
var settings_view := "main"   # "main" or "comics"
var reset_confirm := 0.0      # seconds left to tap "reset" a second time

func _bgm_db() -> float: return BGM_DB + linear_to_db(maxf(bgm_vol, 0.01) / 10.0)

func _load_settings() -> void:
	var c := ConfigFile.new()
	if c.load(SETTINGS_PATH) != OK: return
	bgm_vol = int(c.get_value("audio", "bgm", bgm_vol))
	sfx_vol = int(c.get_value("audio", "sfx", sfx_vol))
	muted = bool(c.get_value("audio", "muted", muted))
	vibrate = bool(c.get_value("feel", "vibrate", vibrate))

func _save_settings() -> void:
	var c := ConfigFile.new()
	c.set_value("audio", "bgm", bgm_vol)
	c.set_value("audio", "sfx", sfx_vol)
	c.set_value("audio", "muted", muted)
	c.set_value("feel", "vibrate", vibrate)
	c.save(SETTINGS_PATH)

## A short buzz on phones when vibration is on (boss kills, ultimates).
func _buzz(ms: int) -> void:
	if vibrate and OS.has_feature("mobile"): Input.vibrate_handheld(ms)

## The settings window's buttons (the pause screen).
func settings_buttons() -> Array:
	var b := []
	if settings_view == "comics":
		var ids: Array = COMIC_TITLES.keys()
		for i in ids.size():
			b.append({"id": "sc:" + ids[i], "x": 40 + (i % 2) * 144, "y": 136 + (i / 2) * 44, "w": 136, "h": 38})
		b.append({"id": "sback", "x": 100, "y": 464, "w": 160, "h": 40})
		return b
	for i in 2:
		var y := 152 + i * 50
		b.append({"id": "vol-:" + ["bgm", "sfx"][i], "x": 170, "y": y, "w": 36, "h": 34})
		b.append({"id": "vol+:" + ["bgm", "sfx"][i], "x": 286, "y": y, "w": 36, "h": 34})
	b.append({"id": "vib", "x": 170, "y": 252, "w": 152, "h": 34})
	b.append({"id": "stut", "x": 40, "y": 306, "w": 280, "h": 36})
	b.append({"id": "scomics", "x": 40, "y": 350, "w": 280, "h": 36})
	b.append({"id": "sreset", "x": 40, "y": 394, "w": 280, "h": 36})
	b.append({"id": "sresume", "x": 80, "y": 456, "w": 200, "h": 44})
	return b

func _settings_tap(p: Vector2) -> void:
	for b in settings_buttons():
		if not Rect2(b.x, b.y, b.w, b.h).has_point(p): continue
		var parts: PackedStringArray = String(b.id).split(":")
		var v := parts[1] if parts.size() > 1 else ""
		match parts[0]:
			"vol-", "vol+":
				var d := -1 if parts[0] == "vol-" else 1
				if v == "bgm": bgm_vol = clampi(bgm_vol + d, 0, 10)
				else: sfx_vol = clampi(sfx_vol + d, 0, 10)
				if muted: muted = false
			"vib":
				vibrate = not vibrate
				_buzz(60)
			"stut":
				Game.state.tut = 0
				Game.tut_advance()
				Game.toast("튜토리얼을 다시 켰다 · 남은 안내가 순서대로 나온다", Game.C_TRIM_HI)
			"scomics": settings_view = "comics"
			"sback": settings_view = "main"
			"sc":
				if Game.state.story.has(v):
					settings_view = "main"
					_open_comic(v)
					return
			"sreset":
				if reset_confirm <= 0.0:
					reset_confirm = 3.0
				else:
					reset_confirm = 0.0
					Game.reset()
					Game.save()
					settings_view = "main"
					scene = "title"
			"sresume":
				settings_view = "main"
				scene = "play"
		_save_settings()
		_play("click")
		return

func _draw_settings() -> void:
	wood_frame(24, 84, W - 48, 450, PAL_PANEL.leather)
	ribbon(W / 2, 98, 150, "만화 다시 보기" if settings_view == "comics" else "설정")
	var bs := settings_buttons()
	var by := func(id: String) -> Dictionary:
		for b in bs:
			if b.id == id: return b
		return {}
	if settings_view == "comics":
		for b in bs:
			if not String(b.id).begins_with("sc:"): continue
			var id := String(b.id).substr(3)
			var seen: bool = Game.state.story.has(id)
			button(b, COMIC_TITLES[id] if seen else "???", "", seen, false)
		button(by.call("sback"), "돌아가기", "", true, true)
		px.text("본 만화만 다시 볼 수 있다", W / 2, 520, 11, PAL.muted, "center", false)
		return
	for i in 2:
		var y := 152 + i * 50
		var v := bgm_vol if i == 0 else sfx_vol
		px.text(["배경음악", "효과음"][i], 44, y + 17, 11, PAL.ink, "left")
		button(by.call("vol-:" + ["bgm", "sfx"][i]), "-", "", v > 0, false)
		button(by.call("vol+:" + ["bgm", "sfx"][i]), "+", "", v < 10, false)
		for k in 10:   # ten pips
			px.rect(212 + k * 7, y + 9, 5, 16, (PAL.trim if k < v else Color("d8ccb0")) if not muted else Color("d8ccb0"))
	px.text("진동", 44, 269, 11, PAL.ink, "left")
	button(by.call("vib"), "켜짐" if vibrate else "꺼짐", "", true, vibrate)
	button(by.call("stut"), "튜토리얼 다시 보기", "", true, false)
	button(by.call("scomics"), "만화 다시 보기", "", true, false)
	button(by.call("sreset"), "한 번 더 누르면 처음부터!" if reset_confirm > 0 else "저장 초기화 (처음부터)", "", true, reset_confirm > 0)
	button(by.call("sresume"), "계속하기", "", true, true)
	if muted: px.text("음소거 중 · 볼륨을 바꾸면 풀린다", W / 2, 140, 11, PAL.threat, "center", false)
	px.text("v" + str(ProjectSettings.get_setting("application/config/version", "0.1.0")) + " · 뒤로 가기: 저장 후 종료", W / 2, 518, 11, PAL.muted, "center", false)

# ---- Background music -----------------------------------------------------------------------

var bgm: AudioStreamPlayer
var bgm_name := ""
var bgm_fade := 0.0
var last_stop := 0.0          # hit stop last frame (a new big one buzzes the phone)

## Which track fits the screen now: title, a boss fight, a side mode, the dark castle and abyss, or the field.
func _bgm_wanted() -> String:
	if scene == "title": return "bgm_title"
	var s := Game.state
	if s.mode in ["dungeon", "tower", "wday", "trial"]: return "bgm_dungeon"
	if s.mode == "stage" and s.enemy != null and s.enemy.boss: return "bgm_boss"
	return "bgm_castle" if Game.zone_index(s.stage) >= 4 else "bgm_field"

## Fades out the old track (0.5 s) and starts the new one; mute silences music too.
func _update_bgm(dt: float) -> void:
	if bgm == null: return
	var want := _bgm_wanted()
	if want != bgm_name:
		bgm_fade += dt
		bgm.volume_db = _bgm_db() - 40.0 * minf(bgm_fade / 0.5, 1.0)
		if bgm_fade >= 0.5 or not bgm.playing:
			bgm_fade = 0.0
			bgm_name = want
			var st: AudioStream = null
			for ext in [".ogg", ".mp3"]:
				if ResourceLoader.exists(BGM_DIR + want + ext): st = load(BGM_DIR + want + ext)
			if st != null:
				if "loop" in st: st.loop = true
				bgm.stream = st
				bgm.volume_db = _bgm_db()
				bgm.play()
			else: bgm.stop()
	bgm.stream_paused = muted or bgm_vol <= 0
	if want == bgm_name and bgm.playing: bgm.volume_db = _bgm_db()

func _tone(freq: float, dur: float, wave: String, vol: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / rate
		var ph := fmod(t * freq, 1.0)
		var v := 0.0
		match wave:
			"square": v = 1.0 if ph < 0.5 else -1.0
			"triangle": v = 4.0 * absf(ph - 0.5) - 1.0
			"saw": v = 2.0 * ph - 1.0
			_: v = sin(TAU * ph)
		v *= vol * pow(0.001, t / dur)
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.data = data
	return s

func _play(name: String) -> void:
	if muted or sfx_vol <= 0 or not sounds.has(name): return
	for p in players:
		if not p.playing:
			p.stream = sounds[name]
			p.volume_db = linear_to_db(sfx_vol / 10.0)
			p.play()
			return

# ---- Drawing --------------------------------------------------------------------------------

func _draw() -> void:
	buttons_cache = buttons()
	match scene:
		"title": _draw_title()
		"play": _draw_play()
		"pause":
			_draw_play()
			_shade(0.7)
			PAL = PAL_PANEL
			_draw_settings()
			PAL = PAL_DARK
		"map":
			_draw_play()
			_shade(0.6)
			_draw_map()
		"comic":
			_draw_play()
			_shade(0.78)
			_draw_comic()
		"results": _draw_results()
	if fade.has("t"):
		var ft: float = fade.t
		var a := ft / FADE_IN if ft < FADE_IN else (1.0 if ft < FADE_IN + FADE_HOLD else 1.0 - (ft - FADE_IN - FADE_HOLD) / FADE_OUT)
		draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, clampf(a, 0.0, 1.0)))

# ---- Story comics ------------------------------------------------------------------------

const COMIC_PAGE := Rect2(14, 58, W - 28, 486)
const COMIC_SKIP := Rect2(W - 96, 18, 86, 28)
const COMIC_NAMES := {"knight": "카인", "archer": "리라", "cleric": "엘린", "pyro": "노아"}

func _open_comic(id: String) -> void:
	var sc: Dictionary = Game.story_data.get(id, {})
	if sc.is_empty(): return
	comic = {"id": id, "panels": sc.panels, "shown": 1, "t": 0.0}
	scene = "comic"
	_play("click")

## Tap: reveal the next panel; after the last, close (or open the next queued scene). The skip
## button closes the page at once.
func _comic_tap(p: Vector2) -> void:
	if COMIC_SKIP.has_point(p) or comic.shown >= comic.panels.size():
		comic = {}
		scene = "play"
		if not Game.state.storyQ.is_empty(): _open_comic(Game.state.storyQ.pop_front())
		return
	comic.shown += 1
	comic.t = 0.0
	_play("page")

## Panel rectangles on the page for 1-4 panels: stacked, big-top-plus-two, or a 2x2 grid.
func _comic_rects(n: int) -> Array:
	var r := COMIC_PAGE
	var g := 8.0
	match n:
		1: return [r]
		2: return [Rect2(r.position, Vector2(r.size.x, (r.size.y - g) / 2)), Rect2(r.position + Vector2(0, (r.size.y + g) / 2), Vector2(r.size.x, (r.size.y - g) / 2))]
		3:
			var th := roundf(r.size.y * 0.46)
			var bw := (r.size.x - g) / 2
			return [Rect2(r.position, Vector2(r.size.x, th)), Rect2(r.position + Vector2(0, th + g), Vector2(bw, r.size.y - th - g)),
				Rect2(r.position + Vector2(bw + g, th + g), Vector2(bw, r.size.y - th - g))]
	var w := (r.size.x - g) / 2
	var h := (r.size.y - g) / 2
	return [Rect2(r.position, Vector2(w, h)), Rect2(r.position + Vector2(w + g, 0), Vector2(w, h)),
		Rect2(r.position + Vector2(0, h + g), Vector2(w, h)), Rect2(r.position + Vector2(w + g, h + g), Vector2(w, h))]

func _draw_comic() -> void:
	if comic.is_empty(): return
	var panels: Array = comic.panels
	var rects := _comic_rects(panels.size())
	for i in mini(comic.shown, panels.size()):
		_comic_panel(rects[i], panels[i], comic.t if i == comic.shown - 1 else 9.0)
	px.nine("ui_btn_off", COMIC_SKIP.position.x, COMIC_SKIP.position.y, COMIC_SKIP.size.x, COMIC_SKIP.size.y)
	px.text("건너뛰기", COMIC_SKIP.get_center().x, COMIC_SKIP.get_center().y, 11, PAL_DARK.ink)
	var last: bool = comic.shown >= panels.size()
	var blink := 0.55 + 0.45 * sin(Time.get_ticks_msec() / 250.0)
	px.text_outlined("탭해서 " + ("닫기" if last else "계속"), W / 2, COMIC_PAGE.end.y + 22, 11, Color(PAL_DARK.ink, blink))

## One panel: its zone backdrop, the cast (full body or a 2x close-up face), narration in a
## box, speech bubbles with tails, and a big sound word. `age` drives the pop-in.
func _comic_panel(r: Rect2, p: Dictionary, age: float) -> void:
	var slide := roundf(maxf(0.0, 1.0 - age / 0.18) * 14.0)
	r.position.x += slide
	px.rect(r.position.x - 3, r.position.y - 3, r.size.x + 6, r.size.y + 6, PAL_PANEL.black)
	px.rect(r.position.x, r.position.y, r.size.x, r.size.y, Color("fdf6e4"))
	var bgname: String = p.get("bg", "meadow")
	var tex := px.texture("title_bg" if bgname == "title" else "bg_" + bgname)
	if tex != null:
		var th := float(tex.get_height())
		var vis := minf(r.size.y, th)
		var sx := maxf(0.0, (360.0 - r.size.x) / 2.0)
		draw_texture_rect_region(tex, Rect2(r.position.x, r.end.y - vis, r.size.x, vis), Rect2(sx, th - vis, r.size.x, vis))
		if r.size.y > th:
			px.rect(r.position.x, r.position.y, r.size.x, r.size.y - th, tex.get_image().get_pixel(int(sx) + 4, 2))
	# the cast
	for c in p.get("cast", []):
		var id: String = c.id
		var hero := COMIC_NAMES.has(id)
		var name := (("knight" if id == "knight" else Game.hero_sprite(id)) if hero else id)   # Kain is always the village lad in the comics
		var cx := r.position.x + float(c.get("x", 0.5)) * r.size.x
		if c.get("pose", "stand") == "face" and hero and px.texture(name + "_face") != null:
			var s := 80.0 if r.size.y >= 120 else 40.0
			draw_texture_rect(px.texture(name + "_face"), Rect2(roundf(cx - s / 2), r.end.y - s - 4, s, s), false)
		else:
			px.sprite(name, cx, r.end.y - 6)
	var top := r.position.y + 6
	if p.has("nar"):
		var lines := _wrap(p.nar, r.size.x - 24)
		var nh := lines.size() * 14 + 8
		px.rect(r.position.x + 6, top, r.size.x - 12, nh, PAL_PANEL.black)
		px.rect(r.position.x + 7, top + 1, r.size.x - 14, nh - 2, Color("fff3c4"))
		for k in lines.size(): px.text(lines[k], r.position.x + 14, top + 10 + k * 14, 11, PAL_PANEL.ink, "left", false)
		top += nh + 6
	if age < 0.08: return   # bubbles pop in just after the panel
	for say in p.get("say", []):
		var who: String = say.get("who", "")
		var sxp := r.get_center().x
		for c in p.get("cast", []):
			if c.id == who: sxp = r.position.x + float(c.get("x", 0.5)) * r.size.x
		var lines := _wrap(say.text, minf(r.size.x - 28, 200))
		var bw := 0.0
		for l in lines: bw = maxf(bw, px.text_width(l, 11, false))
		bw += 16
		var bh := lines.size() * 14 + 10
		var bx := clampf(sxp - bw / 2, r.position.x + 6, r.end.x - bw - 6)
		px.rect(bx - 1, top - 1, bw + 2, bh + 2, PAL_PANEL.black)
		px.rect(bx, top, bw, bh, Color.WHITE)
		var tx := clampf(sxp, bx + 8, bx + bw - 8)
		for k in 4: px.rect(tx - 3 + k, top + bh + k, 6 - k * 2, 1, PAL_PANEL.black if k == 3 else Color.WHITE)
		px.rect(tx - 4, top + bh, 1, 3, PAL_PANEL.black); px.rect(tx + 3, top + bh, 1, 3, PAL_PANEL.black)
		for k in lines.size(): px.text(lines[k], bx + 8, top + 12 + k * 14, 11, PAL_PANEL.ink, "left", false)
		top += bh + 10
	if p.has("sfx"):
		var jit := roundf(sin(age * 60.0) * 2.0) if age < 0.3 else 0.0
		px.text_outlined(p.sfx, r.end.x - 12 + jit, r.end.y - 22, 20, Color("ff6a3a"), "right")

## Breaks text into lines no wider than max_w, at spaces when it can, else between letters.
func _wrap(text: String, max_w: float) -> Array:
	var out := []
	var line := ""
	for word in text.split(" "):
		var cand := word if line == "" else line + " " + word
		if px.text_width(cand, 11, false) <= max_w:
			line = cand
			continue
		if line != "": out.append(line)
		line = ""
		for ch in word:
			if px.text_width(line + ch, 11, false) > max_w and line != "":
				out.append(line)
				line = ""
			line += ch
	if line != "": out.append(line)
	return out

## Where each zone's map card looks into its backdrop (top-left of a 96x58 window).
const MAP_CROP := [Vector2(196, 150), Vector2(150, 150), Vector2(30, 120), Vector2(120, 112), Vector2(30, 30), Vector2(130, 168)]

## The road to the demon castle: one card per chapter (a window onto its backdrop, its boss,
## its relic), the party's face on the chapter it is in, the abyss beyond. Tap anywhere to close.
func _draw_map() -> void:
	var s := Game.state
	PAL = PAL_PANEL
	var x0 := 14.0
	var y0 := 58.0
	var w := W - 28.0
	wood_frame(x0, y0, w, 520)
	ribbon(W / 2, y0 - 8, 150, "마왕성으로 가는 길")
	var n := Game.ZONE_NAMES.size()
	var ch := 78.0
	var here := Game.zone_index(s.stage)
	var best := Game.zone_index(s.bestStage)
	for k in n:
		var zi := n - 1 - k                                   # the abyss on top, the meadow at the bottom
		var y := y0 + 14 + k * ch
		var open := zi <= best
		var abyss := zi == n - 1
		var cleared := zi < best or (abyss and false)
		card(x0 + 8, y, w - 16, ch - 8, PAL.trim if zi == here else Color(), Color("fff6dc") if zi == here else Color())
		var bg := px.texture("bg_" + Backdrop.ZONE_ART[zi])
		var tx := x0 + 14
		var ty := y + 6
		if bg != null:
			px.rect(tx - 1, ty - 1, 98, ch - 18, PAL_PANEL.black)
			var crop: Vector2 = MAP_CROP[zi]
			draw_texture_rect_region(bg, Rect2(tx, ty, 96, ch - 20), Rect2(crop.x, crop.y, 96, ch - 20), Color.WHITE if open else Color(0.25, 0.25, 0.3))
		if zi == here: px.portrait(Game.hero_sprite("knight"), tx + 28, ty + 8, false)
		var title := ("심연" if abyss else "챕터 %d · %s" % [zi + 1, Game.ZONE_NAMES[zi]]) if open else "???"
		px.text(title, tx + 104, y + 14, 11, PAL.ink if open else PAL.dim, "left")
		var sub: String
		if abyss: sub = ("최고 %s · 끝없이 내려간다" % Game.stage_label(s.bestStage)) if open else "마왕을 쓰러뜨리면 열린다"
		elif zi == here: sub = "지금 %s · 보스 %s" % [Game.stage_label(s.stage), Game.BOSSES[zi].name]
		elif cleared: sub = "돌파 · 보스 %s" % Game.BOSSES[zi].name
		else: sub = "보스 %s" % (Game.BOSSES[zi].name if open else "???")
		px.text(sub, tx + 104, y + 31, 11, PAL.muted, "left", false)
		if not abyss:
			var got := Game.has_relic(zi)
			icon("gem" if got else "crown", tx + 104, y + 44)
			px.text(("유물 %s · %s" % [Game.RELICS[zi].name, Game.relic_desc(zi)]) if got else "유물: 보스 첫 처치 시 획득", tx + 116, y + 49, 11, PAL.good if got else PAL.dim, "left", false)
		if k < n - 1:
			for d in 3: px.rect(x0 + 62, y + ch - 8 + d * 3, 2, 2, PAL_PANEL.trim)
	px.text("탭해서 닫기", W / 2, y0 + 510, 11, PAL.dim, "center", false)
	PAL = PAL_DARK

func _shade(a: float) -> void: draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.015, 0.03, a))

func icon(name: String, x: float, y: float, s: int = 1) -> void: px.bitmap(BM[name], x, y, ICON_PAL[name], s)
func coin(x: float, y: float, s: int = 1) -> void: px.bitmap(BM.coin, x - 4 * s, y - 4 * s, ICON_PAL.coin, s)
func flame(x: float, y: float, s: int = 1) -> void: px.bitmap(BM.flame, x - 4 * s, y - 6 * s, ICON_PAL.flame, s)
func sword_icon(x: float, y: float, c: Color) -> void:
	var pal: Dictionary = ICON_PAL.sword.duplicate()
	pal.s = c
	px.bitmap(BM.sword, x - 12, y - 12, pal, 2)
func armor_icon(x: float, y: float, c: Color) -> void:
	px.bitmap(BM.armor, x - 12, y - 12, {"k": Color("120f12"), "c": c, "w": Color(1, 1, 1, 0.6)}, 2)
## A weapon or armour picture for rarity r (0 common .. 3 legend), centred on x, y; r < 0 draws a
## faded common one for an empty slot. Example: gear_icon("weapon", 30, 120, 2)
func gear_icon(slot: String, x: float, y: float, r: int) -> void:
	var t := px.texture("gear_%s_%d" % [slot, maxi(r, 0)])
	if t == null:
		if slot == "weapon": sword_icon(x, y, Game.RARITY[maxi(r, 0)].color)
		else: armor_icon(x, y, Game.RARITY[maxi(r, 0)].color)
		return
	draw_texture(t, Vector2(roundf(x - t.get_width() / 2.0), roundf(y - t.get_height() / 2.0)), Color(1, 1, 1, 0.3) if r < 0 else Color.WHITE)

func stars(x: float, y: float, n: int) -> void:
	for i in n: px.bitmap(BM.star, x + i * 6, y, ICON_PAL.star, 1)

func wood_frame(x: float, y: float, w: float, h: float, _fill: Color = PAL.leather) -> void:
	if px.nine("ui_panel", x, y, w, h): return
	px.rect(x, y, w, h, PAL.black)
	px.rect(x + 1, y + 1, w - 2, h - 2, PAL.wood)
	px.rect(x + 3, y + 3, w - 6, h - 6, PAL.trim)
	px.rect(x + 4, y + 4, w - 8, h - 8, _fill)

## A leather card. `edge` tints the border for rarity or state; plain cards use the PixelLab part.
func card(x: float, y: float, w: float, h: float, edge: Color = Color(), fill: Color = Color()) -> void:
	if edge == Color() and px.nine("ui_card", x, y, w, h): return
	var e := edge if edge != Color() else Color("6a4a2a")
	var f: Color = fill if fill != Color() else PAL.leather_hi
	px.rect(x + 1, y, w - 2, h, PAL.black)
	px.rect(x, y + 1, w, h - 2, PAL.black)
	px.rect(x + 1, y + 1, w - 2, h - 2, e)
	px.rect(x + 2, y + 2, w - 4, h - 4, f)
	px.rect(x + 2, y + 2, w - 4, 1, Color(1, 1, 1, 0.07))
	for c in [Vector2(x + 1, y + 1), Vector2(x + w - 4, y + 1), Vector2(x + 1, y + h - 2), Vector2(x + w - 4, y + h - 2)]:
		px.rect(c.x, c.y, 3, 1, PAL.trim)

func ribbon(cx: float, y: float, w: float, label: String) -> void:
	if not px.nine("ui_ribbon", cx - w / 2 - 14, y - 3, w + 28, 24):
		px.rect(cx - w / 2, y, w, 18, Color("c42840"))
	px.text_outlined(label, cx, y + 9, 11, Color("fff3dc"))

## A bright accent made for the dark bars, darkened enough to read on a cream panel.
func _on_cream(c: Color) -> Color:
	return c if c.get_luminance() < 0.55 else Color.from_hsv(c.h, minf(1.0, c.s * 1.1 + 0.1), 0.62)

## A button from the PixelLab parts; `cur` names the currency icon drawn beside `sub`.
func button(b: Dictionary, label: String, sub: String, enabled: bool, hot: bool, cur: String = "coin") -> void:
	if b.is_empty(): return
	var x: float = b.x
	var y: float = b.y
	var w: float = b.w
	var h: float = b.h
	if not px.nine("ui_btn_hot" if (hot and enabled) else "ui_btn", x, y, w, h):
		px.rect(x, y, w, h, PAL.trim if enabled else Color("4a4040"))
	if not enabled: px.nine("ui_btn_off", x, y, w, h)
	var lx := x + w / 2
	var on_dark := not (hot and enabled)
	px.text(label, lx, y + (13.0 if sub != "" else (h - 3) / 2), 11, (PAL_DARK.ink if on_dark else PAL_PANEL.ink) if enabled else Color("e4e2ee"))
	if sub != "":
		var tw := px.text_width(sub, 11)
		var ix := roundf(lx - tw / 2 - 6)
		if cur == "coin": coin(ix, y + 28)
		else: icon(cur, ix - 4, y + 24)
		var P: Dictionary = PAL_DARK if on_dark else PAL_PANEL
		var cc: Color = {"coin": P.gold, "gem": P.gem, "soul": P.soul, "key": P.gold}.get(cur, P.scroll)
		px.text(sub, lx + 5, y + 28, 11, cc if enabled else Color("e4e2ee"))

func bar(x: float, y: float, w: float, h: float, p: float, c: Color, back: Color = Color("140c08")) -> void:
	p = clampf(p, 0, 1)
	px.rect(x - 1, y - 1, w + 2, h + 2, PAL.black)
	px.rect(x, y, w, h, back)
	px.rect(x, y, roundf(w * p), h, c)
	px.rect(x, y, roundf(w * p), 1, Color(1, 1, 1, 0.3))

# ---- The title --------------------------------------------------------------------------------

## The title: the mouth of the abyss in a dungeon wall. Stone bricks, a gate with the
## abyss glowing inside, stairs going down, wall torches, hanging chains, the hero at the edge.
## The game's name on the title plate and its ribbon. One place to change it.
## Two lines on the plate; GAME_SHORT is the nickname on the ribbon.
const GAME_TITLE := ["검만 휘둘렀더니,", "마왕을 베었다?!"]
const GAME_SUB := "검마베"

## The title: the party on a grassy cliff at sunset, the demon castle across the valley,
## the name on a cream plate with gold trim, and the call to start on a cream panel below.
func _draw_title() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	draw_rect(Rect2(0, 0, W, H), Color("1c1f3c"))
	var bg := px.texture("title_bg")
	if bg != null: draw_texture(bg, Vector2.ZERO)
	# twinkling stars in the top of the sky
	for i in 14:
		var tw := 0.5 + 0.5 * sin(t * (1.5 + Backdrop.noise01(i) * 2.0) + i)
		px.rect(Backdrop.noise01(i + 3) * W, 4 + Backdrop.noise01(i + 7) * 60, 1 if tw < 0.7 else 2, 1 if tw < 0.7 else 2, Color(1, 1, 0.9, tw))
	# petals drifting across the cliff
	for i in 10:
		var x := fposmod(t * (14 + Backdrop.noise01(i) * 10) + Backdrop.noise01(i + 20) * 400, 400) - 20
		var y := 250 + Backdrop.noise01(i + 30) * 120 + sin(t * 2 + i) * 6
		px.rect(x, y, 2, 2, Color("ffd2e6") if i % 2 else Color("fff4c0"))
	# the party on the cliff, looking at the castle
	var feet := 384.0
	var bob := roundi(sin(t * 2.0))
	px.sprite("cleric", 70, feet)
	px.sprite("pyro", 120, feet)
	px.sprite("archer", 172, feet)
	px.sprite("knight_t2", 226, feet + bob * 0)
	px.sprite("spirit_fire", 268, 338 + roundi(sin(t * 3) * 3))
	# the name plate
	px.nine("ui_panel", 16, 22, W - 32, 104)
	var glow := 0.35 + sin(t * 2.5) * 0.15
	px.text(GAME_TITLE[0], W / 2 + 1, 47, 20, Color(PAL_PANEL.trim, glow))
	px.text(GAME_TITLE[0], W / 2, 46, 20, PAL_PANEL.muted)
	px.text(GAME_TITLE[1], W / 2 + 2, 84, 40, Color(PAL_PANEL.trim, glow))
	px.text(GAME_TITLE[1], W / 2, 82, 40, PAL_PANEL.ink)
	ribbon(W / 2, 116, 90, GAME_SUB)
	# the call to start
	px.nine("ui_panel", 0, 404, W, H - 404)
	var a: float = 0.6 + sin(t * 4) * 0.4
	px.text("탭해서 이어하기" if Game.has_save() else "탭해서 모험 시작", W / 2, 470, 20, Color(PAL_PANEL.ink, a))
	px.text("켜 두지 않아도 파티는 계속 싸웁니다", W / 2, 506, 11, PAL_PANEL.muted, "center", false)
	for side in [-1, 1]:
		px.rect(W / 2 + side * 40 - (90 if side < 0 else 0), 530, 90, 1, PAL_PANEL.trim)
		px.rect(W / 2 + side * 36 - 2, 528, 4, 4, PAL_PANEL.trim)
	px.text("v" + str(ProjectSettings.get_setting("application/config/version", "0.4")), W - 12, H - 12, 11, PAL_PANEL.dim, "right", false)
	if Game.has_save():
		px.nine("ui_btn_off", 110, 584, W - 220, 34)
		px.text("새로 시작", W / 2, 600, 11, PAL_DARK.ink)

func _draw_results() -> void:
	PAL = PAL_PANEL
	_draw_results_body()
	PAL = PAL_DARK

func _draw_results_body() -> void:
	_draw_play()
	_shade(0.8)
	var s := Game.state
	wood_frame(24, 170, W - 48, 230)
	flame(W / 2, 214, 3)
	ribbon(W / 2, 248, 220, "마왕을 베었다!")
	px.text("걸린 시간 %s · 환생 %d회" % [Game.fmt_time(s.playTime), s.rebirths], W / 2, 290, 11, PAL.ink, "center", false)
	px.text("잿불 %d개 · 서열 %s · 최고 %s" % [s.embers, Game.RANKS[s.rank], Game.stage_label(s.bestStage)], W / 2, 310, 11, PAL.ink, "center", false)
	px.text("행군은 계속된다. 탭해서 계속", W / 2, 360, 11, PAL.muted)

# ---- Play ------------------------------------------------------------------------------------

func _draw_play() -> void:
	draw_rect(Rect2(0, 0, W, H), Color("07070a"))
	_draw_field()
	_draw_hud()
	_draw_strip()
	_draw_panel()
	_draw_tutorial()
	_draw_away()

func _draw_field() -> void:
	var s := Game.state
	var t: float = s.t
	var gy := GROUND_Y
	var shk: float = s.shake
	px.set_offset(Vector2(randf_range(-shk, shk), randf_range(-shk, shk) * 0.6) if shk > 0.4 else Vector2.ZERO)
	Backdrop.draw(px, s, W, HUD_H, gy, FIELD_B, hero_x("knight"))
	if s.buffs.sanct > 0:
		var a: float = minf(1.0, s.buffs.sanct) * 0.12
		px.rect(20, HUD_H, 180, gy - HUD_H, Color(1, 0.91, 0.65, a))
	var order := hero_order()
	if s.pet != null and Game.pet_lv(s.pet) > 0 and not order.is_empty():
		var w := px.frame_count(s.pet, "walk")
		var fr := {"anim": "walk", "frame": 1 + int(t * Game.tune("walkFps") * 0.8) % (w - 1)} if w > 1 else {}
		px.sprite(s.pet, hero_x(order[0]) + 34, gy + 2, fr)   # the pet trots just ahead of the front hero
	order.reverse()
	for id in order:
		var an: float = s.anim[id]
		var x := hero_x(id)
		var y := gy
		var spr := Game.hero_sprite(id)
		if Game.costume_tier(id) == 2: _aura(x, y, t, id)
		px.sprite(spr, x, y, _motion(spr, an, t))
		var st := int(s.stars[id])
		if st > 0: stars(roundf(x - st * 3), y - 72, st)
		if id == "cleric" and an > 0: px.rect(hero_x(id) - 14, gy - 76, 28, 3, Color(PAL.holy, an / 0.4 * 0.6))
		_ult_gauge(id, x, y, t)
		if id == "pyro" and an > 0: flame(hero_x(id) + 18, gy - 30)
	if s.spirit != null and Game.spirit_lv(s.spirit) > 0:
		for sp in Game.SPIRITS:
			if sp.id == s.spirit: px.sprite(sp.sprite, hero_x("knight") - 30, gy - 40 + roundi(sin(t * 3) * 4))
	var e = s.enemy
	if e != null:
		var ex := enemy_x()
		var fly: float = -26.0 + sin(t * 6) * 5.0 if e.kind.get("fly", false) else 0.0
		var alpha: float = maxf(0.0, 1.0 - e.dead / 0.4) if e.dead > 0 else 1.0
		var opts := {"flash": e.flash > 0, "modulate": Color(1, 1, 1, alpha), "rot": e.dead * 1.2 if e.dead > 0 else 0.0}
		if e.dead == 0: opts.merge(_enemy_motion(e, t))
		px.sprite(e.kind.id, ex + float(e.get("kb", 0.0)), gy + fly + (e.dead * 30.0 if e.dead > 0 else 0.0), opts)
		if s.buffs.burn > 0 and e.dead == 0 and int(t * 10) % 2 == 0: flame(ex + (fmod(t * 37.0, 1.0) - 0.5) * 30, gy - 30 - fmod(t * 53.0, 1.0) * 30)
		if e.dead == 0 and e.x < 0.05:
			var bw := 120.0 if e.boss else 70.0
			var by := gy - (112.0 if e.boss else 76.0) + fly
			bar(ex - bw / 2, by, bw, 6, e.hp / e.max, PAL.threat, Color("3a1414"))
			px.text_outlined(e.kind.name, ex, by - 10, 11, PAL.threat if e.boss else PAL.muted)
	for sh in s.shots:
		var p: float = minf(1.0, sh.t / sh.dur)
		var x: float = sh.x0 + (sh.x1 - sh.x0) * p
		var y: float = gy + sh.y0 + (sh.y1 - sh.y0) * p - sin(p * PI) * sh.arc
		match sh.kind:
			"arrow":
				px.rect(x - 10, y - 1, 14, 2, Color("c9b48a")); px.rect(x + 4, y - 2, 4, 4, Color("e8e8f0")); px.rect(x - 12, y - 2, 3, 4, Color("5fb04a"))
			"fall":
				px.rect(x - 1, y - 12, 2, 14, Color("c9b48a")); px.rect(x - 2, y + 1, 4, 4, Color("e8e8f0")); px.rect(x - 2, y - 14, 4, 3, Color("5fb04a"))
			"fire":
				for k in 4: px.rect(x - 6 - k * 6, y - 4 + k, 8, 8 - k * 2, Color(PAL.ember, 0.35))
				flame(x, y)
	for f in s.fx: _draw_fx(f, gy)
	for im in s.impacts: _impact(im, gy)
	for v in s.vfx: _vfx(v, gy)
	for p in s.sparks:
		if p.get("slash", false):
			var a: float = 1.0 - p.t / 0.2
			var ang := -1.2
			while ang <= 0.2:
				px.rect(p.x - 10 + cos(ang) * 22, gy + p.y + 10 + sin(ang) * 22, 3, 2, Color(1, 1, 1, a))
				ang += 0.09
		elif p.get("pillar", false):
			var a: float = 1.0 - p.t / 0.45
			px.rect(p.x - 10, HUD_H, 20, gy - HUD_H, Color(1, 0.91, 0.65, 0.27 * a))
			px.rect(p.x - 4, HUD_H, 8, gy - HUD_H, Color(1, 0.96, 0.82, 0.67 * a))
		else:
			px.rect(p.x, gy + p.y, 3, 3, PAL.gold if p.get("gold", false) else PAL.torch_hi)
	for f in s.floats:
		var a: float = maxf(0.0, 1.0 - f.t / 0.9)
		var big: bool = f.big
		var size := (44.0 if f.t < 0.07 else 20.0) if big else (20.0 if f.t < 0.06 else 11.0)   # numbers pop, then settle
		var rise: float = f.t * 40.0 - (6.0 * sin(minf(1.0, f.t / 0.15) * PI) if big else 0.0)
		px.text_outlined(f.txt + ("!" if big else ""), f.x, gy + f.y - rise, size, Color(f.color, a))
	for f in tap_fx: _tap_ring(f)
	if s.combo >= 3:
		var fresh: bool = Game.tune("comboWindow") - float(s.comboT) < 0.1
		px.text_outlined("%d 콤보" % s.combo, W - 58, HUD_H + 56 - (3 if fresh else 0), 20, PAL.trim_hi if s.combo >= 10 else PAL.ink)
	if s.mode == "stage" and s.taps < 6 and s.rebirths == 0 and s.lv.knight < Game.tune("autoUnlockLevel"):
		px.text_outlined("화면을 탭해서 베기", W / 2, HUD_H + 130, 18, Color(PAL.torch_hi, 0.6 + sin(t * 6) * 0.4))
	px.set_offset(Vector2.ZERO)
	_draw_cutin()
	if not toast.is_empty():
		var a: float = minf(1.0, toast.t / 0.3)
		var tw := minf(W - 24, px.text_width(toast.msg, 11) + 28)
		card(W / 2 - tw / 2, HUD_H + 152, tw, 22, Color("5a64a0", a), Color(0.1, 0.07, 0.05, 0.85 * a))
		px.text(toast.msg, W / 2, HUD_H + 163, 11, Color(toast.color, a))
	if not pop.is_empty():
		var lines: PackedStringArray = pop.lines
		var h := 40 + lines.size() * 16
		wood_frame(40, 120, W - 80, h)
		ribbon(W / 2, 112, minf(220, px.text_width(pop.title, 11) + 40), pop.title)
		for i in lines.size(): px.text(lines[i], W / 2, 144 + i * 16, 11, PAL_PANEL.muted if i > 0 else _on_cream(pop.color))

## A hit landing: a white flash, a four-point star in the attacker's colour and a ring that
## spreads and fades; crits are bigger. `im` comes from Game.damage (x, y above ground, t, c, big).
func _impact(im: Dictionary, gy: float) -> void:
	var p: float = im.t / 0.28
	var x: float = im.x
	var y: float = gy + im.y
	var big: bool = im.big
	var c: Color = im.c
	var a := 1.0 - p
	if p < 0.35:
		px.disc(x, y, roundi((7.0 if big else 4.0) * (1.0 - p * 2.0)), Color(1, 1, 1, 0.9))
	var arm := roundf((16.0 if big else 9.0) * (1.0 - p * 0.6))
	var w := 2 if big else 1
	px.rect(x - arm, y - w / 2.0, arm * 2, w, Color(1, 1, 1, a))
	px.rect(x - w / 2.0, y - arm, w, arm * 2, Color(1, 1, 1, a))
	var d := roundf(arm * 0.5)
	for k in range(1, int(d)):
		for sx in [-1, 1]:
			for sy in [-1, 1]: px.rect(x + sx * k, y + sy * k, 1, 1, Color(c, a))
	var r := (6.0 + p * (26.0 if big else 15.0))
	for i in 16:
		var ang := i * TAU / 16.0
		px.rect(x + cos(ang) * r, y + sin(ang) * r * 0.8, 2, 2, Color(c, a * 0.9))

## Where the player tapped: two quick slash marks and a small ring.
func _tap_ring(f: Dictionary) -> void:
	var p: float = f.t / 0.25
	var a := 1.0 - p
	var v: Vector2 = f.p
	var r := 4.0 + p * 18.0
	for i in 12:
		var ang := i * TAU / 12.0
		px.rect(v.x + cos(ang) * r, v.y + sin(ang) * r, 2, 2, Color(1, 1, 1, a * 0.8))
	var sl := 10.0 + p * 10.0
	px.line(v.x - sl, v.y + sl * 0.5, v.x + sl, v.y - sl * 0.5, 1, Color(1, 0.95, 0.8, a))
	px.line(v.x - sl * 0.6, v.y + sl * 0.8, v.x + sl * 0.8, v.y - sl * 0.2, 1, Color(1, 1, 1, a * 0.7))

## The top costume's aura: a soft glow at the feet and motes rising around the hero.
func _aura(x: float, y: float, t: float, id: String) -> void:
	var c: Color = {"knight": Color("ffd45a"), "archer": Color("c8e0ff"), "cleric": Color("e0b0ff"), "pyro": Color("ff6a8a")}[id]
	px.disc(x, y - 2, 18, Color(c, 0.14 + 0.06 * sin(t * 3.0)))
	for i in 6:
		var p := fposmod(t * 0.7 + i / 6.0, 1.0)
		var ax := x + sin(i * 2.4 + t) * 16.0
		px.rect(ax, y - 6 - p * 60.0, 2, 2, Color(c, 1.0 - p))

## The ultimate gauge under a hero's feet; full, it pulses and a gold mark floats over the head.
func _ult_gauge(id: String, x: float, y: float, t: float) -> void:
	var g: float = Game.state.ult[id]
	var ready := Game.ult_ready(id)
	px.rect(x - 15, y + 5, 30, 4, PAL_DARK.black)
	px.rect(x - 14, y + 6, roundf(28 * g), 2, PAL.trim_hi if ready and int(t * 6) % 2 == 0 else PAL.trim)
	if ready:
		var by := y - 86 + roundf(sin(t * 5) * 2)
		px.disc(x, by, 8, Color(1, 0.9, 0.5, 0.35))
		px.rect(x - 5, by - 5, 10, 10, PAL_DARK.black); px.rect(x - 4, by - 4, 8, 8, PAL.trim_hi)
		px.rect(x - 1, by - 3, 2, 4, PAL_DARK.black); px.rect(x - 1, by + 2, 2, 1, PAL_DARK.black)

# ---- pixelfx effects (MIT, github.com/patch-gg/pixelfx; packed by tools/fx/pack_pixelfx.py) ----

var fx_meta := {}
var fx_tex := {}

func _load_fx() -> void:
	var f := FileAccess.open("res://assets/data/fx.json", FileAccess.READ)
	if f == null: return
	fx_meta = JSON.parse_string(f.get_as_text())
	for k in fx_meta: fx_tex[k] = load("res://assets/fx/%s.png" % k)

## One frame of an effect: its pivot lands on (x, ground + y), or on the hero it is pinned to.
func _vfx(v: Dictionary, gy: float) -> void:
	var m: Dictionary = fx_meta.get(v.name, {})
	var t: Texture2D = fx_tex.get(v.name)
	if m.is_empty() or t == null: return
	var i := int(v.t * float(m.fps))
	if i >= int(m.n): return
	var c := int(m.cols)
	var src := Rect2((i % c) * m.w, (i / c) * m.h, m.w, m.h)
	var x: float = hero_x(v.hero) if v.hero != "" else v.x
	draw_texture_rect_region(t, Rect2(roundf(x - m.px), roundf(gy + v.y - m.py), m.w, m.h), src)

## The cut-in when an ultimate fires: a navy band sweeps in with the hero's face and the move's name.
func _draw_cutin() -> void:
	var c = Game.state.cutin
	if c == null: return
	var dur := Game.tune("cutinTime")
	var t: float = c.t
	var slide := minf(1.0, t / 0.15)
	var fade := clampf((dur - t) / 0.2, 0.0, 1.0)
	var y := HUD_H + 70.0
	var x := roundf(-W * (1.0 - slide))
	px.rect(x, y, W, 64, Color(PAL_DARK.wood_dk, 0.88 * fade))
	px.rect(x, y, W, 2, Color(PAL_DARK.trim_hi, fade)); px.rect(x, y + 62, W, 2, Color(PAL_DARK.trim_hi, fade))
	for k in 6: px.rect(x + fposmod(t * 900.0 + k * 70.0, W + 60) - 60, y + 10 + k * 8, 40, 1, Color(1, 1, 1, 0.25 * fade))
	px.rect(x + 18, y + 10, 44, 44, Color(PAL_DARK.trim, fade))
	var face := px.texture(Game.hero_sprite(c.id) + "_face")
	if face != null: draw_texture_rect(face, Rect2(x + 20, y + 12, 40, 40), false, Color(1, 1, 1, fade))
	var u: Dictionary = Game.ULTS[c.id]
	px.text_outlined(u.name, x + 74, y + 24, 20, Color(PAL_DARK.trim_hi, fade), "left")
	px.text(Game.ult_desc(c.id), x + 76, y + 48, 11, Color(PAL_DARK.ink, fade), "left", false)

## Which frame a hero shows: its attack while one plays, otherwise a looping walk.
func _motion(id: String, attack_left: float, t: float) -> Dictionary:
	var dur := Game.tune("attackAnimTime")
	if attack_left > 0:
		var n := px.frame_count(id, "attack")
		if n > 0: return {"anim": "attack", "frame": int((1.0 - attack_left / dur) * n)}
	var w := px.frame_count(id, "walk")
	if w > 1: return {"anim": "walk", "frame": 1 + int(t * Game.tune("walkFps") + id.length()) % (w - 1)}
	return {}

## Enemies walk toward the party and strike on a steady beat (the blow is for show; heroes take no damage).
var _enemy_ref = null
var _enemy_clock := 0.0
func _enemy_motion(e: Dictionary, t: float) -> Dictionary:
	if not is_same(e, _enemy_ref):
		_enemy_ref = e
		_enemy_clock = t
	var every := Game.tune("enemyAttackEvery") * (1.4 if e.boss else 1.0)
	var since := fmod(t - _enemy_clock, every)
	var dur := Game.tune("attackAnimTime") * (1.4 if e.boss else 1.0)
	var id: String = e.kind.id
	if e.x <= 0.05 and since > every - dur:
		var n := px.frame_count(id, "attack")
		if n > 0: return {"anim": "attack", "frame": int((since - (every - dur)) / dur * n)}
	var w := px.frame_count(id, "walk")
	if w > 1: return {"anim": "walk", "frame": 1 + int(t * Game.tune("walkFps")) % (w - 1)}
	return {}

func _draw_fx(f: Dictionary, gy: float) -> void:
	var ex := enemy_x()
	match f.kind:
		"bigslash":
			var a: float = maxf(0.0, 1.0 - f.t / 0.35)
			var ang := -1.6
			while ang <= 0.6:
				px.rect(ex - 20 + cos(ang) * 46, gy - 40 + sin(ang) * 46, 4, 4, Color(PAL.torch, a) if (ang < -0.6 or ang > 0) else Color(1, 0.96, 0.85, a))
				ang += 0.05
		"storm":
			for k in 14: flame(ex - 30 + fmod(k * 0.618, 1.0) * 60, gy - 10 - fmod(f.t * 200 + k * 37, 140), 2)
		"sanct":
			px.disc(110, gy - 30, roundi(20 + f.t * 160), Color(1, 0.91, 0.65, 0.15 * (1.0 - f.t / 0.6)))
		"cry":
			var r: float = 10 + f.t * 220
			var ang := 0.0
			while ang < TAU:
				px.rect(hero_x("knight") + cos(ang) * r, gy - 34 + sin(ang) * r * 0.6, 3, 3, Color(PAL.threat, maxf(0, 1.0 - f.t / 0.5)))
				ang += 0.12
		"gold":
			for k in 10: coin(40 + fmod(k * 0.618, 1.0) * 260, HUD_H + 20 + fmod(f.t * 180 + k * 41, 240))

func _draw_hud() -> void:
	var s := Game.state
	px.rect(0, 0, W, HUD_H, PAL.wood)
	px.rect(0, 0, W, 1, PAL.wood_hi)
	px.rect(0, HUD_H - 4, W, 1, PAL.black); px.rect(0, HUD_H - 3, W, 2, PAL.trim); px.rect(0, HUD_H - 1, W, 1, PAL.black)
	card(4, 5, 112, 27, Color("5a64a0"), Color("1c1f3c"))
	coin(16, 18, 2)
	px.text(Game.fmt(s.gold), 30, 19, 20, PAL.gold, "left")
	var boss: bool = s.enemy != null and s.enemy.boss and s.mode == "stage"
	var label: String = {"dungeon": "지하묘지 B%d · %d/2" % [s.floor, s.modeIdx + 1], "trial": "시험 · " + Game.RANKS[mini(s.rank + 1, 5)],
		"wday": "요일 던전 · " + Game.WDAY[Game.weekday()].name, "tower": "시련의 탑 %d층" % s.tower}.get(s.mode, Game.stage_label(s.stage))
	px.text(label, 186, 12, 11, PAL.threat if boss else PAL.ink)
	if s.mode == "stage":
		px.text(Game.ZONE_NAMES[Game.zone_index(s.stage)], 186, 26, 11, PAL.muted, "center", false)
		icon("scroll", 230, 9)
	else:
		icon("crown", 160, 22)
		px.text(Game.RANKS[s.rank], 172, 26, 11, PAL.trim_hi, "left")
	var pb := _btn("pause")
	var mb := _btn("mute")
	card(pb.x, pb.y, pb.w, pb.h, PAL.trim, Color("2e3462"))
	px.rect(pb.x + 9, pb.y + 8, 4, 12, PAL.ink); px.rect(pb.x + 16, pb.y + 8, 4, 12, PAL.ink)
	card(mb.x, mb.y, mb.w, mb.h, PAL.trim, Color("2e3462"))
	px.bitmap(BM.speaker, mb.x + 6, mb.y + 6, {"k": PAL.ink}, 2)
	if muted: px.bitmap(BM.cross, mb.x + 16, mb.y + 9, {"x": PAL.threat}, 2)
	else: px.bitmap(BM.waves, mb.x + 16, mb.y + 6, {"w": PAL.ink}, 2)
	for i in 3:
		var b := _btn("cast:%d" % i)
		var open := i < Game.slots_open()
		card(b.x, b.y, b.w, b.h, PAL.trim if open else Color("4a4a68"), Color("222446"))
		if not open:
			icon("crown", b.x + 15, b.y + 16)
			continue
		var id = s.slots[i]
		if id == null: continue
		var sk := Game.skill_by_id(id)
		var cd := float(s.skillCd.get(id, 0.0))
		px.icon_tex(sk.icon, b.x + 3, b.y + 3)
		if cd > 0:
			px.rect(b.x + 2, b.y + 2, b.w - 4, roundf((b.h - 4) * cd / Game.tune(sk.cd)), Color(0, 0, 0, 0.65))
			px.text_outlined(str(ceili(cd)), b.x + b.w / 2, b.y + b.h / 2, 11, PAL.ink)
	var ab := _btn("auto")
	card(ab.x, ab.y, ab.w, ab.h, PAL.trim_hi if s.autoSkill else Color("6a6a88"), Color("8a5a14") if s.autoSkill else Color("2a2c48"))
	px.text("AUTO", ab.x + ab.w / 2, ab.y + ab.h / 2, 11, PAL.torch_hi if s.autoSkill else PAL.dim)
	var bb := _btn("boss")
	if not bb.is_empty(): button(bb, "보스 도전", "", true, true)
	var lb := _btn("leave")
	if not lb.is_empty(): button(lb, "나가기", "", true, false)

func _draw_strip() -> void:
	var s := Game.state
	px.rect(0, FIELD_B, W, PANEL_Y - FIELD_B, PAL.wood)
	px.rect(0, FIELD_B, W, 2, PAL.trim)
	px.rect(0, FIELD_B + 2, W, 1, PAL.black)
	var e = s.enemy
	if s.mode == "stage" and e != null and e.boss and e.dead == 0:
		var total := Game.boss_time()
		bar(8, FIELD_B + 6, W - 16, 6, s.bossT / total, Color("ff4a4a") if s.bossT / total < 0.3 else PAL.threat, Color("2a1010"))
	elif s.mode == "stage":
		var n := int(Game.tune("killsPerStage"))
		var w := (W - 16.0) / n
		for i in n:
			px.rect(8 + i * w, FIELD_B + 5, w - 2, 8, PAL.black)
			px.rect(9 + i * w, FIELD_B + 6, w - 4, 6, PAL.torch if i < s.kills else Color("1c1f3c"))
	else:
		var total: float = Game.tune({"dungeon": "dungeonTime", "trial": "trialTime", "wday": "wdayTime", "tower": "towerTime"}.get(s.mode, "trialTime")) + Game.frost_bonus()
		bar(8, FIELD_B + 6, W - 16, 6, s.modeT / total, {"dungeon": PAL.soul, "wday": PAL.gold}.get(s.mode, PAL.gem))
	var y := FIELD_B + 21
	for r in [["gem", s.stones, PAL.gem, 8], ["scroll", s.scrolls, PAL.scroll, 66], ["soul", s.souls, PAL.soul, 122], ["key", s.keys, PAL.gold, 174]]:
		icon(r[0], r[3], y - 4)
		px.text(Game.fmt(r[1]), r[3] + 12, y, 11, r[2], "left")
	if s.embers > 0:
		flame(234, y)
		px.text(str(s.embers), 242, y, 11, PAL.ember, "left")
	px.text("초당 " + Game.fmt(Game.total_dps()), W - 8, y, 11, PAL.ink, "right")

func _draw_panel() -> void:
	var s := Game.state
	wood_frame(0, PANEL_Y, W, TAB_Y - PANEL_Y + 2)
	PAL = PAL_PANEL
	match s.tab:
		"party": _draw_party()
		"skill": _draw_skills()
		"gear": _draw_gear()
		"adv": _draw_adventure()
		"quest": _draw_quests()
		"rebirth": _draw_rebirth()
	PAL = PAL_DARK
	px.rect(0, TAB_Y, W, H - TAB_Y, PAL.wood_dk)
	for b in buttons_cache:
		if not b.id.begins_with("tab:"): continue
		var on: bool = s.tab == b.id.substr(4)
		if not px.nine("ui_tab", b.x, b.y, b.w, b.h): px.rect(b.x, b.y, b.w, b.h, PAL.wood_hi if on else PAL.wood)
		if not on: px.rect(b.x + 1, b.y + 1, b.w - 2, b.h - 2, Color(0.13, 0.14, 0.27, 0.82))
		else: px.rect(b.x + 3, b.y + 3, b.w - 6, 2, PAL.trim)
		icon(b.icon, b.x + b.w / 2 - BM[b.icon][0].length(), b.y + 6, 2)
		px.text(b.label, b.x + b.w / 2, b.y + b.h - 11, 11, PAL_PANEL.ink if on else PAL.muted)
		if _tab_alert(b.id.substr(4)):
			px.rect(b.x + b.w - 14, b.y + 5, 7, 7, PAL.black)
			px.rect(b.x + b.w - 13, b.y + 6, 5, 5, PAL.threat)

func _tab_alert(tab: String) -> bool:
	var s := Game.state
	match tab:
		"gear": return s.drop != null or Game.merge_target("weapon") >= 0 or Game.merge_target("armor") >= 0
		"rebirth": return Game.embers_for(s.maxStage) > 0
		"party":
			for h in Game.HEROES:
				if s.lv[h.id] > 0 and Game.can_evolve(h.id): return true
			return false
		"adv": return Game.exped_ready() or s.eggs > 0 or Game.any_relic_up() or s.mode == "stage" and (s.keys > 0 or s.wdayTickets > 0 or (s.rank < 5 and s.bestStage >= Game.rank_req(s.rank + 1)))
		"quest": return Game.quest_alert()
	return false

func _draw_party() -> void:
	var s := Game.state
	for i in Game.HEROES.size():
		var h: Dictionary = Game.HEROES[i]
		var y := PANEL_Y + 4 + i * 56
		var lv: int = s.lv[h.id]
		card(6, y + 4, W - 12, 52)
		card(10, y + 8, 44, 44, PAL.trim, Color("222446"))
		px.portrait(Game.hero_sprite(h.id), 12, y + 10, lv == 0)
		px.text(h.name, 60, y + 16, 11, PAL.ink if lv > 0 else PAL.muted, "left")
		var nst := int(s.stars[h.id])
		stars(60 + px.text_width(h.name, 11) + 4, y + 13, nst)
		if Game.costume_tier(h.id) > 0:
			px.text(Game.COSTUMES[h.id][Game.costume_tier(h.id)], 60 + px.text_width(h.name, 11) + 10 + nst * 6, y + 16, 11, PAL.soul, "left", false)
		var sub: String
		if lv == 0: sub = "%s · +%s/초" % [h.role, Game.fmt(Game.hero_dps(h, 1))]
		elif h.id == "knight" and lv < Game.tune("autoUnlockLevel"): sub = "Lv%d · 탭 %s · Lv%d부터 자동" % [lv, Game.fmt(Game.tap_damage()), int(Game.tune("autoUnlockLevel"))]
		else: sub = "Lv%d · 초당 %s (+%s)" % [lv, Game.fmt(Game.hero_dps(h)), Game.fmt(Game.hero_dps(h, lv + 1) - Game.hero_dps(h))]
		px.text(sub, 60, y + 31, 11, PAL.muted, "left", false)
		if lv > 0:
			var nm := Game.next_milestone(lv)
			var prev := 0
			var mi: int = Game.MILESTONES.find(nm)
			if mi > 0: prev = Game.MILESTONES[mi - 1]
			bar(60, y + 44, 70, 4, float(lv - prev) / float(nm - prev) if nm > 0 else 1.0, PAL.torch)
			if nm > 0: px.text("Lv%d x%s" % [nm, Game.fmt(Game.tune("milestoneMult"))], 134, y + 46, 11, PAL.dim, "left", false)
		var eb := _btn("evo:%d" % i)
		if not eb.is_empty(): button(eb, "진화", str(Game.evo_need(h.id).souls), Game.can_evolve(h.id), Game.can_evolve(h.id), "soul")
		var c := Game.hero_cost(h)
		var ok: bool = s.gold >= c
		button(_btn("buy:%d" % i), ("강화" if lv > 0 else "고용"), Game.fmt(c), ok, ok)

func _draw_skills() -> void:
	var s := Game.state
	for sk in Game.SKILLS:
		var b := _btn("sel:" + sk.id)
		var unl := Game.skill_unlocked(sk)
		var eq: bool = sk.id in s.slots
		var sel: bool = s.selSkill == sk.id
		card(b.x, b.y, b.w, b.h, PAL.trim_hi if sel else (PAL.trim if eq else Color("b8a888")), Color("fff1c8") if sel else PAL.leather_hi)
		card(b.x + 5, b.y + 10, 36, 36, Color("5a64a0"), Color("222446"))
		px.icon_tex(sk.icon, b.x + 7, b.y + 12, not unl)
		px.text(sk.name, b.x + 46, b.y + 16, 11, PAL.ink if unl else PAL.dim, "left")
		px.text("Lv%d" % int(s.skillLv.get(sk.id, 1)) if unl else Game.stage_label(int(Game.tune(sk.unlock))), b.x + 46, b.y + 32, 11, PAL.scroll if unl else PAL.dim, "left", false)
		if eq: px.text("장착", b.x + 46, b.y + 45, 11, PAL.trim_hi, "left")
	var sk := Game.skill_by_id(s.selSkill)
	var unl := Game.skill_unlocked(sk)
	var lv := int(s.skillLv.get(sk.id, 1))
	card(8, PANEL_Y + 124, W - 16, 98)
	px.text("%s  Lv%d" % [sk.name, lv], 18, PANEL_Y + 136, 11, PAL.trim_hi, "left")
	px.text("재사용 %d초" % int(Game.tune(sk.cd)), W - 18, PANEL_Y + 136, 11, PAL.muted, "right", false)
	px.text(Game.skill_desc(sk.id, 1.0 + Game.tune("skillLvStep") * (lv - 1)), 18, PANEL_Y + 152, 11, PAL.ink, "left", false)
	px.text("다음 레벨: " + Game.skill_desc(sk.id, 1.0 + Game.tune("skillLvStep") * lv) if unl else "최고 %s에 해금" % Game.stage_label(int(Game.tune(sk.unlock))), 18, PANEL_Y + 167, 11, PAL.dim, "left", false)
	var on: bool = sk.id in s.slots
	button(_btn("equipsk"), "해제" if on else "장착 (슬롯 %d칸)" % Game.slots_open(), "", unl, unl and not on)
	button(_btn("upsk"), "레벨 업", str(lv), unl and s.scrolls >= lv, unl and s.scrolls >= lv, "scroll")

func _gear_card(x: float, y: float, w: float, item, slot: String) -> void:
	var c: Color = Game.RARITY[item.r].color if item != null else PAL.dim
	card(x, y, w, 80, c if item != null else Color("b8a888"), PAL.leather_hi)
	px.text("무기" if slot == "weapon" else "갑옷", x + 8, y + 10, 11, PAL.muted, "left", false)
	gear_icon(slot, x + 22, y + 32, item.r if item != null else -1)
	if item == null:
		px.text("비어 있음", x + 42, y + 32, 11, PAL.dim, "left")
		return
	px.text(Game.RARITY[item.r].name + (" +%d" % item.plus if item.plus > 0 else ""), x + 42, y + 24, 11, _on_cream(c), "left")
	px.text(("피해 +%d%%" if slot == "weapon" else "금화 +%d%%") % Game.gear_pct(slot), x + 42, y + 38, 11, PAL.torch_hi, "left")

func _draw_gear() -> void:
	var s := Game.state
	var P := PANEL_Y
	for i in 2:
		var slot: String = ["weapon", "armor"][i]
		var g = s.gear[slot]
		_gear_card(8 + i * 174, P + 6, 170, g, slot)
		var b := _btn("enh:" + slot)
		if g == null: button(b, "장비 없음", "", false, false)
		elif g.plus >= Game.tune("enhMax"): button(b, "최대 강화", "", false, false)
		else:
			var c := Game.enh_cost(g)
			button(b, "강화 +%d · %d" % [g.plus + 1, c], "", s.stones >= c, s.stones >= c)
			icon("gem", b.x + 8, b.y + 10)
	var d = s.drop
	card(8, P + 92, W - 16, 62, Game.RARITY[d.r].color if d != null else Color("b8a888"), PAL.leather_hi)
	if d != null:
		gear_icon(d.slot, 30, P + 122, d.r)
		px.text("새 %s %s" % [Game.RARITY[d.r].name, "무기" if d.slot == "weapon" else "갑옷"], 50, P + 108, 11, _on_cream(Game.RARITY[d.r].color), "left")
		px.text(d.name, 50, P + 123, 11, PAL.ink, "left", false)
		var diff: int = d.pct - Game.gear_pct(d.slot)
		px.text("지금보다 %s%d%%" % ["+" if diff >= 0 else "", diff], 50, P + 138, 11, PAL.good if diff >= 0 else PAL.threat, "left")
		button(_btn("equip"), "장착", "", true, diff >= 0)
		button(_btn("store"), "보관", "", true, false)
	else:
		px.text("새 장비 없음 · 보스는 희귀 이상을 떨어뜨린다", W / 2, P + 123, 11, PAL.dim, "center", false)
	card(8, P + 158, W - 16, 66)
	px.text("보관함", 18, P + 170, 11, PAL.trim_hi, "left")
	for i in 2:
		var slot: String = ["weapon", "armor"][i]
		var y := P + 184 + i * 28
		var st: Array = s.stash[slot]
		px.text("무기" if slot == "weapon" else "갑옷", 18, y, 11, PAL.muted, "left", false)
		for k in 4: px.text(str(st[k]), 58 + k * 30, y, 11, Game.RARITY[k].color if st[k] > 0 else PAL.dim, "left")
		var m := Game.merge_target(slot)
		button(_btn("merge:" + slot), "%s%d→%s" % [Game.RARITY[m].name, int(Game.tune("mergeNeed")), Game.RARITY[m + 1].name] if m >= 0 else "합성 (%d개)" % int(Game.tune("mergeNeed")), "", m >= 0, m >= 0)

func _draw_adventure() -> void:
	var s := Game.state
	var P := PANEL_Y
	var view: String = s.get("advView", "dungeon")
	for bt in buttons_cache:
		if not bt.id.begins_with("av:"): continue
		var on: bool = view == bt.id.substr(3)
		card(bt.x, bt.y, bt.w, bt.h, PAL.trim if on else Color("b8a888"), Color("ffe9a6") if on else PAL.leather_hi)
		px.text(bt.label, bt.x + bt.w / 2, bt.y + bt.h / 2, 11, PAL.ink if on else PAL.muted)
	if view == "dungeon": _draw_dungeons(P + 36)
	elif view == "exped": _draw_expeds(P + 36)
	elif view == "pet": _draw_pets(P + 36)
	elif view == "relic": _draw_relics(P + 36)
	else: _draw_rank(P + 36)

## Pets: hatch eggs, every pet adds its bonus per level, tap one to have it follow the party.
func _draw_pets(y: float) -> void:
	var s := Game.state
	card(8, y, W - 16, 44, PAL.trim, Color("fff3d0"))
	var egg := px.texture("pet_egg")
	if egg != null: draw_texture(egg, Vector2(14, y + 6))
	px.text("펫 알 %d개" % s.eggs, 52, y + 14, 11, PAL.ink, "left")
	px.text("원정·요일 던전·챕터 보스에서 얻는다", 52, y + 30, 11, PAL.muted, "left", false)
	button(_btn("hatch"), "부화", "", s.eggs > 0, s.eggs > 0)
	for i in Game.PETS.size():
		var p: Dictionary = Game.PETS[i]
		var b := _btn("pet:" + p.id)
		var lv := Game.pet_lv(p.id)
		var on: bool = s.pet == p.id
		card(b.x, b.y, b.w, b.h, PAL.trim if on else (Color("8a5ac8") if lv > 0 else Color("b8a888")), Color("fff1c8") if on else PAL.leather_hi)
		px.sprite(p.id, b.x + 24, b.y + b.h - 2, {"dark": lv == 0})
		px.text((p.name + " Lv%d" % lv) if lv > 0 else "???", b.x + 50, b.y + 13, 11, PAL.ink if lv > 0 else PAL.dim, "left")
		if lv > 0: px.text(Game.pet_desc(i) + (" · 동행" if on else ""), b.x + 50, b.y + 30, 11, PAL.trim_hi if on else PAL.gem, "left", false)
		else: px.text("알에서 태어난다", b.x + 50, b.y + 30, 11, PAL.dim, "left", false)

## Relics: a 3x3 grid (tap one), its effect now and next, the upgrade, and the three sets below.
func _draw_relics(y: float) -> void:
	var s := Game.state
	var sel: int = clampi(s.relicSel, 0, Game.RELICS.size() - 1)
	for i in Game.RELICS.size():
		var b := _btn("rl:%d" % i)
		var lv := Game.relic_lv(i)
		var on := i == sel
		card(b.x, b.y, b.w, b.h, PAL.trim_hi if on else (PAL.trim if lv > 0 else Color("b8a888")), Color("fff1c8") if on else PAL.leather_hi)
		px.icon_tex("relic_%d" % i, b.x + 5, b.y + 4, lv == 0)
		if lv > 0: px.text_outlined(str(lv), b.x + b.w - 5, b.y + b.h - 7, 11, Color("ffe9a6") if lv < int(Game.tune("relicMaxLv")) else PAL_DARK.good, "right")
	# detail of the selected relic
	var dx := 142.0
	var r: Dictionary = Game.RELICS[sel]
	var lv := Game.relic_lv(sel)
	var top := int(Game.tune("relicMaxLv"))
	card(dx, y, W - dx - 8, 130, PAL.trim, Color("fff3d0"))
	px.text(r.name if lv > 0 else "??? (" + r.name + ")", dx + 8, y + 12, 11, PAL.ink if lv > 0 else PAL.dim, "left")
	px.text("Lv%d / %d" % [lv, top] if lv > 0 else "미획득", W - 16, y + 12, 11, PAL.trim_hi if lv > 0 else PAL.dim, "right")
	if lv > 0:
		px.text("지금 " + Game.relic_desc(sel), dx + 8, y + 30, 11, PAL.gem, "left", false)
		px.text(("다음 " + Game.relic_desc(sel, lv + 1)) if lv < top else "최대 레벨", dx + 8, y + 46, 11, PAL.good if lv < top else PAL.muted, "left", false)
	else:
		px.text("효과 " + Game.relic_desc(sel, 1), dx + 8, y + 30, 11, PAL.muted, "left", false)
	px.text("얻는 곳: " + Game.relic_from(sel), dx + 8, y + 62, 11, PAL.muted, "left", false)
	px.icon_tex("relic_shard", dx + 6, y + 94)
	px.text("유물 조각 %d" % s.shards, dx + 40, y + 102, 11, PAL.ink, "left")
	var ub := _btn("rlup")
	if lv == 0: button(ub, "잠김", "", false, false)
	elif lv >= top: button(ub, "최대", "", false, false)
	else:
		var ok := Game.relic_can_up(sel)
		button(ub, "강화 %d" % Game.relic_cost(sel), "", ok, ok)
	# sets
	for k in Game.RELIC_SETS.size():
		var st: Dictionary = Game.RELIC_SETS[k]
		var sy := y + 134 + k * 18
		var slv := Game.set_lv(k)
		card(8, sy, W - 16, 16, PAL.trim if slv > 0 else Color("b8a888"), Color("fff1c8") if slv > 0 else PAL.leather_hi)
		var have := 0
		for i in st.of: have += 1 if Game.has_relic(i) else 0
		px.text(st.name, 14, sy + 8, 11, PAL.ink if slv > 0 else PAL.muted, "left")
		px.text(("세트 Lv%d · " % slv + Game.set_desc(k)) if slv > 0 else "%d/3 · %s" % [have, Game.set_desc(k, 1)], W - 14, sy + 8, 11, PAL.gem if slv > 0 else PAL.dim, "right", false)

## Expeditions: four places opened by chapter progress, two at a time, real hours, a bonus hero.
func _draw_expeds(y: float) -> void:
	var s := Game.state
	for i in Game.EXPEDS.size():
		var e: Dictionary = Game.EXPEDS[i]
		var cy := y + i * 47
		var open := Game.exped_open(e)
		var left := Game.exped_left(e.id)
		card(8, cy, W - 16, 44, PAL.trim if left == 0.0 else (Color("5a7ac0") if left > 0 else Color("b8a888")), Color("fff3d0") if left == 0.0 else PAL.leather_hi)
		px.rect(11, cy + 1, 42, 42, PAL_PANEL.black)
		px.portrait(Game.hero_sprite(e.hero), 12, cy + 2, not open or s.lv[e.hero] == 0)
		if not open:
			px.text("???", 58, cy + 14, 11, PAL.dim, "left")
			px.text("%s에 닿으면 열린다" % Game.stage_label(int(e.zone) * Game.per_chapter() + 1), 58, cy + 30, 11, PAL.dim, "left", false)
			button(_btn("ex:" + e.id), "잠김", "", false, false)
			continue
		var hero: Dictionary = Game.HEROES[["knight", "archer", "cleric", "pyro"].find(e.hero)]
		px.text("%s · %d시간" % [e.name, int(e.hours)], 58, cy + 10, 11, PAL.ink, "left")
		px.text("보상 " + Game.reward_text(Game.exped_reward(e)), 58, cy + 22, 11, PAL.gem, "left", false)
		px.text("%s 별마다 +%d%%" % [hero.name, int(Game.tune("expedStarBonus") * 100)], 58, cy + 34, 11, PAL.muted, "left", false)
		var b := _btn("ex:" + e.id)
		if left == 0.0: button(b, "받기", "", true, true)
		elif left > 0: button(b, Game.fmt_time(int(left)), "", false, false)
		else:
			var ok: bool = Game.exped_busy() < int(Game.tune("expedSlots"))
			button(b, "출발" if ok else "슬롯 가득", "", ok, false)

## The crypt (keys), today's weekday dungeon (tickets) and the tower of trials (a floor record).
func _draw_dungeons(y: float) -> void:
	var s := Game.state
	var rows := [
		["door", "지하묘지 B%d" % s.floor, "보스 2 · %d초" % int(Game.tune("dungeonTime") + Game.frost_bonus()),
			"보상 강화석 %d · 두루마리 %d" % [int(Game.tune("dungeonStones")) * s.floor * 2, (int(Game.tune("dungeonScrolls")) + s.floor / 2) * 2], Color("8a5ac8"), Color("f1e6fb"), PAL.soul],
		["coin", "요일 던전 · " + Game.WDAY[Game.weekday()].name, "보물 미믹 1 · %d초 · 오늘 남은 입장 %d" % [int(Game.tune("wdayTime")), s.wdayTickets],
			"보상 " + Game.reward_text(Game.wday_reward()), Color("c89a3a"), Color("fff3d0"), PAL.gold],
		["crown", "시련의 탑 %d층" % s.tower, "수호자 1 · %d초 · 층마다 강해진다" % int(Game.tune("towerTime")),
			"첫 돌파 " + Game.reward_text(Game.tower_reward(s.tower)), Color("5a7ac0"), Color("e6eefb"), PAL.gem],
	]
	for i in 3:
		var r: Array = rows[i]
		var cy := y + i * 62
		card(8, cy, W - 16, 58, r[4], r[5])
		if r[0] == "coin": coin(28, cy + 28, 2)
		else: icon(r[0], 16, cy + 12, 3)
		px.text(r[1], 50, cy + 12, 11, r[6], "left")
		px.text(r[2], 50, cy + 27, 11, PAL.muted, "left", false)
		px.text(r[3], 50, cy + 42, 11, PAL.gem, "left", false)
	var free: bool = s.mode == "stage"
	button(_btn("dungeon"), "입장", "%d/%d" % [s.keys, int(Game.tune("keysMax"))], free and s.keys > 0, free and s.keys > 0, "key")
	button(_btn("wday"), "입장", "%d/%d" % [s.wdayTickets, int(Game.tune("wdayTickets"))], free and s.wdayTickets > 0, free and s.wdayTickets > 0, "coin")
	button(_btn("tower"), "도전", "", free, free)

## Promotion trial and the spirits who join at each rank.
func _draw_rank(y: float) -> void:
	var s := Game.state
	var next: int = s.rank + 1
	var top := next >= Game.RANKS.size()
	card(8, y, W - 16, 60, Color("5a7ac0"), Color("e6eefb"))
	icon("crown", 16, y + 18, 3)
	px.text("최고 서열 " + Game.RANKS[s.rank] if top else "%s → %s" % [Game.RANKS[s.rank], Game.RANKS[next]], 50, y + 12, 11, PAL.trim_hi, "left")
	if not top:
		px.text("조건: 최고 %s (지금 %s)" % [Game.stage_label(Game.rank_req(next)), Game.stage_label(s.bestStage)], 50, y + 27, 11, PAL.good if s.bestStage >= Game.rank_req(next) else PAL.muted, "left", false)
		var outfit: bool = next == int(Game.tune("knightCostumeRank1")) or next == int(Game.tune("knightCostumeRank2"))
		px.text("보상: 피해 x%s%s%s" % [Game.fmt(Game.tune("rankBonus")), " · 슬롯" if next <= 2 else "", " · 카인 새 의상" if outfit else ""], 50, y + 42, 11, PAL.gem, "left", false)
	var ok_t: bool = not top and s.mode == "stage" and s.bestStage >= Game.rank_req(next)
	button(_btn("trial"), "시험", "", ok_t, ok_t)
	for sp in Game.SPIRITS:
		var b := _btn("spirit:" + sp.id)
		var lv := Game.spirit_lv(sp.id)
		var on: bool = s.spirit == sp.id
		card(b.x, b.y, b.w, b.h + 28, PAL.trim_hi if on else (PAL.trim if lv > 0 else Color("6a6a88")), Color("fff1c8") if on else PAL.leather_hi)
		px.sprite(sp.sprite, b.x + 18, b.y + 44, {"dark": lv == 0})
		px.text(sp.name if lv > 0 else "???", b.x + 36, b.y + 12, 11, PAL.ink if lv > 0 else PAL.dim, "left")
		px.text("Lv%d%s" % [lv, " · 장착" if on else ""] if lv > 0 else Game.RANKS[sp.rank] + "에 합류", b.x + 36, b.y + 26, 11, PAL.trim_hi if on else PAL.muted, "left", false)
		if lv > 0: px.text(Game.spirit_desc(sp.id, lv), b.x + 36, b.y + 40, 11, PAL.gem, "left", false)
		var ub := _btn("spup:" + sp.id)
		if lv > 0:
			var c := Game.spirit_cost(sp.id)
			button(ub, "강화 %d" % c, "", s.stones >= c, s.stones >= c)
			icon("gem", ub.x + 8, ub.y + 8)
		else:
			button(ub, "잠김", "", false, false)

func _quest_row(y: float, title: String, sub: String, p: float, b: Dictionary, label: String, ok: bool, done: bool) -> void:
	card(8, y - 2, W - 16, 30, Color("5aa05a") if done else Color("b8a888"), Color("e4f4dc") if done else PAL.leather_hi)
	px.text(title, 16, y + 7, 11, PAL.dim if done else PAL.ink, "left")
	px.text(sub, 16, y + 20, 11, PAL.gem, "left", false)
	if p >= 0: bar(214, y + 12, 54, 4, p, PAL.torch)
	button(b, label, "", ok, ok)

func _draw_quests() -> void:
	var s := Game.state
	var P := PANEL_Y
	for b in buttons_cache:
		if not b.id.begins_with("qv:"): continue
		var v: String = b.id.substr(3)
		var on: bool = s.questView == v
		card(b.x, b.y, b.w, b.h, PAL.trim if on else Color("b8a888"), Color("ffe9a6") if on else PAL.leather_hi)
		px.text(b.label, b.x + b.w / 2, b.y + b.h / 2, 11, PAL.trim_hi if on else PAL.muted)
	match s.questView:
		"daily":
			for i in Game.DAILY.size():
				var q: Dictionary = Game.DAILY[i]
				var need := Game.tune(q.need)
				var have := minf(float(s.daily.prog.get(q.id, 0)), need)
				var got: bool = s.daily.claimed.get(q.id, false)
				_quest_row(P + 38 + i * 31, "%s %s/%s" % [q.name, Game.fmt(have), Game.fmt(need)], Game.reward_text(q.reward), have / need, _btn("qd:%d" % i), "완료" if got else "받기", Game.daily_done(q) and not got, got)
			var all := Game.all_daily_claimed()
			_quest_row(P + 193, "오늘의 임무 전부 완료", Game.reward_text(Game.DAILY_BONUS), -1, _btn("qbonus"), "완료" if s.daily.bonus else "받기", all and not s.daily.bonus, s.daily.bonus)
		"ach":
			for i in Game.ACH.size():
				var a: Dictionary = Game.ACH[i]
				var tier := Game.ach_tier(a)
				var top: bool = tier >= a.tiers.size()
				var need: int = a.tiers[mini(tier, a.tiers.size() - 1)]
				_quest_row(P + 38 + i * 31, "%s %s/%s" % [a.name, Game.fmt(mini(Game.ach_value(a), need)), Game.fmt(need)], "모든 단계 달성" if top else Game.reward_text(Game.ach_reward(a, tier)), minf(1.0, float(Game.ach_value(a)) / need), _btn("qa:" + a.id), "완료" if top else "받기", Game.ach_ready(a), top)
		_:
			var cur: int = int(s.attend.idx) % Game.ATTEND.size()
			var can := Game.can_attend()
			for i in Game.ATTEND.size():
				var x := 10 + (i % 4) * 86
				var y := P + 38 + (i / 4) * 72
				var got := i < cur or (not can and i == cur - 1)
				var today := can and i == cur
				card(x, y, 82, 66, PAL.trim_hi if today else (Color("3a5a3a") if got else Color("b8a888")), Color("8a5a14") if today else (Color("1e2a1e") if got else PAL.leather_hi))
				px.text("%d일째" % (i + 1), x + 41, y + 10, 11, PAL.trim_hi if today else PAL.muted)
				var r: Dictionary = Game.ATTEND[i]
				var key: String = r.keys()[0]
				icon({"stones": "gem", "scrolls": "scroll", "souls": "soul", "keys": "key"}[key], x + 32, y + 22, 2)
				px.text(Game.reward_text({key: r[key]}), x + 41, y + 52, 11, PAL.dim if got else PAL.ink)
			button(_btn("qatt"), "오늘 출석하기 (%d일째)" % (cur + 1) if can else "내일 다시 오세요", "", can, can)

func _draw_rebirth() -> void:
	var s := Game.state
	var P := PANEL_Y
	var gain := Game.embers_for(s.maxStage)
	var ok: bool = gain > 0 and s.mode == "stage"
	card(8, P + 6, W - 16, 152, Color("8a3a1a"), PAL.leather_hi)
	flame(W / 2, P + 30, 3)
	px.text("잿불 %d개 · 모든 피해·금화 x%s" % [s.embers, Game.fmt(Game.ember_mult())], W / 2, P + 58, 11, PAL.ember)
	px.text("환생하면 스테이지·금화·레벨이 처음으로 돌아간다.", W / 2, P + 80, 11, PAL.muted, "center", false)
	px.text("서열·별·장비·스킬·정령·재료는 그대로 남는다.", W / 2, P + 96, 11, PAL.muted, "center", false)
	px.text("이번 행군 최고 %s" % Game.stage_label(s.maxStage), W / 2, P + 118, 11, PAL.ink)
	px.text("지금 환생하면 잿불 +%d  →  x%s" % [gain, Game.fmt(1 + (s.embers + gain) * Game.tune("emberBonus"))] if gain > 0 else "%s에 닿으면 환생할 수 있다" % Game.stage_label(int(Game.tune("prestigeMinStage"))), W / 2, P + 138, 11, PAL.torch_hi if gain > 0 else PAL.dim)
	button(_btn("rebirth"), "한 번 더 누르면 환생" if s.confirm > 0 else "환생하기", "", ok, ok)

func _draw_away() -> void:
	PAL = PAL_PANEL
	_draw_away_body()
	PAL = PAL_DARK

func _draw_away_body() -> void:
	var a = Game.state.away
	if a == null: return
	_shade(0.78)
	wood_frame(26, 170, W - 52, 270)
	ribbon(W / 2, 162, 200, "방치 보상 상자")
	var t: float = Game.state.t
	var cx := W / 2.0
	var cy := 248.0
	px.disc(cx, cy - 6, 34 + roundi(sin(t * 4) * 2), Color(1, 0.82, 0.47, 0.12))
	px.rect(cx - 30, cy - 4, 60, 30, PAL.black); px.rect(cx - 28, cy - 2, 56, 26, PAL.wood); px.rect(cx - 28, cy + 6, 56, 3, PAL.trim); px.rect(cx - 4, cy + 4, 8, 8, PAL.trim_hi)
	px.rect(cx - 30, cy - 22, 60, 16, PAL.black); px.rect(cx - 28, cy - 20, 56, 12, PAL.wood_hi); px.rect(cx - 28, cy - 12, 56, 2, PAL.trim)
	px.text("자리를 비운 %s 동안 선봉대가 모은 것" % Game.fmt_time(a.secs), cx, 296, 11, PAL.muted, "center", false)
	coin(cx - 60, 322, 2)
	px.text("+" + Game.fmt(a.gold), cx - 44, 322, 20, PAL.gold, "left")
	var items := [["gem", a.stones, PAL.gem], ["scroll", a.scrolls, PAL.scroll], ["soul", a.souls, PAL.soul]]
	for i in items.size():
		var x := cx - 90 + i * 64
		icon(items[i][0], x, 350, 2)
		px.text("+" + Game.fmt(items[i][1]), x + 20, 358, 11, items[i][2], "left")
	px.text_outlined("탭해서 받기", cx, 410, 18, PAL.ink)

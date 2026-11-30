## The whole game's state and rules: the road, the party, gear, skills, the crypt,
## ranks, spirits, rebirth and the reasons to come back (idle chest, daily orders,
## attendance, achievements). Autoloaded as `Game`. Rendering only reads from here.
##
## Every gameplay number comes from `assets/data/balance.json` through `tune()`.
## Design record: design/game-brief.md.
extends Node

signal toasted(message: String, color: Color)
signal popped(title: String, lines: PackedStringArray, color: Color)
signal sound(name: String)
signal results_reached

const BALANCE_PATH := "res://assets/data/balance.json"
const STORY_PATH := "res://assets/data/story_comics.json"
const SAVE_PATH := "user://save.json"
const SAVE_VERSION := 3

## Colours the rules hand to the renderer for toasts, popups and numbers.
const C_INK := Color("f3e6cc")
const C_MUTED := Color("c4ad8a")
const C_GOLD := Color("f6c453")
const C_TORCH := Color("ff9a3c")
const C_TORCH_HI := Color("ffd27a")
const C_THREAT := Color("e04848")
const C_EMBER := Color("ff6a2a")
const C_HOLY := Color("ffe9a6")
const C_GEM := Color("5fb6ff")
const C_SOUL := Color("c084ff")
const C_SCROLL := Color("e8d3a8")
const C_TRIM_HI := Color("ffe08a")
const C_GOOD := Color("8ee27a")

const HEROES := [
	{"id": "knight", "name": "카인", "role": "검사 · 탭", "cost": "knightCost", "dps": "knightDps", "every": "knightInterval"},
	{"id": "archer", "name": "리라", "role": "엘프 궁수 · 연사", "cost": "archerCost", "dps": "archerDps", "every": "archerInterval"},
	{"id": "cleric", "name": "엘린", "role": "사제 · 아군 강화", "cost": "clericCost", "dps": "clericDps", "every": "clericInterval"},
	{"id": "pyro", "name": "노아", "role": "마법사 · 폭발", "cost": "pyroCost", "dps": "pyroDps", "every": "pyroInterval"},
]
## Monsters by zone (meadow, forest, village, wasteland, castle, abyss): three each, picked at random.
const ZONE_ENEMIES := [
	[{"id": "m_slime", "name": "초원 슬라임", "fly": false}, {"id": "m_shroom", "name": "심술 버섯", "fly": false}, {"id": "m_hound", "name": "떠돌이 들개", "fly": false}],
	[{"id": "m_wolf", "name": "숲 늑대", "fly": false}, {"id": "m_treant", "name": "꼬마 나무정령", "fly": false}, {"id": "m_wasp", "name": "독침 벌", "fly": true}],
	[{"id": "m_ghost", "name": "떠도는 유령", "fly": true}, {"id": "m_skeleton", "name": "해골 병사", "fly": false}, {"id": "m_bat", "name": "흡혈 박쥐", "fly": true}],
	[{"id": "m_lizard", "name": "불꽃 도마뱀", "fly": false}, {"id": "m_golem", "name": "용암 골렘", "fly": false}, {"id": "m_imp", "name": "화염 임프", "fly": true}],
	[{"id": "m_dknight", "name": "악마 기사", "fly": false}, {"id": "m_gargoyle", "name": "가고일", "fly": true}, {"id": "m_cultist", "name": "뿔가면 광신도", "fly": false}],
	[{"id": "m_tentacle", "name": "심연 촉수", "fly": false}, {"id": "m_crystal", "name": "수정 마물", "fly": false}, {"id": "m_eye", "name": "그림자 눈알", "fly": true}],
]
## One boss per chapter, met at stage x-10; the last is the demon king at 5-10. In the abyss they return in turn.
const BOSSES := [
	{"id": "boss_ch1", "name": "킹 슬라임", "fly": false}, {"id": "boss_ch2", "name": "고목 수호자", "fly": false},
	{"id": "boss_ch3", "name": "망령 기사", "fly": false}, {"id": "boss_ch4", "name": "화염 비룡", "fly": false},
	{"id": "boss_ch5", "name": "마왕", "fly": false},
]
const CRYPT := [{"id": "boss_ch3", "name": "지하묘지 망령 기사", "fly": false}, {"id": "boss_ch4", "name": "지하 화염 비룡", "fly": false}]
const EXAMINER := {"id": "boss_examiner", "name": "기사단 시험관", "fly": false}
## Weekday dungeons, indexed by weekday (0 = Sunday): what the day's treasure keeper drops.
const WDAY := [
	{"name": "보물 창고", "res": "all"}, {"name": "황금 동굴", "res": "gold"}, {"name": "강화석 광산", "res": "stones"},
	{"name": "영혼의 제단", "res": "souls"}, {"name": "황금 동굴", "res": "gold"}, {"name": "강화석 광산", "res": "stones"},
	{"name": "영혼의 제단", "res": "souls"},
]
const WDAY_BOSS := {"id": "boss_mimic", "name": "보물 미믹", "fly": false}
const SKILLS := [
	{"id": "slash", "name": "잿불 베기", "icon": "icon_slash", "cd": "slashCd", "unlock": "slashUnlock"},
	{"id": "rain", "name": "화살비", "icon": "icon_rain", "cd": "rainCd", "unlock": "rainUnlock"},
	{"id": "sanct", "name": "성역의 빛", "icon": "icon_sanct", "cd": "sanctCd", "unlock": "sanctUnlock"},
	{"id": "storm", "name": "화염 폭풍", "icon": "icon_storm", "cd": "stormCd", "unlock": "stormUnlock"},
	{"id": "cry", "name": "전투의 함성", "icon": "icon_cry", "cd": "cryCd", "unlock": "cryUnlock"},
	{"id": "gold", "name": "황금의 손길", "icon": "icon_gold", "cd": "goldCd", "unlock": "goldUnlock"},
]
const SPIRITS := [
	{"id": "fire", "sprite": "spirit_fire", "name": "불씨 정령", "rank": 1},
	{"id": "frost", "sprite": "spirit_frost", "name": "서리 정령", "rank": 2},
	{"id": "light", "sprite": "spirit_light", "name": "빛 정령", "rank": 3},
]
const RANKS := ["견습 기사", "종자", "정기사", "기사장", "성기사", "잿불 성기사"]
const RARITY := [
	{"name": "일반", "color": Color("d8d2c6"), "k": "gearCommon"}, {"name": "희귀", "color": Color("5fb6ff"), "k": "gearRare"},
	{"name": "영웅", "color": Color("c97cff"), "k": "gearEpic"}, {"name": "전설", "color": Color("ffb02e"), "k": "gearLegend"},
]
const GEAR_NAMES := {
	"weapon": ["녹슨 장검", "기사의 장검", "흑철 대검", "잿불 군주살해자"],
	"armor": ["누더기 사슬갑옷", "순례자의 흉갑", "흑철 판금", "잿불 성갑"],
}
const MILESTONES := [25, 50, 100, 200, 400]
## Expeditions: send the party's shadow to a place for real hours; rewards wait when you return.
## `zone` unlocks it (best stage reaches that chapter), `hero` doubles as the bonus hero (+ per star).
const EXPEDS := [
	{"id": "patrol", "name": "초원 순찰", "zone": 0, "hours": 1, "hero": "knight", "res": ["gold"]},
	{"id": "herbs", "name": "숲의 약초 채집", "zone": 1, "hours": 2, "hero": "archer", "res": ["scrolls", "stones"]},
	{"id": "ruins", "name": "폐허 탐사", "zone": 2, "hours": 4, "hero": "cleric", "res": ["souls", "stones"]},
	{"id": "vein", "name": "화산 광맥", "zone": 3, "hours": 8, "hero": "pyro", "res": ["stones", "souls"]},
]

## Pets: hatched from eggs, every pet owned adds its bonus per level (a collection), one follows
## the party. `k` names the per-level value in balance.json.
const PETS := [
	{"id": "p_sheep", "name": "솜뭉치 양", "desc": "금화 +%d%%", "k": "petGold"},
	{"id": "p_squirrel", "name": "도토리 다람쥐", "desc": "탭 피해 +%d%%", "k": "petTap"},
	{"id": "p_ghost", "name": "꼬마 유령", "desc": "보스 제한시간 +%d초", "k": "petBossTime"},
	{"id": "p_salamander", "name": "아기 불도마뱀", "desc": "파티 피해 +%d%%", "k": "petDamage"},
	{"id": "p_owl", "name": "밤부엉이", "desc": "원정 보상 +%d%%", "k": "petExped"},
	{"id": "p_fox", "name": "수정 여우", "desc": "치명타 확률 +%d%%", "k": "petCrit"},
]

## Evolution costumes: index 0 is the starting outfit, 1 from costumeStars1 stars, 2 from costumeStars2.
## Sprites are <id>_t1 / <id>_t2 (tools/charmaker/costume.py recolours the outfit only).
const COSTUMES := {
	"knight": ["시골 청년", "견습 검사", "왕국 기사"],
	"archer": ["숲의 망토", "가을 숲 사수", "달빛 숲의 사수"],
	"cleric": ["순백의 법의", "벚꽃 사제", "성광의 대사제"],
	"pyro": ["밤하늘 로브", "별빛 마도사", "심홍 대마법사"],
}
## Each hero's ultimate: the gauge fills as the hero attacks; full, it fires on a tap or by itself under AUTO.
const ULTS := {
	"knight": {"name": "천공 대검", "desc": "파티 피해 x%s 일격"},
	"archer": {"name": "폭풍의 화살비", "desc": "화살 %d발이 쏟아진다"},
	"cleric": {"name": "성광의 축복", "desc": "%d초 동안 모든 피해 증가"},
	"pyro": {"name": "메테오", "desc": "파티 피해 x%s 폭발 + 화상"},
}
## Relics: one per chapter boss (won the first time it falls), four more from the tower, the weekday
## dungeon and the abyss. Kept through rebirth, levelled with relic shards. `k` names the balance value;
## `kind` says how the value applies: "pct" a +% multiplier, "mult" a straight multiplier, "flat" added as is.
const RELICS := [
	{"name": "초원의 깃털", "desc": "금화 +%s%%", "k": "relicGold", "kind": "pct", "from": "1챕터 보스 첫 처치"},
	{"name": "숲의 정수", "desc": "모든 피해 +%s%%", "k": "relicDamage", "kind": "pct", "from": "2챕터 보스 첫 처치"},
	{"name": "간수의 열쇠", "desc": "탭 피해 +%s%%", "k": "relicTap", "kind": "pct", "from": "3챕터 보스 첫 처치"},
	{"name": "비룡의 심장", "desc": "보스 피해 +%s%%", "k": "relicBoss", "kind": "pct", "from": "4챕터 보스 첫 처치"},
	{"name": "마왕의 왕관", "desc": "모든 피해 x%s", "k": "relicCrown", "kind": "mult", "from": "마왕 첫 처치"},
	{"name": "시련의 모래시계", "desc": "보스 제한시간 +%s초", "k": "relicTime", "kind": "flat", "from": "시련의 탑 %d층 돌파"},
	{"name": "미믹의 금니", "desc": "금화 +%s%%", "k": "relicMimic", "kind": "pct", "from": "요일 던전 첫 승리"},
	{"name": "심연의 눈", "desc": "치명타 확률 +%s%%", "k": "relicCrit", "kind": "pct", "from": "심연 %d층 보스 처치"},
	{"name": "탑주의 홀", "desc": "탭 피해 +%s%%", "k": "relicSceptre", "kind": "pct", "from": "시련의 탑 %d층 돌파"},
]
## Relic sets: owning all three gives the bonus, times the lowest level among them (the set level).
const RELIC_SETS := [
	{"name": "여정의 시작", "of": [0, 1, 2], "desc": "모든 피해 +%d%%", "k": "setJourney", "kind": "damage"},
	{"name": "마왕 토벌대", "of": [3, 4, 7], "desc": "보스 피해 +%d%%", "k": "setSlayer", "kind": "boss"},
	{"name": "시련의 증표", "of": [5, 6, 8], "desc": "금화 +%d%%", "k": "setTrial", "kind": "gold"},
]
## Tutorial steps, in order. A step shows once its "when" holds and closes once its "done" holds
## (see tut_when / tut_done); "ack" steps also close when the guide box is tapped.
## `who` speaks (a hero id), `target` names the button the hand points at ("field" = the enemy).
const TUTORIAL := [
	{"id": "tap", "who": "knight", "target": "field", "say": "몬스터는 장작이랑 비슷해.\n화면을 톡톡 눌러서 직접 패 보자!"},
	{"id": "upgrade", "who": "knight", "target": "buy:0", "say": "금화가 모였다! [강화]로 나를 키우자.\n면접 전에 근육 좀 붙여야지…"},
	{"id": "hire", "who": "knight", "target": "buy:1", "say": "동료를 고용할 수 있다!\n길을 안다는 엘프가 있다던데…?"},
	{"id": "skill", "who": "archer", "target": "cast:0", "ack": true, "say": "스킬 칸을 눌러 직접 써도 되고,\nAUTO가 켜져 있으면 알아서 써 줘!"},
	{"id": "boss", "who": "archer", "target": "bossbar", "ack": true, "say": "보스야! 빨간 시간 막대가 닳기 전에 잡자.\n못 잡으면 강해져서 다시 도전!"},
	{"id": "gear", "who": "archer", "target": "equip", "say": "장비가 떨어졌어!\n장비 탭에서 [장착]해 봐."},
	{"id": "dungeon", "who": "knight", "target": "dungeon", "say": "열쇠가 있다! 모험 탭의 지하묘지에서\n강화석을 캐 오자. 장작보다 무겁겠지…"},
	{"id": "rebirth", "who": "cleric", "target": "rebirth", "say": "보스가 너무 세다면… 환생해 봐요!\n잿불을 모으면 더 강하게 다시 시작해요."},
]

## Chapter names, one backdrop zone each; the last entry is the endless abyss past the demon king.
const ZONE_NAMES := ["푸른 초원", "어둠의 숲", "무너진 마을", "불타는 황야", "마왕성", "심연"]
const DAILY := [
	{"id": "kills", "name": "몬스터 처치", "need": "dailyKills", "reward": {"stones": 30}},
	{"id": "taps", "name": "직접 베기 (탭)", "need": "dailyTaps", "reward": {"scrolls": 3}},
	{"id": "ups", "name": "동료 강화", "need": "dailyUps", "reward": {"souls": 3}},
	{"id": "casts", "name": "스킬 사용", "need": "dailyCasts", "reward": {"stones": 20}},
	{"id": "dungeons", "name": "지하묘지 돌파", "need": "dailyDungeons", "reward": {"keys": 1, "scrolls": 2}},
]
const DAILY_BONUS := {"souls": 5, "stones": 50}
const ATTEND := [{"stones": 20}, {"scrolls": 3}, {"keys": 2}, {"souls": 5}, {"stones": 60}, {"scrolls": 6}, {"souls": 15, "stones": 100}]
## Achievement chains: each tier pays once; `reward` is per tier index.
const ACH := [
	{"id": "stage", "name": "최고 스테이지", "tiers": [10, 20, 30, 50, 80], "reward": "souls", "per": 5},
	{"id": "boss", "name": "보스 처치", "tiers": [3, 10, 30, 100], "reward": "scrolls", "per": 3},
	{"id": "kills", "name": "몬스터 처치", "tiers": [500, 2000, 10000, 50000], "reward": "stones", "per": 40},
	{"id": "rebirth", "name": "환생", "tiers": [1, 3, 10], "reward": "souls", "per": 10},
	{"id": "rank", "name": "기사단 서열", "tiers": [1, 2, 3, 4, 5], "reward": "scrolls", "per": 4},
	{"id": "crypt", "name": "지하묘지 층", "tiers": [3, 6, 10, 20], "reward": "stones", "per": 80},
]
const RES_NAMES := {"shards": "유물 조각", "stones": "강화석", "scrolls": "두루마리", "souls": "영혼석", "keys": "열쇠", "gold": "금화"}
## Saved across rebirth.
const KEEP := ["tut", "shards", "relicLv", "wdayWins", "pets", "pet", "eggs", "story", "exped", "relics", "tower", "wdayTickets", "wdayDay", "embers", "rebirths", "gear", "stash", "stones", "scrolls", "souls", "keys", "keyT", "rank", "stars", "skillLv",
	"slots", "spirit", "spiritLv", "floor", "bestStage", "beatGoal", "playTime", "autoSkill", "daily", "attend", "ach", "stats"]

var balance: Dictionary = {}
## Comic scenes by id (assets/data/story_comics.json); main.gd shows them when queued.
var story_data: Dictionary = {}
var state: Dictionary = {}
var rng := RandomNumberGenerator.new()
var results_pending := 0.0

func _ready() -> void:
	load_balance()
	reset()

## Reads every tuning value. Missing file means the game cannot be balanced: fail loudly.
func load_balance() -> void:
	var f := FileAccess.open(BALANCE_PATH, FileAccess.READ)
	assert(f != null, "balance.json missing")
	balance = JSON.parse_string(f.get_as_text())
	var sf := FileAccess.open(STORY_PATH, FileAccess.READ)
	if sf != null: story_data = JSON.parse_string(sf.get_as_text())

## A tuning value by its key in balance.json.
func tune(key: String) -> float:
	return float(balance.get(key, 0.0))

# ---- State ------------------------------------------------------------------------------

func fresh_run(keep: Dictionary = {}) -> Dictionary:
	var s := {
		"t": 0.0, "gold": 0.0, "stage": 1, "kills": 0, "maxStage": 1, "bestStage": 1,
		"embers": 0, "rebirths": 0,
		"lv": {"knight": 1, "archer": 0, "cleric": 0, "pyro": 0}, "stars": {"knight": 0, "archer": 0, "cleric": 0, "pyro": 0},
		"gear": {"weapon": null, "armor": null}, "drop": null, "stash": {"weapon": [0, 0, 0, 0], "armor": [0, 0, 0, 0]},
		"stones": 0, "scrolls": 0, "souls": 0, "keys": int(tune("keysStart")), "keyT": 0.0,
		"rank": 0, "skillLv": {"slash": 1}, "slots": ["slash", null, null], "autoSkill": true, "skillCd": {}, "selSkill": "slash",
		"spirit": null, "spiritLv": {"fire": 0, "frost": 0, "light": 0}, "floor": 1,
		"buffs": {"sanct": 0.0, "cry": 0.0, "gold": 0.0, "burn": 0.0}, "rain": null, "cryTap": 0.0,
		"mode": "stage", "modeT": 0.0, "modeIdx": 0, "modeLoot": null, "ret": null,
		"farming": false, "bossT": 0.0, "enemy": null, "march": 0.0, "scroll": 0.0,
		"cd": {"knight": 0.0, "archer": 0.3, "cleric": 0.6, "pyro": 0.9}, "anim": {"knight": 0.0, "archer": 0.0, "cleric": 0.0, "pyro": 0.0},
		"floats": [], "shots": [], "sparks": [], "fx": [], "tab": "party", "taps": 0, "confirm": 0.0,
		"beatGoal": false, "playTime": 0.0, "saveT": 0.0, "dayT": 0.0, "away": null, "questView": "daily",
		"daily": {"day": "", "prog": {}, "claimed": {}, "bonus": false}, "attend": {"last": "", "idx": 0}, "ach": {},
		"stats": {"kills": 0, "bossKills": 0, "taps": 0, "ups": 0, "casts": 0, "dungeons": 0},
		"impacts": [], "vfx": [], "shake": 0.0, "hitstop": 0.0, "combo": 0, "comboT": 0.0,
		"exped": {}, "story": [], "storyQ": [], "pets": {}, "pet": null, "eggs": 0, "tut": 0, "shards": 0, "relicLv": {}, "relicSel": 0, "wdayWins": 0,
		"advView": "dungeon", "relics": [], "wdayTickets": int(tune("wdayTickets")), "wdayDay": "", "tower": 1,
		"ult": {"knight": 0.0, "archer": 0.0, "cleric": 0.0, "pyro": 0.0}, "cutin": null,
	}
	for k in KEEP:
		if keep.has(k) and keep[k] != null:
			s[k] = keep[k]
	return s

func reset() -> void:
	rng.seed = int(tune("seed"))
	state = fresh_run()
	check_day()
	spawn_enemy(true)
	story("intro")

## Queues a comic scene the first time its moment comes (intro, a hero joining, a chapter boss
## appearing or falling). Seen scenes never repeat, even after rebirth.
func story(id: String) -> void:
	if not story_data.has(id) or state.story.has(id): return
	state.story.append(id)
	state.storyQ.append(id)

func toast(msg: String, color: Color = C_INK) -> void:
	toasted.emit(msg, color)

func popup(title: String, lines: Array, color: Color = C_TORCH_HI) -> void:
	popped.emit(title, PackedStringArray(lines), color)

func sfx(name: String) -> void:
	sound.emit(name)

# ---- Rules: pure functions of state ------------------------------------------------------

func is_boss_stage(s: int) -> bool: return s % int(tune("bossEvery")) == 0
func boss_index(s: int) -> int: return int(s / int(tune("bossEvery"))) - 1
## Stages are counted 1, 2, 3... inside; players see chapters: 1-1 to 5-10, then abyss floors.
## Example: per = 10, chapters = 5 -> stage 23 is "3-3", stage 50 the demon king "5-10", stage 51 "심연 1층".
func per_chapter() -> int: return int(tune("stagesPerChapter"))
func last_story_stage() -> int: return per_chapter() * int(tune("chapters"))
func is_abyss(s: int) -> bool: return s > last_story_stage()
func chapter_of(s: int) -> int: return mini((s - 1) / per_chapter() + 1, int(tune("chapters")))
func stage_in_chapter(s: int) -> int: return (s - 1) % per_chapter() + 1
func abyss_floor(s: int) -> int: return s - last_story_stage()
func stage_label(s: int) -> String:
	return "심연 %d층" % abyss_floor(s) if is_abyss(s) else "%d-%d" % [chapter_of(s), stage_in_chapter(s)]
## The boss guarding stage s: the chapter's own boss, or in the abyss each in turn.
func boss_for(s: int) -> Dictionary:
	if is_abyss(s): return BOSSES[(abyss_floor(s) / int(tune("bossEvery")) - 1) % BOSSES.size()]
	return BOSSES[chapter_of(s) - 1]
func stage_hp(s: float) -> float: return tune("hpBase") * pow(tune("hpGrowth"), s - 1.0)
func enemy_hp(s: int, boss: bool) -> float:
	return stage_hp(s) * (tune("bossHpMult") + tune("bossHpMultStep") * boss_index(s)) if boss else stage_hp(s)
func dungeon_hp(f: int) -> float: return stage_hp(tune("dungeonStage") + f * tune("dungeonFloorStep")) * tune("dungeonHpMult")
func rank_req(r: int) -> int: return r * int(tune("rankReqStep"))
func trial_hp(r: int) -> float: return stage_hp(rank_req(r)) * tune("trialHpMult")
func ember_mult() -> float: return 1.0 + state.embers * tune("emberBonus")
func spirit_lv(id: String) -> int: return int(state.spiritLv.get(id, 0))
func spirit_on(id: String) -> bool: return state.spirit == id and spirit_lv(id) > 0
func fire_bonus() -> float: return tune("fireBase") + tune("fireLv") * (spirit_lv("fire") - 1) if spirit_on("fire") else 0.0
func frost_bonus() -> float: return tune("frostBase") + tune("frostLv") * (spirit_lv("frost") - 1) if spirit_on("frost") else 0.0
func light_bonus() -> float: return tune("lightBase") + tune("lightLv") * (spirit_lv("light") - 1) if spirit_on("light") else 0.0

func spirit_desc(id: String, lv: int) -> String:
	match id:
		"fire": return "파티 피해 +%d%%" % roundi((tune("fireBase") + tune("fireLv") * (lv - 1)) * 100)
		"frost": return "제한 시간 +%s초" % fmt(tune("frostBase") + tune("frostLv") * (lv - 1))
		_: return "금화 +%d%%" % roundi((tune("lightBase") + tune("lightLv") * (lv - 1)) * 100)

func gear_pct(slot: String) -> int:
	var g = state.gear[slot]
	if g == null: return 0
	return roundi(g.pct * (1.0 + g.get("plus", 0) * tune("enhPct")))

func skill_k(id: String) -> float: return 1.0 + tune("skillLvStep") * (int(state.skillLv.get(id, 1)) - 1)

func has_relic(i: int) -> bool: return state.relics.has(i)
## A relic's level: 0 if not owned, 1 when won, up to relicMaxLv.
func relic_lv(i: int) -> int: return int(state.relicLv.get(str(i), 1)) if has_relic(i) else 0
## A relic's value at a level (its own level by default; 0 if not owned).
## Each level past 1 adds relicLvStep of the base; the crown (a straight multiplier) adds relicCrownStep.
## Example: relicGold 0.3, relicLvStep 0.5 -> Lv1 0.3, Lv3 0.6.
func relic_value(i: int, lv: int = -1) -> float:
	if lv < 0: lv = relic_lv(i)
	if lv <= 0: return 0.0
	var base := tune(RELICS[i].k)
	if RELICS[i].kind == "mult": return base + (lv - 1) * tune("relicCrownStep")
	return base * (1.0 + (lv - 1) * tune("relicLvStep"))
## A relic's effect as text, e.g. relic_desc(0) -> "금화 +30%"; lv 0 shows the level-1 effect.
func relic_desc(i: int, lv: int = -1) -> String:
	if lv < 0: lv = relic_lv(i)
	var v := relic_value(i, maxi(lv, 1))
	var r: Dictionary = RELICS[i]
	var shown := (str(int(roundf(v))) if is_equal_approx(v, roundf(v)) else str(snappedf(v, 0.01))) if r.kind == "mult" else str(int(round(v))) if r.kind == "flat" else str(int(round(v * 100)))
	return r.desc % shown
## Where a relic comes from, e.g. "시련의 탑 10층 돌파".
func relic_from(i: int) -> String:
	var f: String = RELICS[i].from
	if i == 5: return f % int(tune("relicTowerFloor"))
	if i == 7: return f % int(tune("relicAbyssFloor"))
	if i == 8: return f % int(tune("relicTowerFloor2"))
	return f
## The multiplier a relic gives (1.0 if not owned). For "pct" relics, 1 + value.
func relic_mult(i: int) -> float:
	if not has_relic(i): return 1.0
	return relic_value(i) if RELICS[i].kind == "mult" else 1.0 + relic_value(i)
func relic_cost(i: int) -> int: return int(tune("relicUpCost")) * relic_lv(i)
func relic_can_up(i: int) -> bool: return has_relic(i) and relic_lv(i) < int(tune("relicMaxLv")) and state.shards >= relic_cost(i)
func any_relic_up() -> bool:
	for i in RELICS.size():
		if relic_can_up(i): return true
	return false
## Spends shards to raise a relic one level; announces a set that levels up with it.
func upgrade_relic(i: int) -> void:
	if not relic_can_up(i):
		sfx("deny")
		return
	var sets_before := []
	for k in RELIC_SETS.size(): sets_before.append(set_lv(k))
	state.shards -= relic_cost(i)
	state.relicLv[str(i)] = relic_lv(i) + 1
	sfx("upgrade")
	toast("%s Lv%d · %s" % [RELICS[i].name, relic_lv(i), relic_desc(i)], C_TRIM_HI)
	for k in RELIC_SETS.size():
		if set_lv(k) > sets_before[k]:
			popup("세트 강화: " + RELIC_SETS[k].name, ["세트 Lv%d · %s" % [set_lv(k), set_desc(k)]], C_TRIM_HI)
## A set's level: the lowest level among its relics (0 until all are owned).
func set_lv(k: int) -> int:
	var m := 999
	for i in RELIC_SETS[k].of: m = mini(m, relic_lv(i))
	return m
func set_desc(k: int, lv: int = -1) -> String:
	if lv < 0: lv = set_lv(k)
	return RELIC_SETS[k].desc % int(round(tune(RELIC_SETS[k].k) * maxi(lv, 1) * 100))
## The summed bonus of every active set of a kind ("damage", "boss" or "gold"), e.g. 0.3 for +30%.
func set_bonus(kind: String) -> float:
	var t := 0.0
	for k in RELIC_SETS.size():
		if RELIC_SETS[k].kind == kind: t += tune(RELIC_SETS[k].k) * set_lv(k)
	return t

func party_mult() -> float:
	return relic_mult(1) * relic_mult(4) * (1.0 + set_bonus("damage")) * (1.0 + pet_bonus("p_salamander")) * (1.0 + gear_pct("weapon") / 100.0) * ember_mult() * (1.0 + state.lv.cleric * tune("clericAura")) \
		* pow(tune("rankBonus"), state.rank) * (1.0 + fire_bonus()) \
		* ((1.0 + tune("sanctBoost") * skill_k("sanct")) if state.buffs.sanct > 0 else 1.0)

func gold_mult() -> float:
	return relic_mult(0) * relic_mult(6) * (1.0 + set_bonus("gold")) * (1.0 + pet_bonus("p_sheep")) * (1.0 + gear_pct("armor") / 100.0) * ember_mult() * (1.0 + light_bonus()) * ((1.0 + skill_k("gold")) if state.buffs.gold > 0 else 1.0)

func milestone_mult(lv: int) -> float:
	var m := 1.0
	for t in MILESTONES:
		if lv >= t: m *= tune("milestoneMult")
	return m

func next_milestone(lv: int) -> int:
	for t in MILESTONES:
		if lv < t: return t
	return 0

func star_mult(id: String) -> float: return pow(tune("starMult"), int(state.stars.get(id, 0)))
func hero_cost(h: Dictionary) -> float: return ceil(tune(h.cost) * pow(tune("costGrowth"), state.lv[h.id]))

func hero_dps(h: Dictionary, lv: int = -1) -> float:
	if lv < 0: lv = state.lv[h.id]
	if lv <= 0: return 0.0
	if h.id == "knight" and lv < tune("autoUnlockLevel"): return 0.0
	return tune(h.dps) * lv * milestone_mult(lv) * star_mult(h.id) * party_mult()

func total_dps() -> float:
	var t := 0.0
	for h in HEROES: t += hero_dps(h)
	return t

func tap_damage() -> float:
	var lv: int = state.lv.knight
	var base := (tune("tapBase") + lv * tune("tapPerLevel")) * milestone_mult(lv) * star_mult("knight") * party_mult() + total_dps() * tune("tapDpsShare")
	base *= relic_mult(2) * relic_mult(8) * (1.0 + pet_bonus("p_squirrel"))
	return base * 3.0 * skill_k("cry") if state.buffs.cry > 0 else base

func kill_gold(s: int, boss: bool) -> float:
	return max(1.0, ceil(stage_hp(s) * tune("goldRatio") * (tune("bossGoldMult") if boss else 1.0) * gold_mult()))

func embers_for(max_stage: int) -> int:
	if max_stage < tune("prestigeMinStage"): return 0
	return int(floor(pow(max_stage / tune("emberDiv"), tune("emberPow"))))

# ---- Expeditions (real time, so they run while the game is closed) ----------------------

## Seconds added to the real clock. 0 in the game; balance simulations fast-forward with it.
var clock_skew := 0.0
func now() -> float: return Time.get_unix_time_from_system() + clock_skew
func exped_by_id(id: String) -> Dictionary:
	for e in EXPEDS:
		if e.id == id: return e
	return {}
func exped_open(e: Dictionary) -> bool: return state.bestStage > int(e.zone) * per_chapter()
func exped_busy() -> int: return state.exped.size()
## Seconds left on a running expedition (0 = ready to collect, -1 = not running).
func exped_left(id: String) -> float:
	if not state.exped.has(id): return -1.0
	return maxf(0.0, float(state.exped[id]) - now())
## What an expedition brings home: scales with the best stage, the hours away and the bonus hero's stars.
## Example: 초원 순찰 at best stage 23, knight with 2 stars -> {"gold": ...}
func exped_reward(e: Dictionary) -> Dictionary:
	var b: int = state.bestStage
	var h := float(e.hours)
	var bonus := (1.0 + tune("expedStarBonus") * int(state.stars.get(e.hero, 0))) * (1.0 + pet_bonus("p_owl"))
	var r := {}
	for res in e.res:
		match res:
			"gold": r.gold = kill_gold(b, false) * tune("expedGold") * h * bonus
			"stones": r.stones = tune("expedStones") * h * (1 + b / 10) * bonus
			"scrolls": r.scrolls = tune("expedScrolls") * h * bonus
			"souls": r.souls = (tune("expedSouls") * h + b / 20) * bonus
	return r

func start_exped(id: String) -> void:
	var e := exped_by_id(id)
	if e.is_empty() or not exped_open(e) or state.exped.has(id) or exped_busy() >= int(tune("expedSlots")):
		sfx("deny")
		return
	state.exped[id] = now() + float(e.hours) * 3600.0 * tune("expedTimeScale")
	toast("%s 출발! %d시간 뒤 돌아온다" % [e.name, int(e.hours)], C_TRIM_HI)
	sfx("click")

func claim_exped(id: String) -> void:
	if exped_left(id) != 0.0:
		sfx("deny")
		return
	var e := exped_by_id(id)
	state.exped.erase(id)
	var lines := [grant(exped_reward(e))]
	if rng.randf() < tune("petEggExped"):
		state.eggs += 1
		lines.append("펫 알을 주워 왔다!")
	popup("원정 귀환: " + e.name, lines, C_GOLD)

func exped_ready() -> bool:
	for id in state.exped:
		if exped_left(id) == 0.0: return true
	return false

# ---- Pets ---------------------------------------------------------------------------------

func pet_lv(id: String) -> int: return int(state.pets.get(id, 0))
## The total of one pet bonus (0 when not owned). Example: pet_bonus("p_sheep") -> 0.2 at level 2.
func pet_bonus(id: String) -> float:
	for p in PETS:
		if p.id == id: return tune(p.k) * pet_lv(id)
	return 0.0
func pet_desc(i: int, lv: int = -1) -> String:
	var p: Dictionary = PETS[i]
	var v := tune(p.k) * (pet_lv(p.id) if lv < 0 else lv)
	return p.desc % (int(v) if p.id == "p_ghost" else int(round(v * 100)))
func crit_chance() -> float: return tune("critChance") + pet_bonus("p_fox") + relic_value(7)

## Hatches an egg: a pet not owned yet if any is left, else a level for a random owned one (max petMaxLv).
func hatch() -> void:
	if state.eggs <= 0:
		sfx("deny")
		return
	state.eggs -= 1
	var fresh := PETS.filter(func(p): return pet_lv(p.id) == 0)
	var grow := PETS.filter(func(p): return pet_lv(p.id) > 0 and pet_lv(p.id) < int(tune("petMaxLv")))
	var pool: Array = fresh if not fresh.is_empty() else grow
	if pool.is_empty():
		state.souls += int(tune("petSoulsBack"))
		popup("알이 영혼석으로 변했다", ["모든 펫이 최고 레벨이다 · 영혼석 +%d" % int(tune("petSoulsBack"))], C_SOUL)
		return
	var p: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
	state.pets[p.id] = pet_lv(p.id) + 1
	if state.pet == null: state.pet = p.id
	var i := PETS.find(p)
	popup(("새 펫: " if pet_lv(p.id) == 1 else "펫 성장: ") + p.name, ["Lv%d · %s" % [pet_lv(p.id), pet_desc(i)]], C_TRIM_HI)
	sfx("hatch")

func set_pet(id: String) -> void:
	if pet_lv(id) > 0: state.pet = id

## Kain's outfit follows his promotions (village lad -> apprentice -> royal knight);
## the others follow their stars. Example: rank 1 (종자) -> knight tier 1.
func costume_tier(id: String) -> int:
	if id == "knight":
		var r: int = state.rank
		return 2 if r >= tune("knightCostumeRank2") else (1 if r >= tune("knightCostumeRank1") else 0)
	var st := int(state.stars.get(id, 0))
	return 2 if st >= tune("costumeStars2") else (1 if st >= tune("costumeStars1") else 0)
## The sprite name for a hero in its current costume, e.g. "knight_t1".
func hero_sprite(id: String) -> String:
	var t := costume_tier(id)
	return id if t == 0 else "%s_t%d" % [id, t]

func evo_need(id: String) -> Dictionary:
	var s: int = int(state.stars.get(id, 0)) + 1
	return {"lv": int(tune("evoLevel") * pow(2, s - 1)), "souls": int(tune("evoSouls") * s), "star": s}

func can_evolve(id: String) -> bool:
	var n := evo_need(id)
	return n.star <= 5 and state.lv[id] >= n.lv and state.souls >= n.souls

func enh_cost(g: Dictionary) -> int: return int(ceil(tune("enhCost") * pow(g.get("plus", 0) + 1, tune("enhPow"))))
func spirit_cost(id: String) -> int: return int(ceil(tune("spiritCost") * pow(max(1, spirit_lv(id)), tune("spiritPow"))))
func slots_open() -> int: return mini(3, 1 + int(state.rank))
func skill_unlocked(sk: Dictionary) -> bool: return state.bestStage >= tune(sk.unlock)
func skill_by_id(id: String) -> Dictionary:
	for sk in SKILLS:
		if sk.id == id: return sk
	return {}

func skill_desc(id: String, k: float) -> String:
	match id:
		"slash": return "적 하나에 파티 피해 x%s + 탭 5회" % fmt(tune("slashPower") * k)
		"rain": return "화살 6발, 각각 파티 피해 x%s" % fmt(tune("rainPower") * k)
		"sanct": return "%d초 동안 파티 피해 +%d%%" % [int(tune("sanctTime")), roundi(tune("sanctBoost") * k * 100)]
		"storm": return "파티 피해 x%s 폭발 + 3초 화상" % fmt(tune("stormPower") * k)
		"cry": return "%d초 동안 탭 x%s, 초당 %d회 자동 탭" % [int(tune("cryTime")), fmt(3 * k), int(tune("cryTaps"))]
		_: return "%d초 동안 금화 x%s" % [int(tune("goldTime")), fmt(1 + k)]

func zone_index(stage: int) -> int:
	return ZONE_NAMES.size() - 1 if is_abyss(stage) else chapter_of(stage) - 1

# ---- Numbers ------------------------------------------------------------------------------

const UNITS := ["", "K", "M", "B", "T"]

## Short big numbers: 1.23K, 45.6M, then aa, ab... after T.
static func fmt(n: float) -> String:
	if is_inf(n) or is_nan(n): return "∞"
	if n < 1000.0:
		return ("%.1f" % n) if (n < 10.0 and fmod(n, 1.0) != 0.0) else str(int(floor(n)))
	var u := 0
	while n >= 1000.0 and u < 60:
		n /= 1000.0
		u += 1
	var name: String = UNITS[u] if u < UNITS.size() else char(97 + int((u - 5) / 26)) + char(97 + (u - 5) % 26)
	if n < 10.0: return "%.2f%s" % [n, name]
	if n < 100.0: return "%.1f%s" % [n, name]
	return "%d%s" % [int(n), name]

static func fmt_time(secs: float) -> String:
	var s := int(secs)
	var h := s / 3600
	var m := (s / 60) % 60
	if h > 0: return "%d시간 %d분" % [h, m]
	if m > 0: return "%d분 %d초" % [m, s % 60]
	return "%d초" % s

# ---- Enemies: the road, the crypt or the trial --------------------------------------------

func spawn_enemy(instant: bool) -> void:
	var kind: Dictionary
	var hp: float
	var boss := true
	if state.mode == "dungeon":
		kind = CRYPT[state.modeIdx]
		hp = dungeon_hp(state.floor) * (1.0 + state.modeIdx * 0.5)
	elif state.mode == "trial":
		kind = EXAMINER
		hp = trial_hp(state.rank + 1)
	elif state.mode == "wday":
		kind = WDAY_BOSS
		hp = wday_hp()
	elif state.mode == "tower":
		kind = BOSSES[(state.tower - 1) % BOSSES.size()]
		hp = tower_hp(state.tower)
	else:
		var s: int = state.stage
		boss = is_boss_stage(s) and not state.farming
		var pool: Array = ZONE_ENEMIES[zone_index(s)]
		kind = boss_for(s) if boss else pool[rng.randi_range(0, pool.size() - 1)]
		hp = enemy_hp(s, boss)
		if boss:
			if not is_abyss(s): story("boss%d" % chapter_of(s))
			state.bossT = boss_time()
			toast("보스 출현: %s" % kind.name, C_THREAT)
			sfx("boss")
	state.enemy = {"kind": kind, "boss": boss, "hp": hp, "max": hp, "x": 0.0 if instant else 1.0, "flash": 0.0, "dead": 0.0, "lunge": 0.0, "kb": 0.0}

# ---- Tutorial -------------------------------------------------------------------------------

## The step now in progress ({} when the tutorial is over or skipped).
func tut_step() -> Dictionary:
	return TUTORIAL[state.tut] if state.tut >= 0 and state.tut < TUTORIAL.size() else {}

## Whether a step's moment has come (its guide shows only then).
func tut_when(id: String) -> bool:
	var s := state
	match id:
		"tap": return s.mode == "stage"
		"upgrade": return s.lv.knight > 0 and s.gold >= hero_cost(HEROES[0])
		"hire": return s.gold >= hero_cost(HEROES[1])
		"skill": return s.slots[0] != null and s.mode == "stage"
		"boss": return s.mode == "stage" and s.enemy != null and s.enemy.boss
		"gear": return s.drop != null
		"dungeon": return s.mode == "stage" and s.keys > 0 and int(s.stats.bossKills) > 0
		"rebirth": return s.mode == "stage" and s.farming and s.maxStage >= int(tune("tutRebirthStage")) and embers_for(s.maxStage) > 0
	return true

## Whether a step is finished.
## Example: "tap" is done after tutTaps taps; "hire" once the archer has joined.
func tut_done(id: String) -> bool:
	var s := state
	match id:
		"tap": return int(s.stats.taps) >= int(tune("tutTaps"))
		"upgrade": return s.lv.knight >= int(tune("tutKnightLv"))
		"hire": return s.lv.archer > 0
		"skill": return false
		"boss": return int(s.stats.bossKills) > 0
		"gear": return s.gear.weapon != null or s.gear.armor != null
		"dungeon": return int(s.stats.dungeons) > 0
		"rebirth": return int(s.rebirths) > 0
	return true

## Moves past every finished step (a returning player skips through at once).
func tut_advance() -> void:
	while not tut_step().is_empty() and tut_done(tut_step().id):
		state.tut += 1

## The guide box was tapped: an "ack" step closes.
func tut_ack() -> void:
	var st := tut_step()
	if st.get("ack", false):
		state.tut += 1
		tut_advance()

## Turns the whole tutorial off.
func tut_skip() -> void:
	state.tut = TUTORIAL.size()

## Seconds to beat a road boss: the base, the frost spirit, the ghost pet and the hourglass relic.
func boss_time() -> float: return tune("bossTime") + frost_bonus() + pet_bonus("p_ghost") + relic_value(5)

func targetable() -> bool:
	var e = state.enemy
	return e != null and e.dead == 0.0 and e.x <= 0.05

## Deals damage to the current enemy and pops a number at `at_x`.
func damage(n: float, crit: bool, color: Color, at_x: float) -> void:
	if not targetable(): return
	var e: Dictionary = state.enemy
	if e.boss: n *= relic_mult(3) * (1.0 + set_bonus("boss"))
	e.hp -= n
	e.flash = 0.08
	e.kb = maxf(float(e.get("kb", 0.0)), tune("knockbackCrit") if crit else tune("knockback"))
	state.impacts.append({"x": at_x + rng.randf_range(-6, 6), "y": -(70.0 if e.boss else 34.0) + rng.randf_range(-8, 8), "t": 0.0, "c": color, "big": crit})
	if crit: feel(tune("shakeCrit"), tune("hitstopCrit"))
	state.floats.append({"txt": fmt(n), "x": at_x + rng.randf_range(-15, 15), "y": -(110.0 if e.boss else 62.0), "t": 0.0, "color": color, "big": crit})
	if e.hp <= 0: kill_enemy(at_x)

## Screen shake (pixels) and hit stop (seconds); the strongest request wins.
## A pixelfx effect (assets/fx, see assets/data/fx.json) at screen x and y above the ground line;
## `hero` pins it to a hero instead. The screen plays it; it is dropped after VFX_MAX_T seconds.
const VFX_MAX_T := 3.0
func vfx(name: String, x: float, y: float, hero: String = "") -> void:
	state.vfx.append({"name": name, "x": x, "y": y, "hero": hero, "t": 0.0})

func feel(shake: float, stop: float) -> void:
	state.shake = maxf(state.shake, shake)
	state.hitstop = maxf(state.hitstop, stop)

func kill_enemy(at_x: float) -> void:
	var e: Dictionary = state.enemy
	e.dead = 0.001
	vfx("boom" if e.boss else "poof", at_x, 0.0)
	if e.boss: feel(tune("shakeBoss"), tune("hitstopBoss"))
	else: feel(tune("shakeKill"), tune("hitstopKill"))
	for i in 8:
		state.sparks.append({"x": at_x, "y": -30.0, "vx": rng.randf_range(-27, 63), "vy": -60.0 - rng.randf() * 90.0, "t": 0.0, "gold": true})
	count("kills")
	if e.boss: count("bossKills")
	if state.mode == "dungeon": return kill_in_dungeon(at_x)
	if state.mode == "trial": return win_trial()
	if state.mode == "wday": return win_wday()
	if state.mode == "tower": return win_tower()
	var g := kill_gold(state.stage, e.boss)
	state.gold += g
	state.floats.append({"txt": "+" + fmt(g), "x": at_x, "y": -90.0, "t": 0.0, "color": C_GOLD, "big": false})
	sfx("kill_boss" if e.boss else "kill")
	roll_drop(e.boss)
	if e.boss:
		var souls := int(tune("bossSouls")) + boss_index(state.stage)
		var shards := boss_shards(state.stage)
		state.souls += souls
		state.shards += shards
		state.scrolls += 1
		state.keys = mini(int(tune("keysMax")), state.keys + 1)
		toast("%s 처치! 영혼석 +%d · 유물 조각 +%d · 열쇠 +1" % [e.kind.name, souls, shards], C_TORCH_HI)
		if state.stage >= last_story_stage() and not state.beatGoal:   # the demon king falls: the ending screen
			state.beatGoal = true
			results_pending = 1.2
		var won: int = state.stage
		advance_stage()
		_win_relic(won)
	else:
		state.kills += 1
		if state.kills >= tune("killsPerStage"):
			if state.farming: state.kills = 0
			else: advance_stage()

## Relic shards for a road boss: shardBoss, plus one per shardAbyssStep abyss floors.
## Example: shardBoss 3, shardAbyssStep 10 -> chapter boss 3, abyss floor 20 boss 5.
func boss_shards(s: int) -> int:
	return int(tune("shardBoss")) + (abyss_floor(s) / int(tune("shardAbyssStep")) if is_abyss(s) else 0)

## Gives relic i if not yet owned; true if it was new.
func _grant_relic(i: int, lines: Array, title_prefix: String = "") -> bool:
	if has_relic(i): return false
	state.relics.append(i)
	state.relicLv[str(i)] = 1
	popup(title_prefix + "유물: " + RELICS[i].name, [relic_desc(i) + " (환생해도 유지)"] + lines, C_TRIM_HI)
	sfx("rankup")
	return true

## The first fall of a chapter boss gives that chapter's relic and says where the road goes next;
## the abyss boss on relicAbyssFloor gives the abyss eye.
func _win_relic(stage: int) -> void:
	if not is_boss_stage(stage): return
	if is_abyss(stage):
		if abyss_floor(stage) >= int(tune("relicAbyssFloor")): _grant_relic(7, ["세트: " + RELIC_SETS[1].name])
		return
	var i := chapter_of(stage) - 1
	if has_relic(i): return
	state.eggs += 1
	story("down%d" % (i + 1))
	var next := "심연이 열렸다 · 심연 1층으로" if is_abyss(state.stage) else "챕터 %d · %s 시작" % [chapter_of(state.stage), ZONE_NAMES[zone_index(state.stage)]]
	_grant_relic(i, ["펫 알 +1", next], "마왕 토벌! " if i == 4 else "")

func advance_stage() -> void:
	state.stage += 1
	state.kills = 0
	state.maxStage = max(state.maxStage, state.stage)
	var before: int = state.bestStage
	state.bestStage = max(state.bestStage, state.stage)
	for sk in SKILLS:
		if before < tune(sk.unlock) and state.bestStage >= tune(sk.unlock):
			state.skillLv[sk.id] = state.skillLv.get(sk.id, 1)
			for i in slots_open():
				if state.slots[i] == null:
					state.slots[i] = sk.id
					break
			popup("새 스킬 해금", [sk.name, skill_desc(sk.id, 1.0)])
	if zone_index(state.stage) != zone_index(state.stage - 1):
		var zi := zone_index(state.stage)
		if is_abyss(state.stage):
			popup("마왕 토벌!", ["마왕성 아래, 끝없는 심연이 열렸다", "심연 1층부터 계속 내려간다"], C_SOUL)
		else:
			popup("챕터 %d · %s" % [zi + 1, ZONE_NAMES[zi]], ["마왕성의 문 앞에 섰다" if zi == ZONE_NAMES.size() - 2 else "마왕성이 조금 더 가까워졌다"], C_TRIM_HI)
	if state.bestStage == rank_req(state.rank + 1) and state.rank < RANKS.size() - 1:
		toast("승급 시험을 볼 수 있다 (모험 탭)", C_TRIM_HI)

func fail_boss() -> void:
	toast("보스에게 밀려났다… 파밍 후 재도전", C_THREAT)
	sfx("fail")
	state.stage = max(1, state.stage - 1)
	state.kills = 0
	state.farming = true
	state.enemy = null
	state.march = tune("marchTime")

func challenge_boss() -> void:
	if not state.farming or state.mode != "stage": return
	state.farming = false
	state.stage += 1
	state.kills = 0
	state.enemy = null
	state.march = tune("marchTime")

# ---- Dungeon: the crypt under the castle --------------------------------------------------

func enter_dungeon() -> void:
	if state.mode != "stage" or state.keys <= 0:
		sfx("deny")
		return
	state.keys -= 1
	state.ret = {"stage": state.stage, "kills": state.kills, "farming": state.farming}
	state.mode = "dungeon"
	state.modeIdx = 0
	state.modeT = tune("dungeonTime") + frost_bonus()
	state.modeLoot = {"stones": 0, "scrolls": 0}
	state.enemy = null
	state.march = 0.6
	popup("지하묘지 B%d" % state.floor, ["제한 시간 안에 보스 둘을 쓰러뜨려라"], C_SOUL)
	sfx("dungeon")

func kill_in_dungeon(at_x: float) -> void:
	var f: int = state.floor
	var st := int(tune("dungeonStones")) * f
	var sc := int(tune("dungeonScrolls")) + f / 2
	state.modeLoot.stones += st
	state.modeLoot.scrolls += sc
	state.stones += st
	state.scrolls += sc
	state.floats.append({"txt": "강화석 +%d" % st, "x": at_x, "y": -120.0, "t": 0.0, "color": C_GEM, "big": false})
	sfx("loot")
	state.modeIdx += 1
	if state.modeIdx >= CRYPT.size():
		state.floor += 1
		count("dungeons")
		leave_mode(true)

func leave_mode(won: bool) -> void:
	var was: String = state.mode
	var loot = state.modeLoot
	var r: Dictionary = state.ret if state.ret != null else {"stage": state.stage, "kills": 0, "farming": false}
	state.mode = "stage"
	state.stage = r.stage
	state.kills = r.kills
	state.farming = r.farming
	state.enemy = null
	state.march = tune("marchTime")
	state.ret = null
	if was == "dungeon":
		popup("지하묘지 돌파! 다음은 B%d" % state.floor if won else "시간이 다 됐다",
			["강화석 +%d · 두루마리 +%d" % [loot.stones, loot.scrolls]], C_GOOD if won else C_MUTED)

# ---- Weekday dungeon and the tower of trials ----------------------------------------------

func weekday() -> int: return int(Time.get_datetime_dict_from_system().weekday)
func wday_hp() -> float: return stage_hp(maxi(1, state.bestStage - 2)) * tune("wdayHpMult")
## Today's treasure: one resource by weekday, Sunday a little of everything.
## Example: Monday at best stage 23 -> {"gold": boss gold x wdayGold}.
func wday_reward() -> Dictionary:
	var b: int = state.bestStage
	var pool: Dictionary = {"gold": kill_gold(b, true) * tune("wdayGold"), "stones": tune("wdayStones") * (1 + b / 10), "souls": tune("wdaySouls") + b / 10}
	var res: String = WDAY[weekday()].res
	if res == "all": return {"gold": pool.gold * 0.5, "stones": pool.stones * 0.5, "souls": pool.souls * 0.5, "shards": tune("shardWday")}
	var r := {res: pool[res]}
	r.shards = tune("shardWday")
	return r
func tower_hp(f: int) -> float: return stage_hp(tune("towerStage") + f * tune("towerStep")) * tune("towerHpMult")
func tower_reward(f: int) -> Dictionary: return {"souls": tune("towerSouls") + f / 5, "stones": tune("towerStones") * f, "shards": tune("shardTower") * (1 + f / 10)}

## Starts a timed boss fight away from the road (weekday dungeon or tower); the road resumes after.
func _enter_mode(mode: String, time: float, title: String, lines: Array, color: Color) -> void:
	state.ret = {"stage": state.stage, "kills": state.kills, "farming": state.farming}
	state.mode = mode
	state.modeIdx = 0
	state.modeT = time + frost_bonus()
	state.enemy = null
	state.march = 0.6
	popup(title, lines, color)
	sfx("dungeon")

func enter_wday() -> void:
	if state.mode != "stage" or state.wdayTickets <= 0:
		sfx("deny")
		return
	state.wdayTickets -= 1
	var d: Dictionary = WDAY[weekday()]
	_enter_mode("wday", tune("wdayTime"), "요일 던전 · " + d.name, ["보물 미믹을 쓰러뜨려라", reward_text(wday_reward())], C_GOLD)

func win_wday() -> void:
	var got := grant(wday_reward())
	state.eggs += 1
	got += " · 펫 알 +1"
	state.wdayWins += 1
	leave_mode(true)
	count("dungeons")
	popup("보물 획득!", [got], C_GOLD)
	_grant_relic(6, ["세트: " + RELIC_SETS[2].name])

func enter_tower() -> void:
	if state.mode != "stage":
		sfx("deny")
		return
	_enter_mode("tower", tune("towerTime"), "시련의 탑 %d층" % state.tower, ["제한 시간 안에 수호자를 쓰러뜨려라", "첫 돌파: " + reward_text(tower_reward(state.tower))], C_GEM)

func win_tower() -> void:
	var got := grant(tower_reward(state.tower))
	state.tower += 1
	leave_mode(true)
	popup("시련의 탑 돌파! 다음은 %d층" % state.tower, [got], C_GEM)
	if state.tower > int(tune("relicTowerFloor")): _grant_relic(5, ["세트: " + RELIC_SETS[2].name])
	if state.tower > int(tune("relicTowerFloor2")): _grant_relic(8, ["세트: " + RELIC_SETS[2].name])

# ---- Promotion: a duel with the order's examiner -------------------------------------------

func start_trial() -> void:
	var next: int = state.rank + 1
	if state.mode != "stage" or next >= RANKS.size() or state.bestStage < rank_req(next):
		sfx("deny")
		return
	state.ret = {"stage": state.stage, "kills": state.kills, "farming": state.farming}
	state.mode = "trial"
	state.modeT = tune("trialTime") + frost_bonus()
	state.enemy = null
	state.march = 0.6
	popup("승급 시험", ["%s의 자격을 증명하라" % RANKS[next]], C_TRIM_HI)
	sfx("trial")

func win_trial() -> void:
	var outfit := costume_tier("knight")
	state.rank += 1
	leave_mode(true)
	var lines := ["모든 피해 x%s" % fmt(tune("rankBonus"))]
	if state.rank <= 2: lines.append("스킬 슬롯 %d칸" % slots_open())
	for sp in SPIRITS:
		if sp.rank == state.rank:
			state.spiritLv[sp.id] = max(1, spirit_lv(sp.id))
			if state.spirit == null: state.spirit = sp.id
			lines.append(sp.name + " 합류")
	if costume_tier("knight") != outfit: lines.append("카인 새 의상: " + COSTUMES.knight[costume_tier("knight")])
	popup("승급! " + RANKS[state.rank], lines, C_TRIM_HI)
	sfx("rankup")

# ---- Gear: drops, enhance, store and merge -------------------------------------------------

func make_item(slot: String, r: int) -> Dictionary:
	var pct := maxi(1, roundi(state.bestStage * tune(RARITY[r].k) * rng.randf_range(0.8, 1.2)))
	return {"slot": slot, "r": r, "pct": pct, "plus": 0, "name": GEAR_NAMES[slot][r]}

func offer_item(item: Dictionary, why: String) -> void:
	if state.gear[item.slot] == null:
		state.gear[item.slot] = item
		toast("%s %s 장착!" % [RARITY[item.r].name, item.name], RARITY[item.r].color)
		return
	if state.drop != null:
		var d: Dictionary = state.drop
		var worse := d if item.pct - gear_pct(item.slot) > d.pct - gear_pct(d.slot) else item
		if worse == d: state.drop = item
		state.stash[worse.slot][worse.r] += 1
		if worse == item: return
	else:
		state.drop = item
	toast("%s 장비 %s (장비 탭)" % [RARITY[item.r].name, why], RARITY[item.r].color)
	sfx("drop")

func roll_drop(boss: bool) -> void:
	if not boss and rng.randf() >= tune("dropChance"): return
	var roll := rng.randf()
	var r := 0
	if roll < tune("legendChance"): r = 3
	elif roll < tune("legendChance") + tune("epicChance"): r = 2
	elif roll < tune("legendChance") + tune("epicChance") + tune("rareChance"): r = 1
	if boss: r = maxi(r, 1)
	offer_item(make_item("weapon" if rng.randf() < 0.5 else "armor", r), "획득")

func equip_drop() -> void:
	var d = state.drop
	if d == null: return
	var old = state.gear[d.slot]
	if old != null: state.stash[old.slot][old.r] += 1
	state.gear[d.slot] = d
	state.drop = null
	sfx("equip")

func store_drop() -> void:
	var d = state.drop
	if d == null: return
	state.stash[d.slot][d.r] += 1
	state.drop = null
	sfx("click")

func enhance(slot: String) -> void:
	var g = state.gear[slot]
	if g == null or g.plus >= tune("enhMax"): return
	var c := enh_cost(g)
	if state.stones < c:
		sfx("deny")
		return
	state.stones -= c
	g.plus += 1
	toast("%s +%d!" % [g.name, g.plus], RARITY[g.r].color)
	sfx("enhance")

func merge_target(slot: String) -> int:
	var st: Array = state.stash[slot]
	for r in 3:
		if st[r] >= tune("mergeNeed"): return r
	return -1

func merge(slot: String) -> void:
	var r := merge_target(slot)
	if r < 0:
		sfx("deny")
		return
	state.stash[slot][r] -= int(tune("mergeNeed"))
	sfx("merge")
	offer_item(make_item(slot, r + 1), "합성")

# ---- Party: hire, level, evolve -------------------------------------------------------------

func buy_hero(i: int) -> void:
	if i < 0 or i >= HEROES.size(): return
	var h: Dictionary = HEROES[i]
	var c := hero_cost(h)
	if state.gold < c:
		sfx("deny")
		return
	state.gold -= c
	var before: int = state.lv[h.id]
	if before == 0 and h.id != "knight": story("join_" + h.id)
	state.lv[h.id] += 1
	count("ups")
	if before == 0:
		toast(h.name + " 합류!", C_TORCH_HI)
		sfx("join")
	else:
		sfx("buy")
	if h.id == "knight" and state.lv.knight == int(tune("autoUnlockLevel")):
		toast("기사가 스스로 싸우기 시작한다", C_TORCH_HI)
	if state.lv[h.id] in MILESTONES:
		toast("%s Lv%d: 피해 x%s!" % [h.name, state.lv[h.id], fmt(tune("milestoneMult"))], C_TORCH)
		sfx("milestone")

func evolve(i: int) -> void:
	var h: Dictionary = HEROES[i]
	if not can_evolve(h.id):
		sfx("deny")
		return
	var n := evo_need(h.id)
	var before := costume_tier(h.id)
	state.souls -= n.souls
	state.stars[h.id] = n.star
	var lines := ["별 %d개 · 피해 x%s" % [n.star, fmt(star_mult(h.id))]]
	if costume_tier(h.id) != before: lines.append("새 의상: " + COSTUMES[h.id][costume_tier(h.id)])
	vfx("bless", 0.0, 0.0, h.id)
	popup(h.name + " 진화!", lines, C_SOUL)
	sfx("evolve")

# ---- Skills --------------------------------------------------------------------------------

func equip_skill(id: String) -> void:
	var sk := skill_by_id(id)
	if sk.is_empty() or not skill_unlocked(sk): return
	var at: int = state.slots.find(id)
	if at >= 0:
		state.slots[at] = null
		return
	var free := -1
	for i in slots_open():
		if state.slots[i] == null:
			free = i
			break
	if free < 0: free = slots_open() - 1
	state.slots[free] = id
	sfx("click")

func upgrade_skill(id: String) -> void:
	var lv := int(state.skillLv.get(id, 0))
	if lv == 0: return
	if state.scrolls < lv:
		sfx("deny")
		return
	state.scrolls -= lv
	state.skillLv[id] = lv + 1
	toast("%s Lv%d" % [skill_by_id(id).name, lv + 1], C_SCROLL)
	sfx("buy")

## Casts a skill; damage skills wait until a target is in reach. Returns whether it fired.
func cast_skill(id: String, enemy_x: float) -> bool:
	var sk := skill_by_id(id)
	if sk.is_empty() or float(state.skillCd.get(id, 0.0)) > 0.0: return false
	if id in ["slash", "rain", "storm"] and not targetable(): return false
	var k := skill_k(id)
	var dps := maxf(total_dps(), tap_damage())
	state.skillCd[id] = tune(sk.cd)
	count("casts")
	match id:
		"slash":
			damage(dps * tune("slashPower") * k + tap_damage() * 5.0, true, C_TORCH_HI, enemy_x)
			state.fx.append({"kind": "bigslash", "t": 0.0})
			feel(tune("shakeKill"), tune("hitstopCrit"))
		"rain":
			state.rain = {"n": 6, "t": 0.0}
		"sanct":
			state.buffs.sanct = tune("sanctTime")
			state.fx.append({"kind": "sanct", "t": 0.0})
		"storm":
			damage(dps * tune("stormPower") * k, true, C_EMBER, enemy_x)
			state.buffs.burn = 3.0
			state.fx.append({"kind": "storm", "t": 0.0})
		"cry":
			state.buffs.cry = tune("cryTime")
			state.fx.append({"kind": "cry", "t": 0.0})
		"gold":
			state.buffs.gold = tune("goldTime")
			state.fx.append({"kind": "gold", "t": 0.0})
	sfx("skill_" + id)
	return true

func ult_ready(id: String) -> bool: return state.lv[id] > 0 and float(state.ult[id]) >= 1.0
func ult_desc(id: String) -> String:
	match id:
		"knight": return ULTS.knight.desc % fmt(tune("ultKnight"))
		"archer": return ULTS.archer.desc % int(tune("ultArrows"))
		"cleric": return ULTS.cleric.desc % int(tune("sanctTime") * tune("ultCleric"))
		_: return ULTS.pyro.desc % fmt(tune("ultPyro"))

## Fires a full ultimate: big damage or a long buff, a cut-in banner, the gauge back to zero.
func fire_ult(id: String, enemy_x: float) -> bool:
	if not ult_ready(id) or state.cutin != null: return false
	if id != "cleric" and not targetable(): return false
	state.ult[id] = 0.0
	var dps := maxf(total_dps(), tap_damage())
	match id:
		"knight":
			damage(dps * tune("ultKnight"), true, C_TORCH_HI, enemy_x)
			state.fx.append({"kind": "bigslash", "t": 0.0})
			state.fx.append({"kind": "bigslash", "t": -0.15})
		"archer":
			for i in int(tune("ultArrows")):
				state.shots.append({"kind": "fall", "x0": enemy_x + rng.randf_range(-36, 36), "y0": -260.0 - i * 24.0, "x1": enemy_x + rng.randf_range(-12, 12), "y1": -24.0,
					"arc": 0.0, "t": 0.0, "dur": 0.22 + i * 0.05, "dmg": dps * tune("rainPower"), "color": C_GOOD})
		"cleric":
			vfx("smite", enemy_x, 0.0)
			state.buffs.sanct = tune("sanctTime") * tune("ultCleric")
			state.fx.append({"kind": "sanct", "t": 0.0})
			if targetable(): damage(dps * 2.0, false, C_HOLY, enemy_x)
		"pyro":
			vfx("meteor", enemy_x, 0.0)
			damage(dps * tune("ultPyro"), true, C_EMBER, enemy_x)
			state.buffs.burn = 5.0
			state.fx.append({"kind": "storm", "t": 0.0})
	state.cutin = {"id": id, "t": 0.0}
	feel(tune("shakeUlt"), tune("hitstopUlt"))
	sfx("ult")
	state.anim[id] = tune("attackAnimTime")
	count("casts")
	sfx("rankup")
	return true

func upgrade_spirit(id: String) -> void:
	if spirit_lv(id) == 0: return
	var c := spirit_cost(id)
	if state.stones < c:
		sfx("deny")
		return
	state.stones -= c
	state.spiritLv[id] += 1
	toast("정령 Lv%d" % spirit_lv(id), C_GEM)
	sfx("enhance")

func rebirth() -> void:
	var gain := embers_for(state.maxStage)
	if gain <= 0 or state.mode != "stage": return
	if state.confirm <= 0:
		state.confirm = 3.0
		sfx("click")
		return
	var keep := {}
	for k in KEEP: keep[k] = state[k]
	keep.embers = state.embers + gain
	keep.rebirths = state.rebirths + 1
	state = fresh_run(keep)
	spawn_enemy(true)
	popup("환생!", ["잿불 %d개 · 모든 피해·금화 x%s" % [keep.embers, fmt(ember_mult())], "서열·별·장비·스킬·정령은 그대로"], C_EMBER)
	sfx("rebirth")

# ---- Coming back: daily orders, attendance, achievements -----------------------------------

## Calendar day from the device clock: the only real-time read in the rules.
func today() -> String:
	var d := Time.get_date_dict_from_system() if clock_skew == 0.0 else Time.get_date_dict_from_unix_time(int(now()))
	return "%d-%d-%d" % [d.year, d.month, d.day]

func check_day() -> void:
	var t := today()
	if state.wdayDay != t:
		state.wdayDay = t
		state.wdayTickets = int(tune("wdayTickets"))
	if state.daily.day != t:
		state.daily = {"day": t, "prog": {}, "claimed": {}, "bonus": false}

func count(id: String, n: int = 1) -> void:
	if state.stats.has(id): state.stats[id] += n
	state.daily.prog[id] = int(state.daily.prog.get(id, 0)) + n

func grant(r: Dictionary) -> String:
	var got := []
	for key in r:
		var n := int(r[key]) if key == "keys" else int(ceil(r[key] * tune("rewardScale")))
		if key == "keys": state.keys = mini(int(tune("keysMax")) + 5, state.keys + n)
		else: state[key] += n
		got.append("%s +%s" % [RES_NAMES[key], fmt(n)])
	sfx("reward")
	return " · ".join(got)

func reward_text(r: Dictionary) -> String:
	var parts := []
	for key in r:
		parts.append("%s %s" % [RES_NAMES[key], fmt(int(r[key]) if key == "keys" else ceil(r[key] * tune("rewardScale")))])
	return " · ".join(parts)

func daily_done(q: Dictionary) -> bool: return int(state.daily.prog.get(q.id, 0)) >= tune(q.need)

func claim_daily(i: int) -> void:
	var q: Dictionary = DAILY[i]
	if state.daily.claimed.get(q.id, false) or not daily_done(q): return
	state.daily.claimed[q.id] = true
	toast("임무 완료! " + grant(q.reward), C_TRIM_HI)

func all_daily_claimed() -> bool:
	for q in DAILY:
		if not state.daily.claimed.get(q.id, false): return false
	return true

func claim_daily_bonus() -> void:
	if state.daily.bonus or not all_daily_claimed(): return
	state.daily.bonus = true
	popup("오늘의 임무 전부 완료!", [grant(DAILY_BONUS)], C_TRIM_HI)

func can_attend() -> bool: return state.attend.last != today()

func claim_attend() -> void:
	if not can_attend(): return
	var i: int = int(state.attend.idx) % ATTEND.size()
	state.attend = {"last": today(), "idx": int(state.attend.idx) + 1}
	popup("출석 %d일째" % (i + 1), [grant(ATTEND[i])], C_TRIM_HI)

func ach_value(a: Dictionary) -> int:
	match a.id:
		"stage": return state.bestStage
		"boss": return state.stats.bossKills
		"kills": return state.stats.kills
		"rebirth": return state.rebirths
		"rank": return state.rank
		_: return state.floor - 1

func ach_tier(a: Dictionary) -> int: return int(state.ach.get(a.id, 0))
func ach_reward(a: Dictionary, i: int) -> Dictionary: return {a.reward: a.per * (i + 1)}
func ach_ready(a: Dictionary) -> bool:
	var i := ach_tier(a)
	return i < a.tiers.size() and ach_value(a) >= a.tiers[i]

func claim_ach(id: String) -> void:
	for a in ACH:
		if a.id == id and ach_ready(a):
			var i := ach_tier(a)
			state.ach[a.id] = i + 1
			toast("업적: %s %d · %s" % [a.name, a.tiers[i], grant(ach_reward(a, i))], C_TRIM_HI)

func quest_alert() -> bool:
	if can_attend() or (not state.daily.bonus and all_daily_claimed()): return true
	for q in DAILY:
		if daily_done(q) and not state.daily.claimed.get(q.id, false): return true
	for a in ACH:
		if ach_ready(a): return true
	return false

# ---- Saving and the idle chest --------------------------------------------------------------

## Writes the save to user://; the in-flight battle (effects, modes) is not saved.
func save() -> void:
	var s := state.duplicate(true)
	for k in ["floats", "shots", "sparks", "fx"]: s[k] = []
	s.enemy = null
	s.away = null
	if s.mode != "stage" and s.ret != null:
		s.stage = s.ret.stage
		s.kills = s.ret.kills
		s.farming = s.ret.farming
		s.mode = "stage"
		s.ret = null
	s.savedAt = Time.get_unix_time_from_system()
	s.version = SAVE_VERSION
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(s))

func has_save() -> bool: return FileAccess.file_exists(SAVE_PATH)

## Loads the save and fills the idle chest with what the time away earned.
func continue_save() -> bool:
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null: return false
	var s = JSON.parse_string(f.get_as_text())
	if typeof(s) != TYPE_DICTIONARY: return false
	rng.seed = int(tune("seed")) + int(Time.get_unix_time_from_system())
	state = fresh_run()
	for k in s:
		if state.has(k): state[k] = s[k]
	_fix_numbers()
	if not s.has("tut") and state.bestStage > int(tune("bossEvery")): state.tut = TUTORIAL.size()   # saves from before the tutorial
	state.buffs = {"sanct": 0.0, "cry": 0.0, "gold": 0.0, "burn": 0.0}
	state.skillCd = {}
	spawn_enemy(true)
	var gone := minf(Time.get_unix_time_from_system() - float(s.get("savedAt", Time.get_unix_time_from_system())), tune("offlineCapHours") * 3600.0)
	if gone > 60.0:
		var rate := total_dps() / maxf(1.0, enemy_hp(state.stage, false)) * kill_gold(state.stage, false) * tune("offlineRate")
		var hrs := gone / 3600.0
		state.keys = mini(int(tune("keysMax")), state.keys + int(gone / tune("keyRegen")))
		state.away = {"secs": gone, "gold": floor(rate * gone), "stones": int(tune("chestStones") * state.floor * hrs),
			"scrolls": int(tune("chestScrolls") * hrs), "souls": int(tune("chestSouls") * hrs)}
	check_day()
	return true

## JSON brings every number back as a float; counters that index arrays must be ints again.
func _fix_numbers() -> void:
	for k in ["stage", "kills", "maxStage", "bestStage", "embers", "rebirths", "stones", "scrolls", "souls", "keys", "rank", "floor", "taps", "modeIdx", "tower", "wdayTickets"]:
		state[k] = int(state[k])
	for d in ["lv", "stars", "skillLv", "spiritLv", "ach", "stats"]:
		for k in state[d]: state[d][k] = int(state[d][k])
	for slot in ["weapon", "armor"]:
		state.stash[slot] = state.stash[slot].map(func(v): return int(v))
		var g = state.gear[slot]
		if g != null:
			g.r = int(g.r); g.pct = int(g.pct); g.plus = int(g.plus)
	if state.drop != null:
		state.drop.r = int(state.drop.r); state.drop.pct = int(state.drop.pct); state.drop.plus = int(state.drop.plus)
	state.attend.idx = int(state.attend.idx)
	state.relics = state.relics.map(func(v): return int(v))
	for k in state.relicLv: state.relicLv[k] = int(state.relicLv[k])
	state.tut = int(state.tut); state.shards = int(state.shards); state.relicSel = int(state.relicSel); state.wdayWins = int(state.wdayWins)
	for k in state.exped: state.exped[k] = float(state.exped[k])
	for k in state.pets: state.pets[k] = int(state.pets[k])
	state.eggs = int(state.eggs)
	for k in state.ult: state.ult[k] = float(state.ult[k])
	state.impacts = []; state.vfx = []; state.shake = 0.0; state.hitstop = 0.0; state.combo = 0; state.comboT = 0.0
	state.cutin = null
	for k in state.daily.prog: state.daily.prog[k] = int(state.daily.prog[k])

func claim_away() -> void:
	var a = state.away
	if a == null: return
	state.gold += a.gold
	state.stones += a.stones
	state.scrolls += a.scrolls
	state.souls += a.souls
	state.away = null
	sfx("reward")
	if can_attend(): toast("출석 보상을 받을 수 있다 (임무 탭)", C_TRIM_HI)

# ---- Fixed-step simulation ----------------------------------------------------------------

## Advances the battle by `dt`. `hero_x` maps a hero id to its x; `enemy_x` is the target's x.
func step(dt: float, hero_x: Callable, enemy_x: float) -> void:
	state.t += dt
	tut_advance()
	state.playTime += dt
	state.dayT += dt
	if state.dayT > 60.0:
		state.dayT = 0.0
		check_day()
	if state.confirm > 0: state.confirm -= dt
	if state.away != null: return
	if state.keys < tune("keysMax"):
		state.keyT += dt
		if state.keyT >= tune("keyRegen"):
			state.keyT = 0.0
			state.keys += 1
	else:
		state.keyT = 0.0
	for k in state.buffs:
		if state.buffs[k] > 0: state.buffs[k] -= dt
	for k in state.skillCd:
		if state.skillCd[k] > 0: state.skillCd[k] -= dt
	if state.buffs.burn > 0 and targetable(): damage(total_dps() * dt * skill_k("storm"), false, C_EMBER, enemy_x)
	if state.buffs.cry > 0:
		state.cryTap += dt * tune("cryTaps")
		while state.cryTap >= 1.0:
			state.cryTap -= 1.0
			if targetable(): tap_attack(enemy_x, true)
	if state.rain != null:
		state.rain.t -= dt
		if state.rain.t <= 0 and state.rain.n > 0:
			state.rain.t = 0.18
			state.rain.n -= 1
			state.shots.append({"kind": "fall", "x0": enemy_x + rng.randf_range(-30, 30), "y0": -260.0, "x1": enemy_x + rng.randf_range(-10, 10), "y1": -24.0,
				"arc": 0.0, "t": 0.0, "dur": 0.22, "dmg": total_dps() * tune("rainPower") * skill_k("rain"), "color": C_GOOD})
		if state.rain.n <= 0: state.rain = null
	if state.autoSkill:
		for i in slots_open():
			var id = state.slots[i]
			if id != null and float(state.skillCd.get(id, 0.0)) <= 0.0: cast_skill(id, enemy_x)
	if state.cutin != null:
		state.cutin.t += dt
		if state.cutin.t > tune("cutinTime"): state.cutin = null
	if state.autoSkill and state.cutin == null:
		for h in HEROES:
			if ult_ready(h.id) and targetable():
				fire_ult(h.id, enemy_x)
				break
	# marching between enemies
	var e = state.enemy
	if e == null:
		state.march -= dt
		state.scroll += dt * tune("marchScroll")
		if state.march <= 0: spawn_enemy(false)
	elif e.dead > 0:
		e.dead += dt
		if e.dead > 0.4:
			state.enemy = null
			state.march = tune("marchTime")
	else:
		if e.x > 0:
			e.x = maxf(0.0, e.x - dt / tune("enemyWalkIn"))
			state.scroll += dt * 60.0
		else:
			state.scroll += dt * tune("walkScroll") # the party keeps walking while it fights
		if e.flash > 0: e.flash -= dt
		e.kb = move_toward(float(e.get("kb", 0.0)), 0.0, dt * 70.0)
		if e.boss: e.lunge = fmod(e.lunge + dt, 2.2)
		if e.boss and state.mode == "stage":
			state.bossT -= dt
			if state.bossT <= 0: fail_boss()
	if state.mode != "stage":
		state.modeT -= dt
		if state.modeT <= 0:
			if state.mode == "trial":
				leave_mode(false)
				popup("시험 실패", ["더 강해져서 다시 도전하라"], C_MUTED)
			elif state.mode in ["wday", "tower"]:
				var what: String = "시련의 탑 %d층" % state.tower if state.mode == "tower" else "요일 던전"
				leave_mode(false)
				popup("시간이 다 됐다", [what + " · 더 강해져서 다시 도전하라"], C_MUTED)
			else:
				leave_mode(false)
	# the party attacks on its own clocks
	var target := targetable()
	for h in HEROES:
		state.anim[h.id] = maxf(0.0, state.anim[h.id] - dt)
		var dps := hero_dps(h)
		if dps <= 0: continue
		state.cd[h.id] -= dt
		if state.cd[h.id] > 0 or not target: continue
		state.cd[h.id] += tune(h.every)
		state.ult[h.id] = minf(1.0, state.ult[h.id] + tune("ultPerHit"))
		var hit := dps * tune(h.every)
		var x0: float = hero_x.call(h.id)
		match h.id:
			"knight":
				state.anim.knight = tune("attackAnimTime")
				damage(hit, false, C_INK, enemy_x)
				sfx("swing")
			"archer":
				state.anim.archer = tune("attackAnimTime")
				state.shots.append({"kind": "arrow", "x0": x0 + 12, "y0": -34.0, "x1": enemy_x, "y1": -30.0, "arc": 14.0, "t": 0.0, "dur": 0.25, "dmg": hit, "color": C_GOOD})
				sfx("arrow")
			"cleric":
				state.anim.cleric = tune("attackAnimTime")
				state.sparks.append({"x": enemy_x, "y": 0.0, "vx": 0.0, "vy": 0.0, "t": 0.0, "pillar": true})
				damage(hit, false, C_HOLY, enemy_x)
				sfx("holy")
			"pyro":
				state.anim.pyro = tune("attackAnimTime")
				state.shots.append({"kind": "fire", "x0": x0 + 16, "y0": -36.0, "x1": enemy_x, "y1": -28.0, "arc": 40.0, "t": 0.0, "dur": 0.45, "dmg": hit, "color": C_EMBER})
				sfx("fire")
	for s in state.shots:
		s.t += dt
		if s.t >= s.dur and not s.get("done", false):
			s.done = true
			damage(s.dmg, false, s.color, enemy_x)
			if s.kind == "fire":
				for k in 10:
					state.sparks.append({"x": s.x1, "y": s.y1, "vx": rng.randf_range(-70, 70), "vy": -rng.randf() * 120.0, "t": 0.0})
	state.shots = state.shots.filter(func(s): return not s.get("done", false))
	for p in state.sparks:
		p.t += dt
		p.x += p.vx * dt
		p.y += p.vy * dt
		p.vy += 300.0 * dt
	state.sparks = state.sparks.filter(func(p): return p.t < (0.45 if p.get("pillar", false) else 0.2 if p.get("slash", false) else 0.7))
	for im in state.impacts: im.t += dt
	state.impacts = state.impacts.filter(func(im): return im.t < 0.28)
	for v in state.vfx: v.t += dt
	state.vfx = state.vfx.filter(func(v): return v.t < VFX_MAX_T)
	if state.comboT > 0:
		state.comboT -= dt
		if state.comboT <= 0: state.combo = 0
	for f in state.fx: f.t += dt
	state.fx = state.fx.filter(func(f): return f.t < 0.8)
	for f in state.floats: f.t += dt
	state.floats = state.floats.filter(func(f): return f.t < 0.9)
	state.saveT += dt
	if state.saveT >= tune("saveEvery"):
		state.saveT = 0.0
		save()
	if results_pending > 0:
		results_pending -= dt
		if results_pending <= 0:
			save()
			results_reached.emit()

## A tap on the battlefield: the knight strikes, with a chance to crit.
func tap_attack(enemy_x: float, auto: bool = false) -> void:
	state.taps += 1
	if not auto: count("taps")
	var dmg := tap_damage()
	state.ult.knight = minf(1.0, state.ult.knight + tune("ultPerTap"))
	if not auto:
		state.combo += 1
		state.comboT = tune("comboWindow")
		feel(tune("shakeTap"), tune("hitstopTap"))
	var crit := rng.randf() < crit_chance()
	if targetable(): vfx("crit" if crit else "hit", enemy_x + rng.randf_range(-6, 6), -26.0)
	damage(dmg * 3.0 if crit else dmg, crit, C_TORCH_HI if crit else C_INK, enemy_x)
	state.anim.knight = tune("attackAnimTime")
	state.sparks.append({"x": enemy_x, "y": -30.0, "vx": 0.0, "vy": 0.0, "t": 0.0, "slash": true})
	sfx("crit" if crit else "tap")

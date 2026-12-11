extends RefCounted

const Catalog := preload("res://content/wetland_codex_catalog.gd")
const MAX_HP := 72
const ENEMY_HP := 54
const DRY_RIVERBED := "dry_riverbed"
const SNOW_FOREST_TRAIL := "snow_forest_trail"
const REED_SHOAL := "reed_shoal"
const ENEMY_HEALTH := {DRY_RIVERBED: 50, SNOW_FOREST_TRAIL: 62}
const ENEMY_CYCLES := {
	DRY_RIVERBED: ["A02", "bite", "A19"],
	SNOW_FOREST_TRAIL: ["scratch", "A10", "bite"],
}
const MAX_ENERGY := 6
const ROUND_LIMIT := 12
const REFRESH_COST := 3
const BASIC_ACTIONS := ["bite", "scratch"]
const SKILLS := {
	"bite": {"name": "撕咬", "cost": 0, "attack": 8, "hint": "蹬地扑近并咬合，造成 8 点伤害。"},
	"scratch": {"name": "抓挠", "cost": 1, "attack": 11, "hint": "跃起后挥动前肢，造成 11 点伤害。"},
	"kick": {"name": "蹬腿", "cost": 1, "attack": 10, "hint": "以犬型后肢起跳蹬击，造成 10 点伤害。"},
	"brace": {"name": "稳住", "cost": 1, "guard": 6, "hint": "获得 6 点护盾。"},
	"A01": {"attack": 14}, "A02": {"guard": 12},
	"A03": {"guard": 8, "hint": "用长腿稳住站位，获得 8 点护盾。"},
	"A05": {"attack": 12, "guard": 6},
	"A06": {"attack": 16, "hint": "用蛙型后腿蹬地扑击，造成 16 点伤害。"},
	"A07": {"name": "浅滩突刺", "cost": 2, "attack": 16, "hint": "缩颈蓄势后伸出长喙，造成 16 点伤害。"},
	"A09": {"attack": 16, "break_guard": true},
	"A10": {"attack": 12, "guard": 4},
	"A19": {"attack": 10},
	"A20": {"attack": 10},
}

enum Turn { PLAYER, ENEMY, FINISHED }

var hp := MAX_HP
var enemy_max_hp := ENEMY_HP
var enemy_hp := ENEMY_HP
var energy := 3
var round_number := 1
var shield := 0
var enemy_shield := 0
var turn := Turn.PLAYER
var won := false
var intent: Dictionary
var hand: Array[String] = []
var basic_actions: Array[String] = []
var observations := PackedStringArray()
var _pool: Array[String] = []
var _shield_source := ""
var _wing_guard_used := false
var _trial_id: String
var _rng := RandomNumberGenerator.new()

func _init(loadout: Dictionary, seed_value: int, canine_kick := false, trial_id := REED_SHOAL) -> void:
	_trial_id = trial_id
	enemy_max_hp = ENEMY_HEALTH.get(_trial_id, ENEMY_HP)
	enemy_hp = enemy_max_hp
	_rng.seed = seed_value
	basic_actions.assign(BASIC_ACTIONS)
	if canine_kick and loadout.get("hind", "") in ["", "cougar_hindlegs"]:
		basic_actions.append("kick")
	for id: String in loadout.values():
		if id in SKILLS and id not in _pool and (canine_kick or Catalog.MODULES.get(id, {}).get("motion") != "kick"):
			_pool.append(id)
	_pool.append("brace")
	hand.assign(_pool.slice(0, 2))
	intent = _next_intent()

func has_module_skill(id: String) -> bool:
	return id in _pool

static func skill(id: String) -> Dictionary:
	var result: Dictionary = SKILLS[id].duplicate()
	if Catalog.MODULES.has(id):
		var module: Dictionary = Catalog.MODULES[id]
		result.merge({"name": module["skill"], "cost": module.get("energy", 2), "hint": module["effect_cn"]})
	return result

func can_refresh() -> bool:
	return turn == Turn.PLAYER and energy >= REFRESH_COST and _pool.size() > hand.size()

func refresh() -> bool:
	if not can_refresh():
		return false
	var other: Array[String] = _pool.filter(func(id: String) -> bool: return id not in hand)
	var changed := other[_rng.randi_range(0, other.size() - 1)]
	var rest: Array[String] = _pool.filter(func(id: String) -> bool: return id != changed)
	hand.assign([changed, rest[_rng.randi_range(0, rest.size() - 1)]])
	energy -= REFRESH_COST
	return true

func action_id(index: int) -> String:
	if index >= 0:
		return hand[index] if index < hand.size() else ""
	var basic_index := -index - 1
	return basic_actions[basic_index] if basic_index < basic_actions.size() else ""

func use_action(index: int) -> Dictionary:
	if turn != Turn.PLAYER:
		return {}
	var id := action_id(index)
	if id.is_empty():
		return {}
	var move := skill(id)
	if energy < int(move["cost"]):
		return {}
	energy -= int(move["cost"])
	var event := {"id": id, "name": move["name"], "damage": 0, "blocked": 0, "guard": 0}
	var attack: int = move.get("attack", 0)
	if attack > 0:
		event["blocked"] = 0 if move.get("break_guard", false) else mini(attack, enemy_shield)
		event["damage"] = attack - event["blocked"]
		enemy_shield = 0
		enemy_hp = maxi(0, enemy_hp - event["damage"])
		if id in Catalog.MODULES and event["damage"] > 0 and id not in observations:
			observations.append(id)
	if enemy_hp <= 0:
		won = true
		turn = Turn.FINISHED
		return event
	var guard: int = move.get("guard", 0)
	if guard >= shield and guard > 0:
		shield = guard
		event["guard"] = guard
		_shield_source = id
	if index >= 0:
		var other: Array[String] = _pool.filter(func(candidate: String) -> bool: return candidate not in hand)
		if not other.is_empty():
			hand[index] = other[_rng.randi_range(0, other.size() - 1)]
	turn = Turn.ENEMY
	return event

func enemy_action() -> Dictionary:
	if turn != Turn.ENEMY:
		return {}
	var event := intent.duplicate()
	event["blocked"] = 0
	if event["guard"] > 0:
		if event["id"] == &"wing_guard":
			_wing_guard_used = true
		enemy_shield = event["guard"]
	if event["damage"] > 0:
		var blocked := mini(shield, int(event["damage"]))
		event["blocked"] = blocked
		event["damage"] -= blocked
		hp = maxi(0, hp - event["damage"])
		if blocked > 0 and _shield_source in Catalog.MODULES and _shield_source not in observations:
			observations.append(_shield_source)
		shield = 0
		_shield_source = ""
	if hp <= 0 or round_number >= ROUND_LIMIT:
		turn = Turn.FINISHED
	else:
		round_number += 1
		energy = mini(MAX_ENERGY, energy + 3)
		intent = _next_intent()
		turn = Turn.PLAYER
	return event

func _next_intent() -> Dictionary:
	if ENEMY_CYCLES.has(_trial_id):
		var cycle: Array = ENEMY_CYCLES[_trial_id]
		var id: String = cycle[(round_number - 1) % cycle.size()]
		var move := skill(id)
		return {"id": id, "name": move["name"], "damage": move.get("attack", 0), "guard": move.get("guard", 0)}
	if enemy_hp <= 20 and not _wing_guard_used:
		return {"id": &"wing_guard", "name": "收翼架盾", "damage": 0, "guard": 8}
	if round_number % 2 == 0:
		return {"id": &"heavy_thrust", "name": "蓄力重刺", "damage": 18, "guard": 0}
	return {"id": &"peck", "name": "探喙点刺", "damage": 8, "guard": 0}

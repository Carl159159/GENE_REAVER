extends RefCounted

const Catalog = preload("res://content/field_catalog.gd")
const ENERGY_MAX := 6
const ROUND_LIMIT := 12

var stage: String
var enemy_max: int
var hp := 100
var enemy_hp: int
var energy := 0
var round_number := 0
var outcome := ""
var player_shield := 0
var enemy_shield := 0
var concealed_round := 0
var slow_round := 0
var intent: Dictionary = {}
var used: Array[String] = []
var log_lines: Array[String] = []
var hand: Array[String] = []
var _pool: Array[String] = ["brace"]
var _rng := RandomNumberGenerator.new()
var _threshold_used := false

func _init(stage_id: String, equipped: Dictionary, seed_value: int) -> void:
	stage = stage_id
	enemy_max = Catalog.STAGES[stage]["hp"]
	enemy_hp = enemy_max
	_rng.seed = seed_value
	for id: String in equipped.values():
		if id in Catalog.MODULES and Catalog.usable(id, stage) and id not in _pool:
			_pool.append(id)
	hand = _random_hand()
	_begin_round()

func action_cost(id: String) -> int:
	var base := Catalog.cost(id)
	return base + int(id == "grasp" and slow_round == round_number)

func can_refresh() -> bool:
	return outcome.is_empty() and energy >= 3 and _pool.size() > hand.size()

func refresh() -> bool:
	if not can_refresh():
		return false
	var previous := hand
	hand = _random_hand()
	if hand[0] in previous and hand[1] in previous:
		var other: Array[String] = _pool.filter(func(id: String) -> bool: return id not in previous)
		hand[1] = _sample(other)
	energy -= 3
	_note("刷新两个可变技能格，仍由你行动。")
	return true

func act(slot: int) -> bool:
	if outcome != "" or slot < -1 or slot >= hand.size():
		return false
	var id: String = "probe" if slot == -1 else hand[slot]
	var cost := action_cost(id)
	if cost > energy:
		return false
	energy -= cost
	player_shield = 0
	_player_move(id)
	if concealed_round > 0 and concealed_round < round_number:
		concealed_round = 0
	if slow_round == round_number:
		slow_round = 0
	if enemy_hp <= 0:
		outcome = "win"
		return true
	if slot >= 0:
		_refill(slot)
	_enemy_move()
	if hp <= 0 or round_number >= ROUND_LIMIT:
		outcome = "lose"
		return true
	_begin_round()
	return true

func _begin_round() -> void:
	round_number += 1
	energy = mini(ENERGY_MAX, energy + 3)
	intent = _choose_intent()

func _choose_intent() -> Dictionary:
	if stage == "forest":
		if enemy_hp <= 21 and not _threshold_used:
			return {"name": "缩防", "damage": 0, "guard": 8}
		if round_number % 2 == 0:
			return {"name": "林下突进", "damage": 14}
		return {"name": "逼近", "damage": 8}
	if round_number % 3 == 0:
		return {"name": "雪地冲锋", "damage": 18, "slow": true}
	return {"name": "雪地试探", "damage": 10}

func _player_move(id: String) -> void:
	if id in Catalog.MODULES and id not in used:
		used.append(id)
	match id:
		"probe":
			_hit_enemy(id, 8)
		"grasp":
			_hit_enemy(id, 24 if concealed_round > 0 else 16)
			concealed_round = 0
		"brace", "shell", "grip", "snowfoot":
			var guards := {"brace": 6, "shell": 12, "grip": 10, "snowfoot": 6}
			player_shield = maxi(player_shield, guards[id])
			if id == "snowfoot":
				slow_round = 0
			_note("%s：护盾 %d。" % [Catalog.ability_name(id), player_shield])
		"leaf", "winter":
			concealed_round = round_number
			_note("%s：获得隐蔽。" % Catalog.ability_name(id))

func _hit_enemy(id: String, amount: int) -> void:
	var actual := maxi(0, amount - enemy_shield)
	enemy_shield = 0
	enemy_hp = maxi(0, enemy_hp - actual)
	_note("%s造成 %d 点伤害。" % [Catalog.ability_name(id), actual])

func _enemy_move() -> void:
	enemy_shield = 0
	if intent.has("guard"):
		_threshold_used = true
		enemy_shield = intent["guard"]
		_note("对手缩防，获得 %d 点护盾。" % enemy_shield)
		return
	var amount: int = intent["damage"]
	if concealed_round > 0:
		amount = floori(float(amount) / 2.0)
	var actual := maxi(0, amount - player_shield)
	if amount > 0:
		player_shield = 0
	hp = maxi(0, hp - actual)
	if actual > 0 and intent.has("slow"):
		slow_round = round_number + 1
	_note("%s造成 %d 点伤害%s。" % [intent["name"], actual, "并附加迟滞" if slow_round > round_number else ""])

func _random_hand() -> Array[String]:
	var candidates := _pool.duplicate()
	var result: Array[String] = []
	while not candidates.is_empty() and result.size() < 2:
		var index := _rng.randi_range(0, candidates.size() - 1)
		result.append(candidates.pop_at(index))
	return result

func _refill(slot: int) -> void:
	var candidates: Array[String] = _pool.filter(func(id: String) -> bool: return id not in hand)
	if not candidates.is_empty():
		hand[slot] = _sample(candidates)

func _sample(candidates: Array[String]) -> String:
	return candidates[_rng.randi_range(0, candidates.size() - 1)]

func _note(message: String) -> void:
	log_lines.push_front(message)
	if log_lines.size() > 5:
		log_lines.pop_back()

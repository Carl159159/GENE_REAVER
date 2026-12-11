extends Control

signal leave_requested
signal _motion_phase_done

const Rules := preload("res://battle/wetland_trial.gd")
const Saves := preload("res://save/wetland_save.gd")
const Catalog := preload("res://content/wetland_codex_catalog.gd")
const Lab := preload("res://app/wetland_lab.gd")
const UiSounds := preload("res://app/ui_audio.gd")
const HudSkin := preload("res://app/battle_hud_skin.gd")
const ImpactFx := preload("res://app/battle_impact_fx.gd")
const ContactSequence := preload("res://app/battle_contact_sequence.gd")
const BiteImpact := preload("res://app/battle_bite_impact.gd")
const KickImpact := preload("res://app/battle_kick_impact.gd")
const Rig := preload("res://assets/creatures/dog/base/frame_0/rigged_canine.tscn")
const Canine := preload("res://assets/creatures/dog/base/frame_0/rigged_canine.gd")
const ModuleMoves := preload("res://assets/creatures/dog/base/frame_0/wetland_module_attacks.gd")
const ImpactAudio := preload("res://app/battle_impact_audio.gd")
const CombatVisual := preload("res://app/battle_combatant_visual.gd")
const Type := preload("res://app/ui_typography.gd")
const ARENA := preload("res://assets/environments/arenas/wet_reed_shoal_polluted.png")
const DRY_ARENA := preload("res://assets/environments/arenas/dry_riverbed.png")
const SNOW_ARENA := preload("res://assets/environments/arenas/snow_forest_trail.png")
const Hyena := preload("res://assets/creatures/opponents/spotted_hyena.tscn")
const Wolf := preload("res://assets/creatures/opponents/gray_wolf.tscn")
const InfectedWader := preload("res://assets/creatures/opponents/infected_wader.tscn")
const InfectedWaderPose := preload("res://assets/creatures/opponents/infected_wader_pose.gd")
const STAGES := {
	Rules.DRY_RIVERBED: {
		"arena": DRY_ARENA, "title": "枯河床", "terrain": "干燥河床", "enemy": "斑鬣狗", "scene": Hyena,
		"brief": "斑鬣狗会架盾、撕咬，再用后肢重蹬。护盾可用基础招式消耗，也可以直接破盾。",
		"hint": "留意敌方架盾回合，趁护盾消耗后进攻。",
		"observation": "斑鬣狗头部与牙列",
	},
	Rules.SNOW_FOREST_TRAIL: {
		"arena": SNOW_ARENA, "title": "雪林兽径", "terrain": "压实积雪", "enemy": "灰狼", "scene": Wolf,
		"brief": "灰狼会抓挠、弹跃踢击，再撕咬。弹跃踢击会造成伤害，并给灰狼留下护盾。",
		"hint": "可以在踢击前架盾，下一回合用基础招式消耗薄盾，或用部件技能打穿。",
		"observation": "灰狼头部与足迹",
	},
	Rules.REED_SHOAL: {
		"arena": ARENA, "title": "芦苇浅滩", "terrain": "污染浅水", "enemy": "孢蚀长喙鹭", "scene": InfectedWader,
		"brief": "重刺会提前预告。可以先用护盾接招，再用划水突进反击。",
		"hint": "留意重刺预告。合壳护身可吸收 12 点伤害。",
	},
}
const MINT := Color("#a7e5c8")
const AMBER := Color("#f5cb8a")
const BONE := Color("#eff4e9")
const ENERGY_ON := Color("#b7df78")
const ENERGY_OFF := Color("#202d2a")
const ENERGY_RAIL_Y := 552.0
const STAGE_SIZE := Vector2(1280, 720)
const STAGE_FOCUS := Vector2(640, 452)
const STAGE_ZOOM := 1.26
const PLAYER_HOME := Vector2(410, 511)
const ENEMY_HOME := Vector2(921, 510)
# The canine rig uses local Z 0–5, including the raised spring foot and both jaws.
const GROUND_DEPTH := 1
const BODY_DEPTH := 8
const ACTION_DEPTH := 24
const IMPACT_DEPTH := 48
const LEAP_START := {
	&"kick": 0.19, ModuleMoves.SPRING: 0.35,
	ModuleMoves.FROG: 0.20, ModuleMoves.WEBBED: 0.12,
}

var loadout: Dictionary
var workbench := ""
var testing := false
var trial_id := Rules.REED_SHOAL
var state: Rules
var _actor: Node2D
var _opponent: Node2D
var _wader: InfectedWaderPose
var _enemy_canine: Canine
var _stage_info: Dictionary
var _stage: Node2D
var _ground_fx: Node2D
var _impact_fx: Node2D
var _actor_visual: CombatVisual
var _opponent_visual: CombatVisual
var _rig: Canine
var _interface: Control
var _combat_numbers: Control
var _buttons: Array[Button] = []
var _refresh_button: Button
var _leave_button: Button
var _readout: Label
var _prediction: Label
var _energy_lamps: Array[Panel] = []
var _player_hp: Label
var _enemy_hp: Label
var _player_bar: ProgressBar
var _enemy_bar: ProgressBar
var _overlay: PanelContainer
var _skill_costs: Dictionary[Button, Label] = {}
var _skill_hints: Dictionary[Button, Dictionary] = {}
var _hovered: Button
var _hover_timer: Timer
var _hover_card: Panel
var _hover_title: Label
var _hover_stats: Label
var _hover_detail: Label
var _impact_audio: ImpactAudio
var _busy := false
var _motion_phase: Tween
var _motion_generation := 0
var _prepared_contact: ContactSequence

func _ready() -> void:
	_stage_info = STAGES[trial_id]
	_build_stage()
	state = Rules.new(loadout, randi(), _rig.can_play_canine_kick(), trial_id)
	_build_hud()
	_briefing()

func _build_stage() -> void:
	var world := CanvasLayer.new()
	world.name = "FightWorld"
	# Creature parts and hit effects sort within the arena, beneath every battle control.
	world.layer = -1
	add_child(world)
	_stage = Node2D.new()
	_stage.name = "FightStage"
	_stage.scale = Vector2.ONE * STAGE_ZOOM
	_stage.position = STAGE_FOCUS * (1.0 - STAGE_ZOOM)
	world.add_child(_stage)
	var backdrop := TextureRect.new()
	backdrop.texture = _stage_info["arena"]
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = MOUSE_FILTER_IGNORE
	backdrop.size = STAGE_SIZE
	_stage.add_child(backdrop)
	_ground_fx = _stage_band("GroundEffects", GROUND_DEPTH)
	_impact_fx = _stage_band("ContactEffects", IMPACT_DEPTH)
	_actor = Node2D.new()
	_actor.name = "Combatant"
	_actor.position = PLAYER_HOME
	_stage.add_child(_actor)
	_shadow(_actor, Vector2(-29, -3), Vector2(160, 13))
	_actor_visual = _visual_for(_actor)
	_rig = Rig.instantiate()
	_rig.scale = Vector2(0.38, 0.38)
	for slot: String in Lab.SLOT_FRAMES:
		var part: Dictionary = Catalog.MODULES.get(loadout.get(slot, ""), {})
		_rig.set(Lab.SLOT_FRAMES[slot], part.get("frame", 0))
	_rig.set_forest_look(loadout)
	_actor_visual.add_child(_rig)
	_rig.set_idle_enabled(true)
	_opponent = Node2D.new()
	var enemy_scene: PackedScene = _stage_info["scene"]
	_opponent.name = enemy_scene.get_state().get_node_name(0)
	_opponent.position = ENEMY_HOME
	_stage.add_child(_opponent)
	_opponent_visual = _visual_for(_opponent)
	if trial_id != Rules.REED_SHOAL:
		_shadow(_opponent, Vector2(29, -3), Vector2(160, 13))
		_enemy_canine = enemy_scene.instantiate()
		_enemy_canine.transform = Transform2D(Vector2(-0.38, 0), Vector2(0, 0.38), Vector2.ZERO)
		_opponent_visual.add_child(_enemy_canine)
		_enemy_canine.set_idle_enabled(true)
	else:
		_shadow(_opponent, Vector2(-48, -3), Vector2(143, 12))
		_wader = enemy_scene.instantiate()
		_opponent_visual.add_child(_wader)
	_impact_audio = ImpactAudio.new()
	add_child(_impact_audio)

func _stage_band(label: String, depth: int) -> Node2D:
	var band := Node2D.new()
	band.name = label
	band.z_index = depth
	_stage.add_child(band)
	return band

func _visual_for(combatant: Node2D) -> CombatVisual:
	var visual := CombatVisual.new()
	visual.name = "CreatureVisual"
	visual.z_index = BODY_DEPTH
	combatant.add_child(visual)
	return visual

func _shadow(parent: Node2D, center: Vector2, radius: Vector2) -> void:
	var shadow := Polygon2D.new()
	var outline := PackedVector2Array()
	for i in 28:
		outline.append(center + Vector2.from_angle(i * TAU / 28) * radius)
	shadow.polygon = outline
	shadow.color = Color("#1a343969")
	shadow.z_index = GROUND_DEPTH
	parent.add_child(shadow)

func _build_hud() -> void:
	_interface = Control.new()
	_interface.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_interface)
	_combat_numbers = Control.new()
	_combat_numbers.name = "CombatNumbers"
	_combat_numbers.mouse_filter = MOUSE_FILTER_IGNORE
	_interface.add_child(_combat_numbers)
	var player_panel := _panel(Rect2(42, 42, 503, 50), HudSkin.HEALTH)
	var enemy_panel := _panel(Rect2(735, 42, 503, 50), HudSkin.HEALTH, Color("#ebd2bc"))
	_texture(_interface, HudSkin.texture(HudSkin.DUEL), Rect2(586, 13, 108, 85))
	_label(_interface, "犬形模拟体", Rect2(51, 12, 481, 34), 30)
	var enemy_name := _label(_interface, _stage_info["enemy"], Rect2(748, 12, 481, 34), 30)
	enemy_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_player_bar = _bar(player_panel, Rules.MAX_HP, Color("#548e75"))
	_enemy_bar = _bar(enemy_panel, state.enemy_max_hp, Color("#a4774d"), true)
	_player_hp = _label(player_panel, "", Rect2(39, 10, 411, 29), 18)
	_enemy_hp = _label(enemy_panel, "", Rect2(39, 10, 411, 29), 18)
	_enemy_hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_readout = _label(_interface, "", Rect2(520, 95, 240, 29), 21, BONE, true)
	var width := 378.0 if trial_id == Rules.SNOW_FOREST_TRAIL else 314.0
	var forecast := _panel(Rect2(1232 - width, 94, width, 38), HudSkin.CARD)
	_prediction = _label(forecast, "", Rect2(11, 2, width - 22, 31), 19, AMBER, true)
	_texture(_interface, HudSkin.texture(HudSkin.RAIL), Rect2(273, ENERGY_RAIL_Y, 522, 36), true)
	for index in Rules.MAX_ENERGY:
		var lamp := Panel.new()
		lamp.position = Vector2(307 + 82 * index, 561)
		lamp.size = Vector2(39, 21)
		lamp.mouse_filter = MOUSE_FILTER_IGNORE
		_interface.add_child(lamp)
		_energy_lamps.append(lamp)
	var move_count := state.basic_actions.size() + 2
	var first_x := 276.0 - 40.0 * (move_count - 4)
	for index in move_count:
		var button := _action("Move_%d" % index, Rect2(first_x + 129 * index, 588, 121, 114),
			_use_action.bind(_move_index(index)), true)
		_buttons.append(button)
	_refresh_button = _action("Refresh", Rect2(first_x + 129 * move_count + 11, 606, 86, 84), _resample)
	_refresh_button.icon = HudSkin.action_icon("refresh")
	_leave_button = _action("LeaveTrial", Rect2(first_x - 97, 606, 86, 84), _retreat, false, false)
	_leave_button.icon = HudSkin.action_icon("leave")
	_hint(_leave_button, "返回实验室", "", "结束本次试炼并返回当前实验室。")
	_build_hover_card()

func _briefing() -> void:
	_set_interactive(false)
	_sync()
	var card := _card()
	_line(card, _stage_info["title"], 29, MINT).name = "BriefingTitle"
	_line(card, "%s  /  %s" % [_stage_info["terrain"], _stage_info["enemy"]], 18, AMBER)
	_line(card, _stage_info["brief"], 19).name = "BriefingDescription"
	if Saves.fitted_torso(Saves.load_config(workbench)) == Saves.Adaptation.TIGER:
		_line(card, "本场使用犬型战斗演示外观，实验室仍保留虎躯干。", 17)
	var choices := PackedStringArray()
	for id: String in loadout.values():
		if state.has_module_skill(id):
			choices.append(Rules.skill(id)["name"])
	var basics := PackedStringArray()
	for id: String in state.basic_actions:
		basics.append(Rules.skill(id)["name"])
	_line(card, "基础技能  /  " + "、".join(basics), 17)
	if not choices.is_empty():
		_line(card, "本场可用部件技能  /  " + "、".join(choices), 17)
	_card_button(card, "BeginTrial", "开始战斗", _begin_trial).grab_focus()
	_card_button(card, "BriefingBack", "返回实验室", leave_requested.emit)

func _begin_trial() -> void:
	_close_card()
	_sync()
	_set_interactive(true)
	_buttons[0].grab_focus()

func _use_action(index: int) -> void:
	if _busy:
		return
	var event := state.use_action(index)
	if event.is_empty():
		return
	_set_interactive(false)
	_readout.text = "我方行动 · %s" % event["name"]
	if not await _animate_attack(event, true):
		return
	if state.turn == Rules.Turn.FINISHED:
		_result()
		return
	event = state.enemy_action()
	_readout.text = "对手行动 · %s" % event["name"]
	if not await _animate_attack(event, false):
		return
	if state.turn == Rules.Turn.FINISHED:
		_result()
	else:
		_sync()
		_set_interactive(true)

func _animate_attack(event: Dictionary, player: bool) -> bool:
	var actor := _actor if player else _opponent
	var target := _opponent if player else _actor
	var canine := _rig if player else _enemy_canine
	var actor_visual := _actor_visual if player else _opponent_visual
	var target_visual := _opponent_visual if player else _actor_visual
	var origin := actor.position
	var guard: int = event["guard"]
	var attacking: bool = event["damage"] > 0 or event["blocked"] > 0
	var direction := 1.0 if player else -1.0
	var move := StringName(event["id"])
	var action: StringName = Catalog.MODULES.get(move, {}).get("motion", move)
	var motion := canine.attack_for_action(action) if canine != null else &""
	if motion == ModuleMoves.HERON:
		action = &"A07"
	var original_impact := &""
	if canine != null and event["damage"] > 0:
		if action == &"bite":
			original_impact = &"bite"
		elif motion == &"kick":
			original_impact = &"kick"
	if attacking:
		actor_visual.z_index = ACTION_DEPTH
		var prepare := Callable()
		if not _contact_kind(action).is_empty():
			prepare = _prepare_contact.bind(action, direction, event)
		if not motion.is_empty():
			if not await _canine_approach(actor, target, canine, motion, original_impact, direction, prepare):
				return false
		elif canine == null:
			if not await _enemy_approach(move, prepare):
				return false
		else:
			var pause := create_tween()
			pause.tween_interval(0.18)
			if not await _wait_for_motion(pause):
				return false
	elif canine == null:
		var fold := create_tween().set_parallel()
		_wader.queue_pose(fold, move, 0.18)
		if not await _wait_for_motion(fold):
			return false
	elif guard > 0:
		canine.take_attack_control()
		var duck := create_tween()
		duck.tween_method(_guard_pose.bind(action, canine), 0.0, 1.0, 0.40)
		if not await _wait_for_motion(duck):
			return false
		canine.finish_attack()
	_sync_bars()
	_actor_visual.show_guard(state.shield > 0)
	_opponent_visual.show_guard(state.enemy_shield > 0)
	if attacking:
		if original_impact.is_empty():
			var point := target.position + (Vector2(-112, -125) if player else Vector2(153, -128))
			if not motion.is_empty():
				point = _stage.to_local(canine.strike_marker(motion))
			elif canine == null:
				point = _stage.to_local(_wader.strike_marker())
			_contact_effect(action, point, direction, event)
		target_visual.react(event["damage"], event["blocked"], direction)
		_impact_audio.play_impact(action if event["damage"] > 0 else &"guard")
		var block_note := "挡 %d" % event["blocked"] if event["blocked"] > 0 else ""
		_float_number(target.position + Vector2(0, -199), event["damage"], block_note)
	if guard > 0:
		if not attacking:
			_impact_audio.play_impact(&"guard")
		_float_number(actor.position + Vector2(0, -190), 0, "+%d 护盾" % guard)
	if attacking:
		if not await _recover(actor, canine, origin, direction, motion):
			return false
	elif canine == null:
		var rest := create_tween()
		rest.tween_interval(0.18)
		_wader.queue_pose(rest, &"rest", 0.19)
		if not await _wait_for_motion(rest):
			return false
	if attacking and not motion.is_empty():
		canine.finish_attack()
	actor_visual.z_index = BODY_DEPTH
	if canine == null:
		_wader.set_process(true)
	if state.turn == Rules.Turn.FINISHED and (state.won or state.hp <= 0):
		var defeated := _opponent if state.won else _actor
		var collapse := create_tween().set_parallel()
		collapse.tween_property(defeated, "modulate", Color("#879598"), 0.24)
		if state.won and _wader != null:
			_wader.queue_pose(collapse, &"collapse", 0.24)
		else:
			collapse.tween_property(defeated, "rotation", 0.14 if state.won else -0.14, 0.24)
			collapse.tween_property(defeated, "position:y", defeated.position.y + 12.0, 0.24)
		if not await _wait_for_motion(collapse):
			return false
	return true

func _canine_approach(actor: Node2D, target: Node2D, canine: Canine, motion: StringName,
		original_impact: StringName, direction: float, prepare: Callable) -> bool:
	canine.take_attack_control()
	var contact := canine.attack_contact(motion)
	_sample_at(contact, motion, canine, direction)
	var strike_point := _stage.to_local(canine.strike_marker(motion))
	var reach := strike_point.x - actor.position.x
	var from := actor.position
	var move_limit := 365.0 if motion in [&"kick", ModuleMoves.FROG, ModuleMoves.TAIL] else 222.0
	var gap := 119.0 if direction > 0.0 else 153.0
	var approach := (target.position.x - direction * gap - reach - from.x) * direction
	var to := from + Vector2(clampf(approach, 0.0, move_limit) * direction, 0.0)
	var projected_contact := strike_point + to - from
	_sample_at(0.0, motion, canine, direction)
	if LEAP_START.has(motion):
		var launch := create_tween().set_parallel()
		_effect(&"ground", from + Vector2(-94 * direction, 0), direction)
		var launch_time: float = LEAP_START[motion]
		launch.tween_method(func(time: float) -> void:
			actor.position = from.lerp(to, smoothstep(launch_time, contact, time))
			_sample_at(time, motion, canine, direction)
		, 0.0, contact, contact)
		if original_impact == &"kick":
			launch.tween_callback(_original_impact.bind(target, original_impact, direction)).set_delay(contact - KickImpact.CONTACT_TIME)
		_queue_contact(launch, prepare, projected_contact, contact)
		return await _wait_for_motion(launch)
	if not from.is_equal_approx(to):
		var hop := create_tween()
		_effect(&"ground", from + Vector2(-38 * direction, 0), direction)
		hop.tween_method(_canine_hop.bind(from, to, 47.0, motion, actor, canine), 0.0, 1.0, 0.26)
		if not await _wait_for_motion(hop):
			return false
	var strike := create_tween().set_parallel()
	strike.tween_method(_sample_at.bind(motion, canine, direction), 0.0, contact, contact)
	if original_impact == &"bite":
		strike.tween_callback(_original_impact.bind(target, original_impact, direction)).set_delay(contact - BiteImpact.CONTACT_TIME)
	_queue_contact(strike, prepare, projected_contact, contact)
	return await _wait_for_motion(strike)

func _sample_at(time: float, motion: StringName, canine: Canine, direction: float) -> void:
	canine.sample_attack(motion, time)
	if motion == ModuleMoves.TAIL:
		var size := absf(canine.scale.y)
		var facing := (-size if time >= 0.27 and time < 0.76 else size) * direction
		canine.transform = Transform2D(Vector2(facing, 0), Vector2(0, size), canine.position)
	if motion == &"kick":
		# Keep the rising head below the HUD at the trial's close camera distance.
		canine.shift.y *= 0.23
		canine.tilt *= 0.58
		canine.apply_pose()

func _canine_hop(progress: float, start: Vector2, finish: Vector2, height: float,
		motion: StringName, actor: Node2D, canine: Canine) -> void:
	actor.position = start.lerp(finish, smoothstep(0.0, 1.0, progress))
	var air := 4.0 * progress * (1.0 - progress)
	canine.position.y = -height * air
	if motion in [&"bite", &"scratch", &"kick"] and canine.attack_for_action(&"bite") == &"bite":
		canine.sample_attack(&"bite", 0.26 * air)
	else:
		canine.fore_near_angle = -15.0 * air
		canine.fore_far_angle = -11.0 * air
		canine.fore_plant = 1.0 - air
		canine.apply_pose()

func _guard_pose(progress: float, action: StringName, canine: Canine) -> void:
	var weight := sin(progress * PI)
	match action:
		&"A02":
			canine.shift = Vector2(-10, 22) * weight
			canine.head_shift = Vector2(-14, -6) * weight
			canine.tilt = 6.0 * weight
		&"A03":
			canine.shift = Vector2(7, -9) * weight
			canine.hind_near_angle = -16.0 * weight
			canine.hind_plant = 1.0 - weight
		_:
			canine.shift = Vector2(0, 9) * weight
			canine.tilt = 3.0 * weight
	canine.apply_pose()

func _enemy_approach(move: StringName, prepare_contact: Callable) -> bool:
	var heavy := move == &"heavy_thrust"
	var windup := 0.24 if heavy else 0.20
	var prepare := create_tween().set_parallel()
	_wader.queue_pose(prepare, &"windup", windup)
	if not await _wait_for_motion(prepare):
		return false
	var from := _opponent.position
	var to := from + Vector2(-112 if heavy else -95, 0)
	var bound := create_tween()
	var duration := 0.24
	_effect(&"ground", from + Vector2(42, 0), 1.0)
	bound.tween_method(_bound_step.bind(_opponent, _wader, from, to, 43.0 if heavy else 31.0), 0.0, 1.0, duration)
	_wader.queue_pose(bound, move, duration)
	if prepare_contact.is_valid():
		var local_point := _stage.to_local(_wader.posed_strike_marker(move)) + to - from - _wader.position
		_queue_contact(bound, prepare_contact, local_point, duration)
	return await _wait_for_motion(bound)

func _recover(actor: Node2D, canine: Canine, home: Vector2, direction: float,
		motion: StringName) -> bool:
	if canine == null or motion.is_empty():
		var settle := create_tween()
		settle.tween_interval(CombatVisual.REACTION_TIME)
		if not await _wait_for_motion(settle):
			return false
	if canine != null:
		if motion.is_empty():
			return true
		var contact := canine.attack_contact(motion)
		var end := canine.attack_length(motion)
		var follow_through := create_tween()
		follow_through.tween_method(_sample_at.bind(motion, canine, direction), contact, end, end - contact)
		if not await _wait_for_motion(follow_through):
			return false
		if not actor.position.is_equal_approx(home):
			var landing := create_tween()
			landing.tween_method(_canine_hop.bind(actor.position, home, 27.0, motion, actor, canine), 0.0, 1.0, 0.27)
			if not await _wait_for_motion(landing):
				return false
	else:
		var landing := create_tween()
		landing.tween_method(_bound_step.bind(actor, _wader, actor.position, home, 27.0), 0.0, 1.0, 0.29)
		_wader.queue_pose(landing, &"rest", 0.29)
		if not await _wait_for_motion(landing):
			return false
	_effect(&"ground", home + Vector2(-22 * direction, 0), 1.0)
	return true

func _wait_for_motion(tween: Tween) -> bool:
	var generation := _motion_generation
	_motion_phase = tween
	tween.finished.connect(_end_motion_phase, CONNECT_ONE_SHOT)
	await _motion_phase_done
	return generation == _motion_generation

func _end_motion_phase() -> void:
	_motion_phase = null
	_motion_phase_done.emit()

func _cancel_motion() -> void:
	_motion_generation += 1
	_prepared_contact = null
	if _motion_phase != null:
		_motion_phase.kill()
		_end_motion_phase()

func _exit_tree() -> void:
	_cancel_motion()

func _bound_step(progress: float, actor: Node2D, body: Node2D, start: Vector2, finish: Vector2, height: float) -> void:
	actor.position = start.lerp(finish, progress)
	body.position.y = -4.0 * height * progress * (1.0 - progress)

func _effect(kind: StringName, point: Vector2, direction: float) -> void:
	var feedback := ImpactFx.new()
	feedback.kind = kind
	feedback.direction = direction
	feedback.position = point
	(_ground_fx if kind == &"ground" else _impact_fx).add_child(feedback)

func _contact_kind(action: StringName) -> StringName:
	match action:
		&"scratch": return &"canine_scratch"
		&"A07", &"peck", &"heavy_thrust": return &"beak_peck"
		&"A05": return &"rudder_sweep"
		_: return &""

func _queue_contact(tween: Tween, prepare: Callable, point: Vector2, contact: float) -> void:
	if prepare.is_valid():
		tween.parallel().tween_callback(prepare.bind(point)).set_delay(maxf(contact - ContactSequence.CONTACT_TIME, 0.0))

func _prepare_contact(point: Vector2, action: StringName, direction: float, event: Dictionary) -> void:
	var animation := ContactSequence.new()
	animation.kind = _contact_kind(action)
	animation.position = point
	animation.direction = direction
	animation.damage = event["damage"]
	animation.blocked = event["blocked"]
	animation.size_multiplier = 1.13 if action == &"heavy_thrust" else 1.0
	_impact_fx.add_child(animation)
	_prepared_contact = animation

func _contact_effect(action: StringName, point: Vector2, direction: float, event: Dictionary) -> void:
	if _contact_kind(action).is_empty():
		_effect(action, point, direction)
		return
	if not is_instance_valid(_prepared_contact):
		_prepare_contact(point, action, direction, event)
	_prepared_contact.land(point)
	_prepared_contact = null

func _original_impact(target: Node2D, kind: StringName, direction: float) -> void:
	var feedback: Node2D = KickImpact.new() if kind == &"kick" else BiteImpact.new()
	var height := -144.0 if kind == &"kick" else -155.0
	feedback.position = target.position + Vector2(-55 * direction, height)
	_impact_fx.add_child(feedback)
	if direction < 0.0:
		var size := feedback.scale.y
		feedback.transform = Transform2D(Vector2(-size, 0), Vector2(0, size), feedback.position)

func _float_number(stage_point: Vector2, damage: int, detail := "") -> void:
	var popup := Control.new()
	popup.name = "CombatNumber"
	popup.mouse_filter = MOUSE_FILTER_IGNORE
	var point := _stage.transform * stage_point - Vector2(105, 44 if damage > 0 else 0)
	point.x = clampf(point.x, 0, STAGE_SIZE.x - 210)
	point.y = maxf(point.y, 179)
	popup.position = point
	_combat_numbers.add_child(popup)

	if damage > 0:
		var number := _label(popup, str(damage), Rect2(0, 0, 210, 74), 66, Color.WHITE, true)
		number.name = "DamageDigits"
		number.add_theme_font_override("font", Type.DAMAGE)
	if not detail.is_empty():
		var detail_top := 64.0 if damage > 0 else 0.0
		_label(popup, detail, Rect2(0, detail_top, 210, 28), 22, MINT, true)

	popup.pivot_offset = Vector2(105, 32)
	popup.scale = Vector2.ONE * 0.79
	var flight := popup.create_tween().set_parallel()
	flight.tween_property(popup, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	flight.tween_property(popup, "position:y", point.y - 43, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	flight.tween_property(popup, "modulate:a", 0.0, 0.37).set_delay(0.25)
	flight.chain().tween_callback(popup.queue_free)

func _sync() -> void:
	_sync_bars()
	_readout.text = "第 %d 回合" % state.round_number
	var stats := PackedStringArray()
	if state.intent["damage"] > 0:
		stats.append("%d 伤害" % state.intent["damage"])
	if state.intent["guard"] > 0:
		stats.append("%d 护盾" % state.intent["guard"])
	_prediction.text = "预告  %s  ·  %s" % [state.intent["name"], " + ".join(stats)]
	var intent_ink := AMBER if state.intent["id"] == &"heavy_thrust" else Color("#d9dfcb")
	_prediction.add_theme_color_override("font_color", MINT if state.intent["guard"] > 0 else intent_ink)
	_update_keys()

func _sync_bars() -> void:
	_player_bar.value = state.hp
	_enemy_bar.value = state.enemy_hp
	_player_hp.text = "%d / %d%s" % [state.hp, Rules.MAX_HP,
		"    盾 %d" % state.shield if state.shield > 0 else ""]
	_enemy_hp.text = "%d / %d%s" % [state.enemy_hp, state.enemy_max_hp,
		"    盾 %d" % state.enemy_shield if state.enemy_shield > 0 else ""]

func _set_interactive(allowed: bool) -> void:
	_busy = not allowed
	_hide_hover_card()
	_update_keys()

func _move_index(slot: int) -> int:
	var base_count := state.basic_actions.size()
	return -slot - 1 if slot < base_count else slot - base_count

func _update_keys() -> void:
	var lit := HudSkin.enamel(ENERGY_ON, Color("#647e4e"))
	var unlit := HudSkin.enamel(ENERGY_OFF, Color("#4b6058"))
	lit.set_corner_radius_all(9)
	unlit.set_corner_radius_all(9)
	lit.shadow_color = Color("#b7df7844")
	lit.shadow_size = 3
	for index in _energy_lamps.size():
		_energy_lamps[index].add_theme_stylebox_override("panel", lit if index < state.energy else unlit)
	for index in _buttons.size():
		var button := _buttons[index]
		var id := state.action_id(_move_index(index))
		if id.is_empty():
			button.icon = null
			button.accessibility_name = "空技能格"
			_skill_hints.erase(button)
			_skill_costs[button].hide()
			button.disabled = true
			continue
		var move := Rules.skill(id)
		var stats := PackedStringArray()
		if move.has("attack"):
			stats.append("%d 伤害" % move["attack"])
		if move.has("guard"):
			stats.append("%d 护盾" % move["guard"])
		button.icon = HudSkin.action_icon(id)
		if button.icon == null and Catalog.ITEMS.has(id):
			button.icon = Catalog.skill_icon(Catalog.MODULES[id])
			if button.icon == null:
				button.icon = Catalog.part_art(Catalog.ITEMS[id])
		var can_pay := state.energy >= int(move["cost"])
		_price(button, move["cost"], can_pay)
		_hint(button, move["name"], "%d 能量  ·  %s" % [move["cost"], " + ".join(stats)],
			move["hint"] if can_pay else "能量不足。 " + move["hint"])
		button.disabled = _busy or not can_pay
	_refresh_button.disabled = _busy or not state.can_refresh()
	_price(_refresh_button, Rules.REFRESH_COST, state.energy >= Rules.REFRESH_COST)
	_hint(_refresh_button, "刷新技能", "%d 能量" % Rules.REFRESH_COST, "更换当前可选技能，本轮仍可继续出招。")
	_leave_button.disabled = _busy

func _resample() -> void:
	if not _busy and state.refresh():
		_hide_hover_card()
		_sync()

func _retreat() -> void:
	if not _busy:
		leave_requested.emit()

func _result() -> void:
	_set_interactive(false)
	_predict_finished()
	var card := _card()
	_line(card, "观察完成" if state.won else "试炼结束", 32, MINT if state.won else AMBER)
	_line(card, _stage_info["title"] + "  /  " + ("胜利" if state.won else "失败"), 19)
	var next_button: Button
	if state.won:
		var stored: ConfigFile = null if testing else Saves.load_config(workbench)
		var recorded := Saves.trial_observations(stored, trial_id)
		if not testing and not Saves.trial_completed(stored, trial_id):
			for part_id: String in Catalog.FOREST_UNLOCKS:
				if Catalog.FOREST_UNLOCKS[part_id] == trial_id:
					_line(card, "解锁部件 · " + Catalog.ITEMS[part_id]["name"], 18, MINT)
		var first: String = Saves.FIRST_OBSERVATIONS.get(trial_id, "")
		if not first.is_empty() and first not in recorded:
			_line(card, "首胜观察 · " + _stage_info["observation"], 18)
		for id: String in state.observations:
			var entry: Dictionary = Catalog.ITEMS[id]
			_line(card, "%s  ·  %s" % [entry["name"], Rules.skill(id)["name"]], 18)
		if state.observations.is_empty() and first.is_empty():
			_line(card, "本场以基础招式取胜。试用部件技能可补充观察记录。", 17)
		if testing:
			_line(card, "测试场次，观察仅在本场显示。", 16, MINT)
		elif Saves.record_trial(workbench, state.observations, trial_id):
			_line(card, "观察已写入存档", 16, MINT)
		else:
			_line(card, "存档写入失败，可重试保存。", 16, AMBER)
			next_button = _card_button(card, "RetrySave", "重试保存", _result)
	else:
		var cause := "生命耗尽" if state.hp <= 0 else "达到回合上限"
		_line(card, cause, 17, AMBER)
		_line(card, _stage_info["hint"], 17)
		next_button = _card_button(card, "RetryTrial", "再试一次", _restart)
	var back := _card_button(card, "ResultReturn", "返回实验室", leave_requested.emit)
	(next_button if next_button != null else back).grab_focus()

func _predict_finished() -> void:
	_prediction.text = "试炼结算"
	_prediction.add_theme_color_override("font_color", MINT if state.won else AMBER)
	_readout.text = "第 %d 回合结束" % state.round_number

func _restart() -> void:
	_cancel_motion()
	_impact_audio.clear()
	for band: CanvasItem in [_ground_fx, _impact_fx, _combat_numbers]:
		for child in band.get_children():
			child.queue_free()
	for visual: CombatVisual in [_actor_visual, _opponent_visual]:
		visual.reset()
		visual.z_index = BODY_DEPTH
	state = Rules.new(loadout, randi(), _rig.can_play_canine_kick(), trial_id)
	_actor.position = PLAYER_HOME
	_actor.rotation = 0.0
	_actor.modulate = Color.WHITE
	_opponent.position = ENEMY_HOME
	_opponent.rotation = 0.0
	_opponent.modulate = Color.WHITE
	_rig.transform = Transform2D(0.0, Vector2(0.38, 0.38), 0.0, Vector2.ZERO)
	_rig.finish_attack()
	if _enemy_canine != null:
		_enemy_canine.transform = Transform2D(Vector2(-0.38, 0), Vector2(0, 0.38), Vector2.ZERO)
		_enemy_canine.finish_attack()
	else:
		_wader.reset_pose()
	_begin_trial()

func _card() -> VBoxContainer:
	_close_card()
	_overlay = PanelContainer.new()
	_overlay.position = Vector2(350, 163)
	_overlay.custom_minimum_size = Vector2(580, 250)
	_overlay.add_theme_stylebox_override("panel", HudSkin.plaque(HudSkin.CARD, Color.WHITE, 37))
	_interface.add_child(_overlay)
	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 9)
	_overlay.add_child(contents)
	return contents

func _close_card() -> void:
	if is_instance_valid(_overlay):
		_overlay.hide()
		_overlay.queue_free()
		_overlay = null

func _panel(bounds: Rect2, region: Rect2, tint := Color.WHITE) -> Panel:
	var panel := Panel.new()
	panel.position = bounds.position
	panel.size = bounds.size
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", HudSkin.plaque(region, tint))
	_interface.add_child(panel)
	return panel

func _texture(parent: Control, art: Texture2D, bounds: Rect2, stretched := false) -> void:
	var picture := TextureRect.new()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE if stretched else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture = art
	picture.position = bounds.position
	picture.size = bounds.size
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(picture)

func _label(parent: Control, caption: String, bounds: Rect2, size: int, ink := BONE, center := false) -> Label:
	var label := Label.new()
	label.text = caption
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", Type.TITLE if size >= 24 else Type.BODY)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", ink)
	label.add_theme_color_override("font_shadow_color", Color("#15201a"))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	if center:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = bounds.position
	label.size = bounds.size
	parent.add_child(label)
	return label

func _line(parent: Control, caption: String, size: int, ink := BONE) -> Label:
	var label := _label(parent, caption, Rect2(), size, ink)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 496
	return label

func _button(parent: Control, node_name: String, caption: String, bounds: Rect2, callback: Callable, skill := false) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = caption
	button.position = bounds.position
	button.size = bounds.size
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.add_theme_font_override("font", Type.TITLE)
	button.add_theme_font_size_override("font_size", 21)
	button.add_theme_color_override("font_color", BONE)
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 76 if skill else 46)
	button.add_theme_constant_override("h_separation", 10)
	HudSkin.button(button, HudSkin.SKILL if skill else HudSkin.CARD)
	UiSounds.bind_key(button)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _action(node_name: String, bounds: Rect2, callback: Callable, skill := false, shows_cost := true) -> Button:
	var button := _button(_interface, node_name, "", bounds, callback, skill)
	if not skill:
		HudSkin.button(button, HudSkin.UTILITY)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.mouse_entered.connect(_arm_hover_card.bind(button))
	button.mouse_exited.connect(_hide_hover_card)
	if shows_cost:
		var price := _label(button, "", Rect2(bounds.size - Vector2(33, 31), Vector2(31, 29)), 19, BONE, true)
		price.add_theme_font_override("font", Type.NUMBERS)
		price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_skill_costs[button] = price
	return button

func _price(button: Button, cost: int, payable: bool) -> void:
	var badge := _skill_costs[button]
	badge.text = str(cost)
	badge.add_theme_stylebox_override("normal", HudSkin.enamel(
		Color("#264637") if payable else Color("#603e38"), Color("#6d8b69") if payable else Color("#a86c61")))
	badge.show()

func _build_hover_card() -> void:
	_hover_timer = Timer.new()
	_hover_timer.one_shot = true
	_hover_timer.wait_time = 2.0
	_hover_timer.timeout.connect(_show_hover_card)
	add_child(_hover_timer)
	_hover_card = _panel(Rect2(0, 0, 329, 173), HudSkin.CARD)
	_hover_card.hide()
	_hover_title = _label(_hover_card, "", Rect2(32, 14, 270, 31), 25, BONE)
	_hover_stats = _label(_hover_card, "", Rect2(32, 46, 270, 23), 17, MINT)
	_hover_detail = _label(_hover_card, "", Rect2(32, 72, 270, 77), 17)
	_hover_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hover_detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP

func _hint(button: Button, title: String, stats: String, detail: String) -> void:
	button.accessibility_name = title
	button.accessibility_description = detail
	_skill_hints[button] = {"title": title, "stats": stats, "detail": detail}

func _arm_hover_card(button: Button) -> void:
	if _busy or not _skill_hints.has(button):
		return
	_hovered = button
	_hover_timer.start()

func _hide_hover_card() -> void:
	_hover_timer.stop()
	_hover_card.hide()
	_hovered = null

func _show_hover_card() -> void:
	if not is_instance_valid(_hovered) or not _skill_hints.has(_hovered):
		return
	var hint := _skill_hints[_hovered]
	_hover_title.text = hint["title"]
	_hover_stats.text = hint["stats"]
	_hover_detail.text = hint["detail"]
	var bounds := _hovered.get_rect()
	_hover_card.position = Vector2(clampf(bounds.get_center().x - _hover_card.size.x * 0.5, 18, 933),
		ENERGY_RAIL_Y - _hover_card.size.y - 7)
	_hover_card.show()

func _card_button(parent: Control, node_name: String, caption: String, callback: Callable) -> Button:
	var button := _button(parent, node_name, caption, Rect2(), callback)
	button.custom_minimum_size = Vector2(310, 54)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return button

func _bar(parent: Control, amount: int, ink: Color, mirrored := false) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = amount
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN if mirrored else ProgressBar.FILL_BEGIN_TO_END
	bar.position = Vector2(33, 15)
	bar.size = Vector2(424, 17)
	bar.add_theme_stylebox_override("background", HudSkin.enamel(Color("#111a17"), Color("#778b78")))
	var fill := HudSkin.enamel(ink, ink.darkened(0.3))
	fill.set_border_width(SIDE_TOP, 0)
	fill.set_border_width(SIDE_BOTTOM, 4)
	bar.add_theme_stylebox_override("fill", fill)
	parent.add_child(bar)
	return bar


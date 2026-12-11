extends Control

const Catalog = preload("res://content/field_catalog.gd")
const Profile = preload("res://save/field_profile.gd")
const FieldBattle = preload("res://battle/field_battle.gd")
const HabitatView = preload("res://art/habitat_view.gd")
const WetlandLab = preload("res://app/wetland_lab.tscn")
const UiSounds = preload("res://app/ui_audio.gd")
const HomeMenu := preload("res://app/home_menu.gd")
const WetlandSave := preload("res://save/wetland_save.gd")
const WetlandTrial := preload("res://app/wetland_trial_view.gd")
const Trials := preload("res://battle/wetland_trial.gd")
const Hardware := preload("res://app/habitat_ui.gd")
const Type := preload("res://app/ui_typography.gd")
const TrialLock := preload("res://app/trial_lock.gd")
const TRIAL_BACKDROP := preload("res://assets/environments/lab/isolation_well/background_cel.png")
const INK := Color("#e9edde")
const MUTED := Color("#a7b7a7")
const AMBER := Color("#f2b873")
const MOSS := Color("#192b27")

var profile := Profile.new()
var save_directory := "user://"
var active_lab: Control
var quit_dialog: ConfirmationDialog
var quitting := false
var page: Control
var column: VBoxContainer
var toast := ""
var selected := "grasp"
var current_stage := "forest"
var battle: FieldBattle
var combat_equipped: Dictionary = {}
var busy := false
var module_review := false

@onready var _audio: UiSounds = get_node("/root/UiAudio")

func _ready() -> void:
	theme = _field_theme()
	var arguments := OS.get_cmdline_user_args()
	module_review = OS.has_feature("wetland_module_review") or ("--wetland-review" in arguments and "--review-modules" in arguments)
	if module_review:
		_mount_lab(WetlandLab.instantiate())
	else:
		get_tree().auto_accept_quit = false
		profile.load_profile()
		show_title()

func show_title(select_save := false) -> void:
	_clear_page()
	_audio.start_music()
	var home := HomeMenu.new()
	home.save_directory = save_directory
	home.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home.slot_chosen.connect(_open_slot)
	home.quit_requested.connect(_ask_to_quit)
	page = home
	add_child(home)
	if select_save:
		home.show_saves()

func _open_slot(slot: int) -> void:
	var path := WetlandSave.slot_path(save_directory, slot)
	var stored := WetlandSave.slot_config(save_directory, slot)
	var home := page as HomeMenu
	if stored == null and WetlandSave.has_files(path):
		home.show_error("该存档无法读取。")
		return
	var lab := WetlandLab.instantiate()
	lab.profile_path = path
	if not WetlandSave.has_files(path):
		var created := WetlandSave.write(path, stored) if stored != null else WetlandSave.write_loadout(path, lab.DEFAULT_LOADOUT)
		if not created:
			lab.free()
			home.show_error("无法写入存档。")
			return
	_mount_lab(lab)

func _mount_lab(lab: Control) -> void:
	_clear_page()
	_audio.start_music()
	active_lab = lab
	page = lab
	lab.leave_requested.connect(get_tree().quit if module_review else show_title.bind(true))
	lab.trial_requested.connect(_show_wetland_trials)
	add_child(lab)

func _show_wetland_trials(loadout: Dictionary, workbench: String, testing: bool) -> void:
	_reset_page()
	page.name = "TrialSelection"
	var backdrop := TextureRect.new()
	backdrop.texture = TRIAL_BACKDROP
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.modulate = Color("#607b94")
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.move_child(backdrop, 1)
	var margins := column.get_parent() as MarginContainer
	margins.add_theme_constant_override("margin_top", 56)
	margins.add_theme_constant_override("margin_left", 72)
	margins.add_theme_constant_override("margin_right", 72)
	var title_plate := PanelContainer.new()
	title_plate.add_theme_stylebox_override("panel", Hardware.plate())
	column.add_child(title_plate)
	var header := _row()
	title_plate.add_child(header)
	var title := _label("选择试炼", 32, Hardware.LIGHT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var back := _button("返回实验室", _return_from_trial.bind(workbench, loadout, testing))
	back.name = "BackToLab"
	back.custom_minimum_size = Vector2(161, 42)
	Hardware.key(back)
	header.add_child(back)
	if WetlandSave.fitted_torso(WetlandSave.load_config(workbench)) == WetlandSave.Adaptation.TIGER:
		var note := _label("试炼使用犬型演示 · 返回后保留实验室配装", 16, Hardware.LIGHT)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(note)
	column.add_child(_space(20))
	var cards := _row()
	cards.add_theme_constant_override("separation", 17)
	column.add_child(cards)
	var stored: ConfigFile = null if testing else WetlandSave.load_config(workbench)
	var dry_done := WetlandSave.trial_completed(stored, Trials.DRY_RIVERBED)
	var snow_done := WetlandSave.trial_completed(stored, Trials.SNOW_FOREST_TRAIL)
	var reed_done := WetlandSave.trial_completed(stored, Trials.REED_SHOAL)
	var dry := _trial_card(cards, "DryRiverbed", "枯河床", "斑鬣狗",
		WetlandTrial.DRY_ARENA, "已记录斑鬣狗" if dry_done else "可进入",
		_open_wetland_trial.bind(loadout, workbench, testing, Trials.DRY_RIVERBED))
	var snow_available := dry_done or testing
	var snow_text := "枯河床首胜后开放"
	if snow_available:
		snow_text = "已记录灰狼" if snow_done else ("测试开放" if testing else "可进入")
	var snow_action := _open_wetland_trial.bind(loadout, workbench, testing, Trials.SNOW_FOREST_TRAIL)
	_trial_card(cards, "SnowForestTrail", "雪林兽径", "灰狼", WetlandTrial.SNOW_ARENA, snow_text,
		snow_action if snow_available else Callable())
	var reed_available := testing or snow_done or reed_done
	var reed_text := "雪林兽径首胜后开放"
	if reed_available:
		reed_text = "已完成" if reed_done else ("测试开放" if testing else "可进入")
	var reed_action := _open_wetland_trial.bind(loadout, workbench, testing, Trials.REED_SHOAL)
	_trial_card(cards, "ReedShoal", "芦苇浅滩", "孢蚀长喙鹭", WetlandTrial.ARENA, reed_text,
		reed_action if reed_available else Callable())
	dry.grab_focus()

func _trial_card(cards: HBoxContainer, node_name: String, title: String, enemy: String,
		arena: Texture2D, status: String, action: Callable) -> Button:
	var locked := not action.is_valid()
	var shell := PanelContainer.new()
	shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell.add_theme_stylebox_override("panel", Hardware.plate(false, locked))
	cards.add_child(shell)
	var card := VBoxContainer.new()
	card.add_theme_constant_override("separation", 9)
	shell.add_child(card)
	var preview := TextureRect.new()
	preview.texture = arena
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.custom_minimum_size = Vector2(0, 198)
	card.add_child(preview)
	if locked:
		var lock := TrialLock.new()
		preview.add_child(lock)
		lock.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.add_child(_label(title, 27, Hardware.LIGHT))
	card.add_child(_label(enemy, 18, Color("#b4cbd1")))
	var state_label := _label(status, 16, Color("#b8c2cd") if locked else Hardware.MINT)
	state_label.name = "TrialState"
	card.add_child(state_label)
	var enter := _button("暂未开放" if locked else "进入试炼", action)
	enter.name = node_name
	enter.disabled = locked
	enter.custom_minimum_size.y = 50
	Hardware.key(enter)
	card.add_child(enter)
	if not locked:
		enter.focus_entered.connect(func() -> void:
			shell.add_theme_stylebox_override("panel", Hardware.plate(true))
			state_label.text = "▶  " + status
		)
		enter.focus_exited.connect(func() -> void:
			shell.add_theme_stylebox_override("panel", Hardware.plate())
			state_label.text = status
		)
	return enter

func _open_wetland_trial(loadout: Dictionary, workbench: String, testing: bool, trial_id: String) -> void:
	_clear_page()
	var trial := WetlandTrial.new()
	trial.name = "WetlandTrial"
	trial.loadout = loadout
	trial.workbench = workbench
	trial.testing = testing
	trial.trial_id = trial_id
	trial.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	trial.leave_requested.connect(_return_from_trial.bind(workbench, loadout, testing))
	page = trial
	add_child(trial)
	_audio.start_battle_music()

func _return_from_trial(workbench: String, loadout: Dictionary, testing: bool) -> void:
	var lab := WetlandLab.instantiate()
	lab.profile_path = workbench
	if testing:
		lab.equipped = loadout.duplicate()
		lab.torso = WetlandSave.Adaptation.choose_torso(WetlandSave.Adaptation.scores(loadout), WetlandSave.Adaptation.DOG)
	_mount_lab(lab)

func _clear_page() -> void:
	if is_instance_valid(page):
		remove_child(page)
		page.queue_free()
	active_lab = null

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not module_review:
		_ask_to_quit()

func _ask_to_quit() -> void:
	if quitting:
		return
	if is_instance_valid(quit_dialog):
		quit_dialog.popup_centered(Vector2i(448, 160))
		return
	quit_dialog = ConfirmationDialog.new()
	quit_dialog.name = "QuitPrompt"
	quit_dialog.title = "退出游戏"
	quit_dialog.dialog_text = "要保存当前存档并退出游戏吗？"
	quit_dialog.theme = theme
	quit_dialog.add_theme_font_override("title_font", Type.TITLE)
	quit_dialog.ok_button_text = "保存并退出"
	quit_dialog.cancel_button_text = "继续游戏"
	UiSounds.bind_key(quit_dialog.get_ok_button(), true)
	UiSounds.bind_key(quit_dialog.get_cancel_button())
	quit_dialog.confirmed.connect(_save_and_quit)
	add_child(quit_dialog)
	quit_dialog.popup_centered(Vector2i(448, 160))

func _save_and_quit() -> void:
	if (is_instance_valid(active_lab) and not active_lab.checkpoint()) or not _audio.save_settings():
		var notice := AcceptDialog.new()
		notice.title = "保存未完成"
		notice.dialog_text = "无法保存当前存档或音量设置，请重试。"
		notice.theme = theme
		notice.add_theme_font_override("title_font", Type.TITLE)
		notice.confirmed.connect(notice.queue_free)
		notice.canceled.connect(notice.queue_free)
		add_child(notice)
		notice.popup_centered(Vector2i(448, 148))
		return
	quitting = true
	_audio.stop_music()
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()


func show_workshop() -> void:
	_shell("实验室", [["地图", show_map], ["图鉴", show_guide]])
	var body := _row()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	var left := _card(body, true)
	left.add_child(_label("犬形模拟体", 25))
	var view := _art(profile.state["equipped"], "lab")
	view.custom_minimum_size = Vector2(355, 250)
	left.add_child(_art_frame(view))
	for slot: String in Catalog.SLOTS:
		var id: String = profile.state["equipped"][slot]
		var row := _row()
		left.add_child(row)
		var caption := _label("%s  /  %s" % [Catalog.SLOTS[slot], "原始部位" if id == "" else Catalog.ability_name(id)], 17)
		caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(caption)
		var clear := _button("卸下", _equip.bind("", slot))
		clear.disabled = id == ""
		row.add_child(clear)

	var right := _card(body, true)
	right.custom_minimum_size.x = 509
	right.add_child(_label("选择部件", 23))
	var choices := GridContainer.new()
	choices.columns = 3
	choices.add_theme_constant_override("h_separation", 8)
	choices.add_theme_constant_override("v_separation", 8)
	right.add_child(choices)
	for id: String in Catalog.MODULES:
		var owned := profile.is_unlocked(id)
		var choice := _button(Catalog.ability_name(id) + ("" if owned else "  ·  锁定"), _preview.bind(id), id == selected)
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choices.add_child(choice)
	var module: Dictionary = Catalog.MODULES[selected]
	var slot: String = module["slot"]
	var terrain: String = module["terrain"]
	right.add_child(_space(6))
	right.add_child(_label("%s  /  %s" % [module["species"], Catalog.SLOTS[slot]], 21, AMBER))
	right.add_child(_label(module["fact"], 18, INK, true))
	right.add_child(_label("模拟能力   " + module["effect"], 17, MUTED, true))
	if terrain != "":
		right.add_child(_label("适用场地   " + terrain, 16, AMBER))
	var equipped: bool = profile.state["equipped"][slot] == selected
	var action := _button("已装配" if equipped else "确认装配", _equip.bind(selected, slot), true)
	var locked := not profile.is_unlocked(selected)
	action.disabled = locked or equipped
	right.add_child(_label(module["unlock"], 16, MUTED) if locked else _space(7))
	right.add_child(action)
	_status(column)

func _preview(id: String) -> void:
	selected = id
	show_workshop()
	if profile.is_unlocked(id):
		var view := page.find_child("HabitatView", true, false) as HabitatView
		var proposed: Dictionary = profile.state["equipped"].duplicate()
		proposed[Catalog.MODULES[id]["slot"]] = id
		view.loadout = proposed
		view.queue_redraw()

func _equip(id: String, slot: String) -> void:
	if profile.equip(id, slot):
		toast = "已保存装配。"
	else:
		toast = "未能保存当前装配。"
	show_workshop()

func show_map() -> void:
	_shell("栖息地地图", [["实验室", show_workshop], ["图鉴", show_guide]])
	var body := _row()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	for id: String in Catalog.STAGES:
		var data: Dictionary = Catalog.STAGES[id]
		var open := profile.stage_open(id)
		var finished: bool = id in profile.state["completed"]
		var card := _card(body, true)
		card.add_child(_label(data["name"], 28, AMBER if open else MUTED))
		var view := _art({}, id)
		view.show_player = false
		view.custom_minimum_size = Vector2(410, 210)
		var vista := _art_frame(view)
		vista.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.add_child(vista)
		card.add_child(_label("场地  " + " / ".join(data["tags"]), 17, AMBER))
		card.add_child(_label(data["note"], 17, MUTED, true))
		if id == "forest":
			var actions := _row()
			card.add_child(actions)
			for observation: String in ["leaf", "grip"]:
				var observed: bool = observation in profile.state["unlocked"]
				var species: String = Catalog.MODULES[observation]["species"]
				var action := _button(("已观察 " if observed else "观察 ") + species, _observe.bind(observation))
				action.disabled = observed
				action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				actions.add_child(action)
		else:
			card.add_child(_label("已开放" if open else "完成林下落叶后开放", 16, MUTED))
		var play := _button("重访 " + data["name"] if finished else "出战 " + data["name"], _start_battle.bind(id), true)
		play.disabled = not open
		card.add_child(play)
	_status(column)

func _observe(id: String) -> void:
	var module: Dictionary = Catalog.MODULES[id]
	toast = "已记录%s并解锁%s。" % [module["species"], module["name"]] if profile.observe(id) else "观察记录保存失败。"
	show_map()

func _start_battle(id: String) -> void:
	if not profile.stage_open(id) or not profile.state["pending"].is_empty():
		return
	current_stage = id
	combat_equipped = profile.state["equipped"].duplicate()
	battle = FieldBattle.new(id, combat_equipped, randi())
	busy = false
	show_battle()

func show_battle() -> void:
	_shell(Catalog.STAGES[current_stage]["name"], [["撤回地图", _confirm_retreat]])
	var hp_row := _row()
	column.add_child(hp_row)
	_hp(hp_row, "犬形模拟体", battle.hp, 100, player_status())
	_hp(hp_row, Catalog.STAGES[current_stage]["enemy"], battle.enemy_hp, battle.enemy_max,
		"护盾 %d" % battle.enemy_shield if battle.enemy_shield > 0 else "")
	var art := _art(combat_equipped, current_stage, true)
	art.custom_minimum_size.y = 245
	art.player_alive = battle.hp > 0
	art.enemy_alive = battle.enemy_hp > 0
	var vista := _art_frame(art)
	vista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(vista)
	var intents := _row()
	column.add_child(intents)
	var info := _label("第 %d 回合   能量 %d / %d" % [battle.round_number, battle.energy, battle.ENERGY_MAX], 19, AMBER)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intents.add_child(info)
	var predicts: String = "护盾 %d" % battle.intent["guard"] if battle.intent.has("guard") else "%d 伤害" % battle.intent["damage"]
	if battle.intent.has("slow"):
		predicts += "，命中附加迟滞"
	intents.add_child(_label("对手预告   %s  /  %s" % [battle.intent["name"], predicts], 17))
	var actions := _row()
	column.add_child(actions)
	actions.add_child(_skill_button("probe", -1))
	for index in range(2):
		if index < battle.hand.size():
			actions.add_child(_skill_button(battle.hand[index], index))
		else:
			var blank := _button("空技能格", Callable())
			blank.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			blank.disabled = true
			actions.add_child(blank)
	var refresh := _button("刷新   3 能量", _refresh)
	refresh.disabled = busy or not battle.can_refresh()
	actions.add_child(refresh)
	var log_text := "　".join(battle.log_lines.slice(0, 2))
	column.add_child(_label("选择一个技能。本场配置由出战时的装备决定。" if log_text == "" else log_text, 16, MUTED, true))

func _skill_button(id: String, index: int) -> Button:
	var cost := battle.action_cost(id)
	var button := _button("%s\n%d 能量" % [Catalog.ability_name(id), cost], _act.bind(index), index < 0)
	button.custom_minimum_size.y = 66
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.disabled = busy or cost > battle.energy
	match id:
		"probe": button.tooltip_text = "造成 8 点伤害。"
		"brace": button.tooltip_text = "获得 6 点护盾。"
		_: button.tooltip_text = Catalog.MODULES[id]["effect"]
	return button

func player_status() -> String:
	var statuses: PackedStringArray = []
	if battle.concealed_round > 0:
		statuses.append("隐蔽")
	if battle.slow_round == battle.round_number:
		statuses.append("迟滞")
	if battle.player_shield > 0:
		statuses.append("护盾 %d" % battle.player_shield)
	return " / ".join(statuses)

func _refresh() -> void:
	if not busy and battle.refresh():
		show_battle()

func _act(slot: int) -> void:
	if busy or not battle.act(slot):
		return
	busy = true
	if battle.outcome == "win":
		_record_victory()
	elif battle.outcome == "lose":
		show_loss()
	else:
		await get_tree().process_frame
		busy = false
		show_battle()

func _record_victory() -> void:
	if profile.record_win(current_stage, battle.used):
		show_win()
	else:
		_shell("胜利", [])
		column.add_child(_label("结算记录暂未保存。", 22))
		column.add_child(_button("重试保存", _record_victory, true))

func _confirm_retreat() -> void:
	if busy:
		return
	var check := ConfirmationDialog.new()
	check.title = "结束本次挑战"
	check.dialog_text = "本场战斗将中止。"
	check.ok_button_text = "返回地图"
	add_child(check)
	check.confirmed.connect(show_map)
	check.confirmed.connect(check.queue_free)
	check.canceled.connect(check.queue_free)
	check.popup_centered(Vector2i(404, 160))

func show_win() -> void:
	_shell("探索完成", [])
	var result: Dictionary = profile.state["pending"]
	var stage_id: String = result["stage"]
	var first: bool = stage_id not in profile.state["completed"]
	var card := _card(column)
	card.add_child(_label(Catalog.STAGES[stage_id]["name"] + "  /  胜利", 27, AMBER))
	if first and stage_id == "forest":
		var reward := "首次探索完成，雪林边缘现已开放。"
		if not profile.unlock_for_testing:
			reward = "首次探索奖励   雪鞋宽足、季节毛色，并开放雪林边缘。"
		card.add_child(_label(reward, 19, INK, true))
	elif first:
		card.add_child(_label("获得雪林观察记录。两处栖息地已全部完成。", 19, INK, true))
	else:
		card.add_child(_label("本次行动已记录，可在图鉴回看。", 19, INK, true))
	var evidence: Array = result["used"]
	if evidence.is_empty():
		card.add_child(_label(Catalog.STAGES[stage_id]["note"], 17, MUTED, true))
	else:
		for id: String in evidence:
			var module: Dictionary = Catalog.MODULES[id]
			card.add_child(_label("%s   %s" % [module["species"], module["fact"]], 17, MUTED, true))
	var controls := _row()
	column.add_child(controls)
	controls.add_child(_button("领取并返回地图" if first else "记录并返回地图", _claim.bind(false), true))
	controls.add_child(_button("领取并查看图鉴" if first else "记录并查看图鉴", _claim.bind(true)))
	_status(column)

func _claim(go_to_guide: bool) -> void:
	if not profile.claim_win():
		toast = "写入进度失败，可以再试一次。"
		show_win()
		return
	if go_to_guide:
		show_guide()
	else:
		show_map()

func show_loss() -> void:
	_shell("挑战结束", [])
	var card := _card(column)
	card.add_child(_label("调整配置后再试一次", 28, AMBER))
	var explanation := "本次战斗达到 12 回合。建议更早用场地能力创造出手机会。"
	if battle.hp <= 0:
		explanation = "生命耗尽。先看对手的行动预告，在重击前用护盾或隐蔽化解伤害。"
	card.add_child(_label(explanation, 20, INK, true))
	var controls := _row()
	column.add_child(controls)
	controls.add_child(_button("再次挑战", _start_battle.bind(current_stage), true))
	controls.add_child(_button("返回实验室", show_workshop))
	controls.add_child(_button("返回地图", show_map))

func show_guide() -> void:
	_shell("适应者图鉴", [["实验室", show_workshop], ["地图", show_map]])
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)
	for id: String in Catalog.MODULES:
		var info: Dictionary = Catalog.MODULES[id]
		var known := profile.is_unlocked(id)
		var card := _card(grid, true)
		var title := "%s  /  %s" % [info["species"], info["name"]]
		if id in profile.state["last_observations"]:
			title += "  ·  上次使用"
		card.add_child(_label(title, 21, AMBER if known else MUTED))
		card.add_child(_label(info["fact"] if known else info["unlock"], 17, INK, true))
		if known:
			card.add_child(_label("模拟效果   " + info["effect"], 16, MUTED, true))
			var link := _button("查阅出处", _open_source.bind(info["source"]))
			link.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			card.add_child(link)

func _open_source(url: String) -> void:
	OS.shell_open(url)

func _shell(title: String, commands: Array) -> void:
	_reset_page()
	var header := _row()
	column.add_child(header)
	var name_label := _label(title, 37)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(name_label)
	for command: Array in commands:
		header.add_child(_button(command[0], command[1]))
	header.add_child(_button("主菜单", show_title))
	column.add_child(_space(3))

func _reset_page() -> void:
	_clear_page()
	page = Control.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(page)
	var backdrop := ColorRect.new()
	backdrop.color = Color("#10201b")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(backdrop)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 48 if side in ["left", "right"] else 26)
	page.add_child(margin)
	column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 11)
	margin.add_child(column)

func _status(container: Control) -> void:
	if not toast.is_empty():
		container.add_child(_label(toast, 16, AMBER, true))
		toast = ""

func _art(equipped: Dictionary, biome := "forest", opponent := false) -> HabitatView:
	var view := HabitatView.new()
	view.name = "HabitatView"
	view.habitat = biome
	view.loadout = equipped
	view.show_opponent = opponent
	return view

func _art_frame(view: HabitatView) -> MarginContainer:
	var frame := MarginContainer.new()
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(view)
	return frame

func _hp(parent: HBoxContainer, label: String, value: int, maximum: int, status: String) -> void:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(box)
	var detail := "   " + status if status != "" else ""
	box.add_child(_label("%s  %d / %d%s" % [label, value, maximum, detail], 17))
	var bar := ProgressBar.new()
	bar.custom_minimum_size.y = 9
	bar.max_value = maximum
	bar.value = value
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _style(Color("#33423b"), Color("#33423b"), 0, 4))
	bar.add_theme_stylebox_override("fill", _style(Color("#82ae86"), Color("#82ae86"), 0, 4))
	box.add_child(bar)

func _button(caption: String, callback: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.add_theme_font_override("font", Type.TITLE)
	button.custom_minimum_size = Vector2(0, 43)
	if primary:
		button.add_theme_stylebox_override("normal", _style(Color("#e5ab69"), Color("#ffca8b")))
		button.add_theme_stylebox_override("hover", _style(Color("#f7c383"), Color("#ffe0aa")))
		button.add_theme_stylebox_override("pressed", _style(Color("#d39a5a"), Color("#ffe0aa")))
		for color in ["font_color", "font_pressed_color", "font_hover_color", "font_focus_color"]:
			button.add_theme_color_override(color, Color("#24291f"))
	UiSounds.bind_key(button, primary)
	if callback.is_valid():
		button.pressed.connect(callback)
	return button

func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	return row

func _card(parent: Control, expand := false) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(MOSS, Color("#365047"), 16, 12))
	if expand:
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 9)
	panel.add_child(contents)
	return contents

func _label(caption: String, font_size: int, color := INK, wrap := false) -> Label:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_override("font", Type.TITLE if font_size >= 25 else Type.BODY)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _space(height: int) -> Control:
	var spacer := Control.new()
	spacer.custom_minimum_size.y = height
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return spacer

func _field_theme() -> Theme:
	var field_theme := Theme.new()
	field_theme.default_font = Type.BODY
	field_theme.default_font_size = 18
	field_theme.set_color("font_color", "Button", INK)
	field_theme.set_color("font_disabled_color", "Button", Color("#9aaca0"))
	field_theme.set_stylebox("normal", "Button", _style(Color("#263b34"), Color("#456358")))
	field_theme.set_stylebox("hover", "Button", _style(Color("#355248"), Color("#759788")))
	field_theme.set_stylebox("pressed", "Button", _style(Color("#1d322b"), Color("#759788")))
	field_theme.set_stylebox("disabled", "Button", _style(Color("#24322c"), Color("#394740")))
	var focus := _style(Color.TRANSPARENT, AMBER)
	focus.draw_center = false
	field_theme.set_stylebox("focus", "Button", focus)
	return field_theme

func _style(color: Color, edge: Color, padding := 10, radius := 8) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = padding
	box.content_margin_right = padding
	box.content_margin_top = padding * 0.75
	box.content_margin_bottom = padding * 0.75
	return box

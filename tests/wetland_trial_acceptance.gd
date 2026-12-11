extends SceneTree

const Main := preload("res://app/main.tscn")
const Saves := preload("res://save/wetland_save.gd")
const Rules := preload("res://battle/wetland_trial.gd")
const Adaptation := preload("res://content/habitat_adaptation.gd")
const Catalog := preload("res://content/wetland_codex_catalog.gd")
const Type := preload("res://app/ui_typography.gd")
const Evidence := "res://build/creature-review/"

var _app
var _failed := false
var _font_evidence := false
var _genes_evidence := false
var _capture_enabled := true
var _tiger_evidence := false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	Engine.time_scale = 5.0
	var directory := "user://trial_acceptance_%d" % Time.get_ticks_usec()
	var reload_run := ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--reload-run="):
			reload_run = argument.trim_prefix("--reload-run=")
		if argument == "--font-evidence":
			_font_evidence = true
		if argument == "--genes-evidence":
			_genes_evidence = true
		if argument == "--battle-regression":
			_capture_enabled = false
		if argument == "--tiger-evidence":
			_tiger_evidence = true
	if not reload_run.is_empty():
		if not reload_run.is_valid_identifier() or not reload_run.begins_with("trial_acceptance_"):
			quit(1)
			return
		directory = "user://".path_join(reload_run)
	_check(DirAccess.make_dir_recursive_absolute(directory) == OK, "create a separate test save directory")
	_app = Main.instantiate()
	_app.save_directory = directory
	root.add_child(_app)
	await _settle()
	if _app.module_review:
		await _review_reed_shoal()
	elif not reload_run.is_empty():
		await _reload_adaptation(directory)
	else:
		await _campaign(directory)
	root.get_node("UiAudio").stop_music()
	_app.queue_free()
	await _settle()
	quit(1 if _failed else 0)

func _campaign(directory: String) -> void:
	if _font_evidence:
		await _font_intro()
	await _click("START_GAME")
	await _click("Slot_1")
	_check(not _app.active_lab._is_available(Adaptation.FOREST_CLAWS)
		and not _app.active_lab._is_available(Adaptation.TIGER_COAT)
		and not _app.active_lab._is_available(Adaptation.COUGAR_LEGS), "new slot has no forest rewards")
	await _check_gene_filters()
	await _select_gene("mammals", "fore", Adaptation.FOREST_CLAWS)
	_check(_button("EquipGene").disabled and _app.active_lab.genes_view.forecast_state.text == "未解锁", "locked codex state is readable and disabled")
	await _capture("ui6-codex-locked")
	await _click("Back")
	await _click("Trial")
	_check(_app.page.name == &"TrialSelection", "lab TRIAL opens selection")
	_check(_button("SnowForestTrail").disabled and _button("ReedShoal").disabled, "new slot follows trial order")
	_check(root.gui_get_focus_owner() == _button("DryRiverbed"), "available card starts selected")
	await _capture("ui6-selection-locked")
	await _click("DryRiverbed")
	_check_briefing("枯河床", "斑鬣狗会架盾")
	var trial = _app.page
	_check(trial.trial_id == Rules.DRY_RIVERBED and trial.state.enemy_hp == 50, "dry riverbed starts with the hyena")
	await _click("BeginTrial")
	var cycle := ["A02", "bite", "A19"]
	for round_index in Rules.ROUND_LIMIT:
		_check(str(trial.state.intent["id"]) == cycle[round_index % cycle.size()], "hyena intents cycle in the forecast")
		var guard_index: int = trial.state.hand.find("A02")
		if guard_index < 0:
			guard_index = trial.state.hand.find("brace")
		_check(guard_index >= 0, "there is a defensive button in the hand")
		await _take_turn(trial, trial.state.basic_actions.size() + guard_index)
		if round_index == 0:
			_check(trial.state.enemy_shield == 12, "hyena enters the next round with 12 shield")
		_check(trial._opponent.position.is_equal_approx(trial.ENEMY_HOME), "hyena returns to its starting position")
	_check(not trial.state.won and trial.state.round_number == Rules.ROUND_LIMIT, "defending all match produces a timeout defeat")
	var path := Saves.slot_path(directory, 1)
	var before_retry := Saves.load_config(path)
	_check(not Saves.trial_completed(before_retry, Rules.DRY_RIVERBED), "defeat leaves the completion record empty")
	_check(Saves.trial_observations(before_retry, Rules.DRY_RIVERBED).is_empty(), "defeat leaves observations empty")
	await _capture("dry-riverbed-defeat")
	await _click("RetryTrial")
	_check(trial.state.hp == 72 and trial.state.enemy_hp == 50 and trial.state.round_number == 1
		and trial.state.energy == 3 and trial.state.enemy_shield == 0 and trial.state.shield == 0,
		"Retry resets both sides and the round counter")
	for round_index in Rules.ROUND_LIMIT:
		var was_shielded: bool = trial.state.enemy_shield > 0
		var enemy_hp: int = trial.state.enemy_hp
		await _take_turn(trial, 1)
		if was_shielded:
			_check(trial.state.enemy_hp == enemy_hp and trial.state.enemy_shield == 0,
				"first scratch consumes the one-hit shell shield")
		if trial.state.won:
			break
	_check(trial.state.won, "starter build wins with scratch after retry")
	var victory_round: int = trial.state.round_number
	var stored := Saves.load_config(path)
	var learned := Saves.trial_observations(stored, Rules.DRY_RIVERBED)
	_check(Saves.trial_completed(stored, Rules.DRY_RIVERBED) and learned == PackedStringArray(["A13"]),
		"first win writes exactly one A13 entry and the completion flag")
	_check(not Saves.trial_completed(stored, Rules.REED_SHOAL), "dry riverbed never marks reed shoal complete")
	await _capture("dry-riverbed-first-win")
	await _click("ResultReturn")
	await _click("Back")
	await _click("Slot_1")
	_check(_app.active_lab._is_available(Adaptation.FOREST_CLAWS)
		and not _app.active_lab._is_available(Adaptation.TIGER_COAT), "hyena grants only the forest claws")
	await _click("Genes")
	_check("A13" in _app.active_lab.genes_view.observed_ids, "codex reloads the observation from the reopened slot")
	var codex = _app.active_lab.genes_view
	await _click("Group_mammals")
	await _click("Part_head")
	var scroll := _button("Specimen_A13").get_parent().get_parent() as ScrollContainer
	scroll.ensure_control_visible(_button("Specimen_A13"))
	await _settle()
	await _click("Specimen_A13")
	await _click("AtlasTab")
	_check(codex.record_status.text.begins_with("已观察"), "A13 reader displays the observation badge")
	await _capture("dry-riverbed-observation")
	await _click("Back")
	await _snow_forest(path)
	if not _failed:
		print("PASS campaign: mouse-driven lab entry; A02/bite/A19 cycle; timeout failure; retry; round %d victory; A13 reloaded into codex." % victory_round)

func _snow_forest(path: String) -> void:
	await _click("Trial")
	_check(not _button("SnowForestTrail").disabled and _button("ReedShoal").disabled,
		"hyena victory unlocks snow forest only")
	await _click("SnowForestTrail")
	var trial = _app.page
	_check_briefing("雪林兽径", "灰狼留下护盾")
	await _capture("font-snow-briefing")
	_check(trial.trial_id == Rules.SNOW_FOREST_TRAIL and trial.state.enemy_hp == 62, "wolf starts with 62 HP")
	await _click("BeginTrial")
	var cycle := ["scratch", "A10", "bite"]
	for index in Rules.ROUND_LIMIT:
		_check(str(trial.state.intent["id"]) == cycle[index % cycle.size()], "wolf follows the approved skill rotation")
		var guard_index: int = trial.state.hand.find("A02")
		if guard_index < 0:
			guard_index = trial.state.hand.find("brace")
		var was_kick := index % cycle.size() == 1
		var hp: int = trial.state.hp
		var player_guard: int = 12 if trial.state.hand[guard_index] == "A02" else 6
		if was_kick and index == 1:
			_check("12 伤害 + 4 护盾" in trial._prediction.text, "both kick stats are telegraphed")
			await _capture("snow-forest-kick-forecast")
			await _capture("font-snow-hud")
		await _take_turn(trial, trial.state.basic_actions.size() + guard_index)
		if was_kick:
			_check(trial.state.enemy_shield == 4 and trial.state.hp == hp - (12 - player_guard),
				"the same kick grants wolf shield and resolves against the player shield")
		_check(trial._opponent.position.is_equal_approx(trial.ENEMY_HOME), "wolf returns after acting")
		if trial.state.turn == Rules.Turn.FINISHED:
			break
	_check(not trial.state.won and trial.state.round_number == 12, "defensive run ends in defeat")
	var stored := Saves.load_config(path)
	_check(not Saves.trial_completed(stored, Rules.SNOW_FOREST_TRAIL)
		and Saves.trial_observations(stored, Rules.SNOW_FOREST_TRAIL).is_empty(), "defeat grants no wolf record")
	await _capture("snow-forest-defeat")
	await _click("RetryTrial")
	_check(trial.state.hp == 72 and trial.state.enemy_hp == 62 and trial.state.round_number == 1
		and trial.state.enemy_shield == 0 and trial.state.energy == 3, "wolf retry starts a fresh match")
	for index in Rules.ROUND_LIMIT:
		await _take_turn(trial, 1, _font_evidence and index == 0)
		if trial.state.turn == Rules.Turn.FINISHED:
			break
	_check(trial.state.won and trial.state.round_number == 7, "starter loadout wins with scratch after retry")
	stored = Saves.load_config(path)
	_check(Saves.trial_completed(stored, Rules.SNOW_FOREST_TRAIL)
		and Saves.trial_observations(stored, Rules.SNOW_FOREST_TRAIL) == PackedStringArray(["A14"])
		and not Saves.trial_completed(stored, Rules.REED_SHOAL), "win stores A14 and unlocks the next trial")
	await _capture("snow-forest-first-win")
	await _capture("font-snow-result")
	await _click("ResultReturn")
	_check(is_instance_valid(_app.active_lab), "wolf victory returns to the lab")
	await _click("Back")
	await _click("Slot_1")
	_check(_app.active_lab._is_available(Adaptation.TIGER_COAT)
		and not _app.active_lab._is_available(Adaptation.COUGAR_LEGS), "wolf grants the forest coat")
	await _click("Genes")
	var codex = _app.active_lab.genes_view
	_check("A13" in codex.observed_ids and "A14" in codex.observed_ids, "both records reload")
	await _click("Group_mammals")
	await _click("Part_head")
	var scroll := _button("Specimen_A14").get_parent().get_parent() as ScrollContainer
	scroll.ensure_control_visible(_button("Specimen_A14"))
	await _settle()
	await _click("Specimen_A14")
	await _click("AtlasTab")
	_check(codex.record_status.text.begins_with("已观察"), "wolf codex displays the stored observation")
	await _capture("snow-forest-observation")
	await _capture("font-codex")
	await _click("Back")
	await _click("Trial")
	_check(not _button("SnowForestTrail").disabled and not _button("ReedShoal").disabled, "both entries stay available after reload")
	_button("SnowForestTrail").grab_focus()
	await _settle()
	_check(root.gui_get_focus_owner() == _button("SnowForestTrail"), "snow card supports keyboard selection")
	await _capture("ui6-selection-unlocked")
	await _click("SnowForestTrail")
	_check(_app.page.trial_id == Rules.SNOW_FOREST_TRAIL and _app.page.state.round_number == 1, "completed wolf trial can be entered again")
	await _click("BriefingBack")
	await _click("Trial")
	await _reed_battle(false)
	_check(Saves.trial_completed(Saves.load_config(path), Rules.REED_SHOAL), "normal reed victory saves")
	await _habitat(path)
	if not _failed:
		print("PASS snow forest: sequential unlocks; wolf damage and shield; defeat/retry; round 7 win; A14 reload; normal reed victory saved.")

func _habitat(path: String) -> void:
	var lab = _app.active_lab
	_check(lab._is_available(Adaptation.COUGAR_LEGS), "reed shoal grants cougar legs in the ordinary save")
	await _equip_gene("mammals", "fore", Adaptation.FOREST_CLAWS)
	await _finish_fitting(lab)
	await _equip_gene("mammals", "coat", Adaptation.TIGER_COAT)
	await _finish_fitting(lab)
	await _equip_gene("reptiles", "head", "A08")
	await _finish_fitting(lab)
	_check(lab.torso == Adaptation.DOG and lab.forest_progress.value == 7, "seven points and coat still use canine torso")
	await _capture("adaptation-canine-six")
	await _capture("tiger-native-before")
	if _genes_evidence:
		await _check_displayed_sum([Adaptation.DOG, "A08", Adaptation.FOREST_CLAWS, Adaptation.TIGER_COAT, "B04", "B05"], 7)
	await _equip_gene("mammals", "hind", Adaptation.COUGAR_LEGS, "森林 7→10")
	_check(lab.torso == Adaptation.DOG and Saves.fitted_torso(Saves.load_config(path)) == Adaptation.TIGER,
		"atomic commit is saved before changing the visible specimen")
	for frame in 180:
		if lab.torso == Adaptation.TIGER:
			break
		await process_frame
	_check(lab.torso == Adaptation.TIGER and lab.cycle.stage == lab.cycle.Phase.FITTING
		and not lab.tiger.visible and not lab.rig.visible, "both rigs are masked during closed-hood swap")
	await _capture("adaptation-sealed-swap")
	for frame in 180:
		if lab.cycle.clock >= lab.cycle.LIFT + 0.1:
			break
		await process_frame
	_check(lab.cycle.clock < lab.cycle.OPEN and lab.tiger.visible and lab.tiger.modulate.a > 0.0
		and lab.tiger.modulate.a < 1.0 and not is_instance_valid(lab._roar_wave),
		"native tiger fades in behind the rising hood before the roar")
	await _capture("tiger-native-opening")
	for frame in 180:
		if lab.cycle.clock >= lab.cycle.END and lab.tiger.position.x > lab._tiger_center.x + 4:
			break
		await process_frame
	_check(lab.cycle.clock >= lab.cycle.OPEN and lab.tiger.position.x > lab._tiger_center.x + 4,
		"tiger steps out after the hood is fully open")
	await _capture("adaptation-open-reveal")
	var resting_deck: Vector2 = lab.get_node("Deck").position
	for frame in 120:
		if is_instance_valid(lab._roar_wave) and lab._roar_wave.age >= 0.29:
			break
		await process_frame
	_check(is_instance_valid(lab._roar_wave) and is_instance_valid(lab._roar_player)
		and lab._roar_player.stream.get_length() > 1.0 and lab._roar_player.playing,
		"full-open tiger plays the roar and air wave together")
	_check(lab.get_node("Deck").position.distance_to(resting_deck) > 0.5
		and lab._roar_wave.global_position.distance_to(lab.tiger.roar_origin()) < 1.0,
		"environment shakes and air wave follows the mouth")
	await _capture("tiger-native-roar")
	await _finish_fitting(lab)
	_check(lab.tiger.visible and not lab.rig.visible and lab.forest_progress.value == 9, "whole tiger is visible after the reveal")
	_check_native_tiger(lab)
	_check(lab.get_node("Deck").position.is_equal_approx(resting_deck) and not is_instance_valid(lab._roar_wave),
		"scene and wave are cleaned up after the roar")
	_check(lab._achievement_dialog != null and Saves.forest_achievement_pending(Saves.load_config(path)), "first achievement awaits acknowledgment")
	_check_achievement_placement(lab)
	await _capture("ui6-first-achievement")
	await _click("ClaimForestBadge")
	await _settle()
	_check(lab._achievement_dialog == null and lab.screen_footer.text == "徽章 · 林中霸主", "first achievement records the badge")
	await _capture("ui6-lab-meter")
	await _capture("tiger-native-overview")
	if _genes_evidence:
		await _check_displayed_sum([Adaptation.DOG, "A08", Adaptation.FOREST_CLAWS, Adaptation.TIGER_COAT, Adaptation.COUGAR_LEGS, "B05"], 10)
	await _select_gene("mammals", "coat", "T03")
	_check(lab.genes_view.adaptation_labels["forest"].text == "森林 0"
		and lab.genes_view.adaptation_labels["wetland"].text == "湿地 +2", "native tiger coat displays standalone ratings")
	_check(not lab.genes_view.equip_button.visible and "打散轮廓" in lab.genes_view.skill_effect.text,
		"native tiger coat preserves the scientific explanation")
	await _capture("genes-native-tiger")
	await _click("Back")
	_check(Adaptation.scores(lab.equipped)["wetland"] == 13, "equipping A08 contributes only once")
	await _equip_gene("mammals", "tail", "A21")
	for frame in 180:
		if lab.equipped["tail"] == "A21":
			break
		await process_frame
	var envelope: Rect2 = lab.tiger.transform * lab.tiger.art_bounds()
	_check(not lab.tiger.visible and lab.TIGER_FIT_RECT.grow(0.1).encloses(envelope),
		"large legal fitting remains hidden and within the hood")
	await _finish_fitting(lab)
	_check_native_tiger(lab)
	await _capture("adaptation-large-fitting")
	await _equip_gene("mammals", "coat", "B03")
	await _finish_fitting(lab)
	_check(lab.torso == Adaptation.DOG and lab.rig.visible and lab.forest_progress.value == 8, "removing striped coat returns to dog")
	await _capture("genes-lab-after-removal")
	await _capture("adaptation-returned-canine")
	if _genes_evidence:
		await _check_displayed_sum([Adaptation.DOG, "A08", Adaptation.FOREST_CLAWS, "B03", Adaptation.COUGAR_LEGS, "A21"], 8)
	await _equip_gene("mammals", "coat", Adaptation.TIGER_COAT)
	await _finish_fitting(lab)
	_check(lab.torso == Adaptation.TIGER and lab._achievement_dialog == null
		and not Saves.forest_achievement_pending(Saves.load_config(path)), "re-earning threshold does not award a second achievement")
	await _click("Back")
	_check("5 个已装模块" in _button("Slot_1").accessibility_name, "save summary excludes the structural torso from the five equipment slots")
	await _capture("font-save-filled")
	await _click("Slot_1")
	lab = _app.active_lab
	_check(lab.torso == Adaptation.TIGER and lab.tiger.visible and lab._achievement_dialog == null
		and lab.equipped["tail"] == "A21", "reopened slot restores tiger and mixed equipment silently")
	_check(Adaptation.scores(lab.equipped) == {"forest": 11, "desert": 11, "wetland": 14, "cold": 15, "grassland": 17},
		"ordinary save reload restores the same totals by habitat")
	_check_native_tiger(lab)
	await _capture("genes-lab-reload")
	if _genes_evidence:
		await _check_displayed_sum([Adaptation.DOG, "A08", Adaptation.FOREST_CLAWS, Adaptation.TIGER_COAT, Adaptation.COUGAR_LEGS, "A21"], 11)
	await _click("Trial")
	await _click("DryRiverbed")
	_check(_app.page.trial_id == Rules.DRY_RIVERBED and _app.page._rig.visible,
		"tiger campaign still uses the canine battle rig")
	await _click("BriefingBack")
	_check(_app.active_lab.torso == Adaptation.TIGER and _app.active_lab.tiger.visible,
		"returning from trial restores tiger")
	if not _failed:
		print("PASS adaptation: 7 to 10, whole native tiger, full-open roar, wave and shake, donor scoring, once-only badge, dog fallback and reload. Save: ", path)

func _reload_adaptation(directory: String) -> void:
	var config := Saves.load_config(Saves.slot_path(directory, 1))
	_check(config != null and Saves.fitted_torso(config) == Adaptation.TIGER, "the previous process saved a tiger")
	await _click("START_GAME")
	await _click("Slot_1")
	var lab = _app.active_lab
	_check(lab.tiger.visible and lab.torso == Adaptation.TIGER and lab.forest_progress.value == 9
		and lab.equipped["head"] == "A08" and lab.equipped["tail"] == "A21"
		and lab._achievement_dialog == null and lab.screen_footer.text == "徽章 · 林中霸主",
		"fresh process restores the native tiger and donors without repeating its badge")
	_check_native_tiger(lab)
	await _capture("tiger-native-reload")
	_check(lab._adaptation_labels["wetland"].text == "湿地 14"
		and lab._adaptation_labels["desert"].text == "荒漠 11"
		and lab._adaptation_labels["cold"].text == "寒地 15", "fresh process restores all displayed adaptation categories")
	await _capture("genes-lab-process-reload")
	if _genes_evidence:
		await _check_displayed_sum([Adaptation.DOG, "A08", Adaptation.FOREST_CLAWS, Adaptation.TIGER_COAT, Adaptation.COUGAR_LEGS, "A21"], 11)
	for stage: String in [Rules.DRY_RIVERBED, Rules.SNOW_FOREST_TRAIL, Rules.REED_SHOAL]:
		_check(Saves.trial_completed(config, stage), "previous victory remains saved: " + stage)
	await _capture("ui6-claimed-reload")
	await _select_gene("mammals", "fore", Adaptation.FOREST_CLAWS)
	_check(_app.active_lab.genes_view.forecast_state.text == "森林已达标 · 虎型", "codex displays attained tiger")
	await _capture("ui6-codex-attained")
	await _click("Back")
	var pending := Saves.load_config(Saves.slot_path(directory, 1))
	pending.set_value(Saves.ACHIEVEMENTS, Adaptation.FOREST_ACHIEVEMENT, "pending")
	_check(Saves.write(Saves.slot_path(directory, 3), pending), "set up isolated interrupted-achievement slot")
	await _click("Back")
	await _click("Slot_3")
	lab = _app.active_lab
	_check(lab.tiger.visible and is_instance_valid(lab._achievement_dialog), "pending badge reappears with a visible tiger")
	_check_achievement_placement(lab)
	await _capture("ui6-pending-reload")
	await _click("ClaimForestBadge")
	await _click("Back")
	await _click("Slot_3")
	_check(_app.active_lab._achievement_dialog == null, "confirmed reload does not show the badge again")
	await _click("Trial")
	await _capture("ui6-selection-reload")
	if not _failed:
		print("PASS fresh process: full native tiger, eleven points, mixed donor genes, badge and all three trial records persisted.")

func _check_native_tiger(lab) -> void:
	var bounds: Rect2 = lab.tiger.transform * lab.tiger.art_bounds()
	_check(bounds.size.x > 510 and bounds.size.y > 275 and lab.TIGER_FIT_RECT.encloses(bounds),
		"tiger uses an independent full-size frame within the deck")
	var files := PackedStringArray()
	for sprite: Sprite2D in lab.tiger.find_children("*", "Sprite2D", true, false):
		files.append(sprite.texture.resource_path.get_file())
	for file: String in ["head_upper.png", "head_lower.png", "torso.png", "fore.png", "hind.png", "native_coat.png", "tail.png"]:
		_check(file in files, "native tiger uses " + file)
	for file: String in ["A08_upper.png", "tiger_forest_claws.png", "tiger_tiger_coat.png", "tiger_cougar_legs.png", "A21.png"]:
		_check(file not in files, "tiger phenotype excludes donor visuals: " + file)

func _check_achievement_placement(lab) -> void:
	var plate := lab._achievement_dialog.get_node("AchievementPlate") as Panel
	var animal: Rect2 = lab.tiger.global_transform * lab.tiger.art_bounds()
	_check(not plate.get_global_rect().intersects(animal) and lab.codex_button.disabled and lab.trial_button.disabled,
		"achievement card stays off the tiger while it captures control")

func _equip_gene(group: String, part: String, id: String, forecast := "") -> void:
	await _select_gene(group, part, id)
	if not forecast.is_empty():
		_check(forecast in _app.active_lab.genes_view.skill_hint.text, "correct forecast in the codex")
		_check(_app.active_lab.genes_view.forecast_state.text == "预计达标 · 虎型", "codex renders target status")
		await _capture("ui6-codex-forecast")
		var codex = _app.active_lab.genes_view
		_check(codex.adaptation_labels["forest"].text == "森林 +3"
			and codex.adaptation_labels["desert"].text == "荒漠 +2"
			and codex.adaptation_labels["wetland"].text == "湿地 +2"
			and codex.adaptation_labels["cold"].text == "寒地 +3"
			and codex.skill_name.text == "基础蹬腿", "separate F03 skill and all four adaptation attributes")
		await _capture("genes-f03-forecast")
	await _click("EquipGene")

func _check_gene_filters() -> void:
	await _click("Genes")
	var codex = _app.active_lab.genes_view
	_check(codex.showing_skills and _button("Part_all").button_pressed and _button("Group_all").button_pressed,
		"new reader starts on skills with both filters set to all")
	for key: String in codex.part_tabs:
		var button: Button = codex.part_tabs[key]
		_check(button.text.is_empty() and not button.accessibility_name.is_empty()
			and button.tooltip_text == button.accessibility_name, "icon-only part filter with accessible name")
	await _click("Group_bivalves")
	await _click("Part_head")
	_check(codex.cards.is_empty() and codex.selected_id.is_empty() and not codex.skills_view.visible,
		"empty intersection clears old selection and hides its equip button")
	await _capture("genes-empty-filters")
	await _click("ResetFilters")
	_check(_button("Part_all").button_pressed and _button("Group_all").button_pressed,
		"clearing restores both all filters")
	await _click("Part_hind")
	await _click("Group_birds")
	_check(codex.cards.keys() == ["A01", "A03"], "bird hind-limb intersection")
	await _click("AtlasTab")
	_check(codex.photo.texture != null and codex.credit.text != ""
		and codex.adaptation_strip.visible, "real photo, credit and persistent attributes")
	await _capture("genes-bird-photo")
	await _click("Group_mammals")
	await _click("Part_torso")
	_check(codex.cards.size() == 2 and codex.selected_id == "dog_torso", "selection resets to a valid torso")
	await _click("SkillsTab")
	_check(not codex.equip_button.visible and codex.adaptation_labels["forest"].text == "森林 0",
		"structural torso is read-only with explicit score")
	await _capture("genes-structural-torso")
	await _click("AtlasTab")
	await _click("Back")
	await _click("Genes")
	_check(_app.active_lab.genes_view.showing_skills, "re-entering after browsing a photo starts on skills")
	await _click("Back")
	if not _failed:
		print("PASS gene filters: icon names, default skills, both dimensions, empty reset, real photos and structural torso.")

func _select_gene(group: String, part: String, id: String) -> void:
	await _click("Genes")
	await _click("Group_" + group)
	await _click("Part_" + part)
	var entry := _button("Specimen_" + id)
	(entry.get_parent().get_parent() as ScrollContainer).ensure_control_visible(entry)
	await _settle()
	await _click("Specimen_" + id)
	await _click("SkillsTab")

func _check_displayed_sum(ids: Array[String], forest: int) -> void:
	var lab = _app.active_lab
	var sums := Adaptation.part_scores("")
	for id: String in ids:
		var entry: Dictionary = Catalog.ITEMS[id]
		await _select_gene(entry["group"], Catalog.body_part(entry), id)
		var codex = lab.genes_view
		_check(codex.selected_id == id and id in codex.fitted_ids, "read the actual fitted record: " + id)
		for habitat: Dictionary in Adaptation.CATEGORIES:
			var key: String = habitat["id"]
			var category_name: String = habitat["name"]
			var label: String = codex.adaptation_labels[key].text
			var value := label.trim_prefix(category_name + " ").trim_prefix("+")
			_check(label.begins_with(category_name + " ") and value.is_valid_int(), "read shown integer for " + id + "/" + key)
			sums[key] += value.to_int()
		await _click("Back")
	for habitat: Dictionary in Adaptation.CATEGORIES:
		var key: String = habitat["id"]
		var expected := "%s %d%s" % [habitat["name"], sums[key],
			" / %d" % Adaptation.FOREST_MINIMUM if key == "forest" else ""]
		_check(lab._adaptation_labels[key].visible and lab._adaptation_labels[key].text == expected,
			"sum of six visible part labels equals the lab meter: " + key)
	_check(sums["forest"] == forest and lab.forest_progress.value == mini(forest, Adaptation.FOREST_MINIMUM), "same forest total on both pages and progress bar")
	if not _failed:
		print("PASS displayed part sum: ", ids, " -> ", sums)

func _finish_fitting(lab) -> void:
	for frame in 240:
		if not lab.fitting:
			return
		await process_frame
	_check(false, "chamber cycle completed")

func _review_reed_shoal() -> void:
	await _click("Trial")
	_check(not _button("ReedShoal").disabled and not _button("SnowForestTrail").disabled, "review opens both later trials")
	await _reed_battle(true)
	_check(_app.active_lab.review_session, "review battle returns to the review lab")
	if not _failed:
		print("PASS review: reed shoal selectable; peck/heavy thrust/wing guard executed; victory and return to lab.")

func _reed_battle(testing: bool) -> void:
	await _click("ReedShoal")
	var trial = _app.page
	_check(trial.testing == testing and trial.trial_id == Rules.REED_SHOAL and trial.state.enemy_hp == 54, "original reed shoal boots")
	_check_briefing("芦苇浅滩", "重刺会提前预告")
	await _click("BeginTrial")
	for expected in ["peck", "heavy_thrust", "peck", "heavy_thrust"]:
		_check(str(trial.state.intent["id"]) == expected, "original wader intent alternation")
		await _take_turn(trial, 1)
	_check(trial.state.intent["id"] == &"wing_guard", "original low-health wing guard forecast")
	var guard_index: int = trial.state.hand.find("A02")
	_check(guard_index >= 0, "the default shell skill is in hand")
	await _take_turn(trial, trial.state.basic_actions.size() + guard_index)
	_check(trial.state.enemy_shield == 8, "original wing guard grants eight shield")
	await _take_turn(trial, 1)
	await _take_turn(trial, 1)
	_check(trial.state.won, "original reed shoal remains winnable")
	await _capture("reed-shoal-review-win" if testing else "reed-shoal-campaign-win")
	await _click("ResultReturn")

func _button(node_name: String) -> Button:
	for button: Button in _app.page.find_children(node_name, "Button", true, false):
		if button.is_visible_in_tree():
			return button
	_check(false, "button visible in page tree: " + node_name)
	return null

func _click(node_name: String) -> void:
	var button := _button(node_name)
	_check(button.is_visible_in_tree() and not button.disabled, "button is clickable: " + node_name)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = button.get_global_rect().get_center()
		event.global_position = event.position
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)
	await _settle()

func _take_turn(trial, button_index: int, capture_damage := false) -> void:
	if capture_damage:
		var button := _button("Move_%d" % button_index)
		trial._arm_hover_card(button)
		await trial._hover_timer.timeout
		_check(trial._hover_card.visible and trial._hover_title.text == "抓挠"
			and "11 点伤害" in trial._hover_detail.text, "hover shows the matching rule text")
		await _capture("font-snow-hover")
	await _click("Move_%d" % button_index)
	if capture_damage:
		for frame in 100:
			var digits := trial.find_child("DamageDigits", true, false) as Label
			if digits != null:
				_check(digits.text == "11" and digits.get_theme_font("font") == Type.DAMAGE, "white outlined damage stays on the original dedicated font")
				await _capture("font-snow-damage")
				break
			await process_frame
	for frame in 180:
		if not trial._busy or trial.find_child("ResultReturn", true, false) != null:
			return
		await process_frame
	_check(false, "battle animations returned control within the test deadline")

func _settle() -> void:
	for frame in 3:
		await process_frame

func _capture(filename: String) -> void:
	if not _capture_enabled:
		return
	if _tiger_evidence:
		if not filename.begins_with("tiger-native-"):
			return
	elif filename.begins_with("tiger-native-"):
		return
	elif _genes_evidence:
		if not filename.begins_with("genes-"):
			return
	elif filename.begins_with("genes-") or _font_evidence != filename.begins_with("font-"):
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if _font_evidence or (_genes_evidence and image.get_width() != 1280):
		filename += "-%d" % image.get_width()
	_check(image.save_png(Evidence + filename + ".png") == OK, "evidence image written: " + filename)

func _check_briefing(expected: String, detail: String) -> void:
	var title := _app.page.find_child("BriefingTitle", true, false) as Label
	var message := _app.page.find_child("BriefingDescription", true, false) as Label
	_check(title.text == expected and detail in message.text, "each stage binds its own title and briefing")
	_check(title.get_theme_font("font") == Type.TITLE and message.get_theme_font("font") == Type.BODY
		and message.get_visible_line_count() == message.get_line_count(), "briefing uses the shared roles without clipping")
	for character: String in title.text + message.text:
		_check(Type.SC.has_char(character.unicode_at(0)), "bundled font covers briefing character " + character)

func _font_intro() -> void:
	await _capture("font-home")
	await _click("SETTINGS")
	await _capture("font-settings")
	_app.page.show_home()
	await _settle()
	await _click("EXIT_GAME")
	_check(_app.quit_dialog.get_theme_font("title_font") == Type.TITLE, "quit window title uses the shared role")
	await _capture("font-quit")
	_app.quit_dialog.hide()
	await _click("START_GAME")
	await _capture("font-save")
	await _click("Back")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
		quit(1)
		assert(condition, message)

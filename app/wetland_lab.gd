extends Control

signal leave_requested
signal trial_requested(loadout: Dictionary, workbench: String, testing: bool)

const GeneCodex = preload("res://app/gene_codex.tscn")
const UiSounds = preload("res://app/ui_audio.gd")
const Catalog = preload("res://content/wetland_codex_catalog.gd")
const MutationCycle = preload("res://app/mutation_cycle.gd")
const Canine = preload("res://assets/creatures/dog/base/frame_0/rigged_canine.gd")
const PipeVents = preload("res://app/pipe_vents.gd")
const LabInstruments = preload("res://app/lab_instruments.gd")
const WetlandSave = preload("res://save/wetland_save.gd")
const Adaptation := preload("res://content/habitat_adaptation.gd")
const TigerAssembly := preload("res://assets/creatures/tiger/tiger_assembly.gd")
const Insignia := preload("res://app/habitat_insignia.gd")
const Hardware := preload("res://app/habitat_ui.gd")
const Type := preload("res://app/ui_typography.gd")
const ForestMeter := preload("res://app/habitat_meter.gd")
const RoarWave := preload("res://app/tiger_roar_wave.gd")
const RoarAudio := preload("res://assets/creatures/tiger/tiger_roar_schots.wav")
const TIGER_FIT_RECT := Rect2(302, 177, 638, 341)
const TIGER_STAGE_SCALE := 1.08
const TIGER_FLOOR := Vector2(604, 507)
const TIGER_STEP := 14.0
const TIGER_ROAR_TIME := 1.33
const SLOT_FRAMES := {
	"head": "head_frame",
	"fore": "foreleg_frame",
	"coat": "coat_frame",
	"hind": "hind_leg_frame",
	"tail": "tail_frame",
}
const SLOT_LABELS := {
	"head": "HEAD",
	"fore": "FORELIMBS",
	"coat": "COAT",
	"hind": "HINDLIMBS",
	"tail": "TAIL",
}
const DEFAULT_LOADOUT := {"head": "", "fore": "A01", "coat": "A02", "hind": "", "tail": ""}
const STARTER_GENES := ["A01", "A02"]
const CHAMBER_PHASES := ["STANDBY", "LOWERING", "SEALED", "FITTING", "VENTING", "RAISING", "OPEN"]
const INK := Color("#0d2734")
const BONE := Color("#edf6ff")
const MINT := Color("#b8f2d5")
const DUST := Color("#aebbc3")
const STATUS_MINT := Color("#90ecd6")
const GLOW_SHADER := """
shader_type canvas_item;
render_mode unshaded, blend_add;

void fragment() {
	vec2 p = UV - vec2(0.5, 0.95);
	float pool = max(1.0 - length(p * vec2(2.3, 10.0)), 0.0);
	float beam = max(1.0 - abs(p.x) / mix(0.08, 0.45, UV.y), 0.0);
	float depth = smoothstep(0.0, 0.1, UV.y) * (1.0 - smoothstep(0.42, 1.0, UV.y));
	vec3 glow = vec3(0.09, 0.29, 0.25) * (pool * 0.55 + beam * depth * 0.12);
	COLOR = vec4(glow, 1.0);
}
"""

@export var profile_path := "user://wetland_lab.cfg"

@onready var rig: Canine = $Specimen
@onready var _specimen_origin_x := rig.position.x
@onready var interface: Control = $Interface
@onready var pipe_vents: PipeVents = $PipeVents
@onready var instruments: LabInstruments = $LabInstruments

var equipped := DEFAULT_LOADOUT.duplicate()
var torso := Adaptation.DOG
var tiger: TigerAssembly
var _workbench: ConfigFile
var _torso_changed := false
var _native_tiger_ready := false
var _tiger_center := Vector2.ZERO
var _roar_wave: RoarWave
var _roar_player: AudioStreamPlayer
var _idle_tween: Tween
var _achievement_dialog: Control
var _achievement_message: Label
var selected_slot := ""
var genes_view: Control
var fitting := false
var fitted_module: Dictionary = {}
var review_session := false
var unlock_for_testing := bool(ProjectSettings.get_setting("playtest/unlock_all_genes", false))
var status := ""
var tab_buttons: Dictionary = {}
var cycle: MutationCycle
var screen_tag: Label
var screen_title: Label
var screen_species: Label
var screen_caption: Label
var screen_body: Label
var screen_footer: Label
var forest_progress: Range
var _adaptation_labels: Dictionary
var _habitat_icons: Node2D
var _achievement_badge: TextureRect
var bench_status: Label
var lamp_status: Label
var count_label: Label
var rack_heading: Label
var terminal_status: Label
var specimen_status: Label
var back_button: Button
var codex_button: Button
var trial_button: Button
var trial_key: TextureRect
var overview_button: Button

func _ready() -> void:
	# Review sessions expose all art variants without altering the player's workbench.
	review_session = OS.has_feature("wetland_module_review") or "--wetland-review" in OS.get_cmdline_user_args()
	if not review_session:
		_load_workbench()
	_build_light()
	_build_controls()
	$Terminal.z_index = 4
	$Rack.z_index = 4
	$Front.z_index = 3
	interface.z_index = 7
	cycle = MutationCycle.new()
	cycle.name = "MutationCycle"
	add_child(cycle)
	cycle.phase_changed.connect(_show_chamber_phase)
	cycle.specimen_visibility_changed.connect(_show_specimen)
	cycle.finished.connect(_finish_fit)
	tiger = TigerAssembly.new()
	tiger.name = "TigerSpecimen"
	add_child(tiger)
	rig.set_idle_enabled(true)
	pipe_vents.set_enabled(true)
	_refresh()
	_show_pending_achievement.call_deferred()

func _load_workbench() -> void:
	_workbench = WetlandSave.load_config(profile_path)
	if _workbench == null:
		return
	torso = WetlandSave.fitted_torso(_workbench)
	for slot: String in equipped:
		var saved: Variant = _workbench.get_value("loadout", slot, DEFAULT_LOADOUT[slot])
		if saved is String and _is_available(saved) and (saved.is_empty() or Catalog.equipment_slot(saved) == slot):
			equipped[slot] = saved
	torso = Adaptation.choose_torso(Adaptation.scores(equipped), torso)

func _save_workbench(loadout: Dictionary) -> bool:
	if review_session:
		return true
	return WetlandSave.write_loadout(profile_path, loadout)

func checkpoint() -> bool:
	# The chamber commits the desired loadout before the hood moves.
	return fitting or _save_workbench(equipped)

func _build_light() -> void:
	var shader := Shader.new()
	shader.code = GLOW_SHADER
	var lamp := ShaderMaterial.new()
	lamp.shader = shader
	var beam := ColorRect.new()
	beam.position = Vector2(-251, -296)
	beam.size = Vector2(502, 322)
	beam.material = lamp
	beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$SpecimenLight.add_child(beam)

func _build_controls() -> void:
	var nameplate := Panel.new()
	nameplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nameplate.add_theme_stylebox_override("panel", _socket(Color("#0c1b21"), Color("#55636b")))
	interface.add_child(nameplate)
	nameplate.position = Vector2(481, 43)
	nameplate.size = Vector2(296, 34)
	_label("WETLAND     /     ISOLATION LAB", Rect2(484, 44, 290, 32), 22, BONE, true, true)
	lamp_status = _label("", Rect2(163, 45, 193, 30), 16, MINT, true, true)
	count_label = _label("", Rect2(1110, 45, 123, 32), 16, BONE, true, true)
	rack_heading = _label("", Rect2(71, 191, 169, 31), 22, MINT, true, true)
	for slot: String in SLOT_LABELS:
		var button := _button(SLOT_LABELS[slot], Rect2(71, 225 + tab_buttons.size() * 31, 169, 27),
			_select_slot.bind(slot), 16, BONE, true)
		button.name = "Slot_" + slot
		tab_buttons[slot] = button
	overview_button = _button("OVERVIEW", Rect2(71, 396, 169, 28),
		_select_slot.bind(""), 15, MINT, true)
	overview_button.name = "Overview"
	bench_status = _label("", Rect2(67, 434, 179, 30), 13, STATUS_MINT, true, true)

	screen_tag = _label("", Rect2(1004, 252, 180, 17), 11, INK)
	screen_title = _label("", Rect2(1004, 264, 180, 31), 24, INK, true)
	screen_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	screen_species = _label("", Rect2(1004, 291, 180, 16), 11, INK)
	screen_species.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var divider := ColorRect.new()
	divider.position = Vector2(1004, 309)
	divider.size = Vector2(180, 1)
	divider.color = Color("#2c6b76")
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interface.add_child(divider)
	screen_caption = _label("", Rect2(1004, 314, 180, 15), 11, INK)
	screen_body = _label("", Rect2(1004, 330, 180, 62), 11, INK)
	screen_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen_footer = _label("", Rect2(1004, 381, 180, 15), 10, INK)
	forest_progress = ForestMeter.new()
	forest_progress.name = "ForestProgress"
	forest_progress.max_value = Adaptation.FOREST_MINIMUM
	interface.add_child(forest_progress)
	forest_progress.position = Vector2(1004, 371)
	forest_progress.size = Vector2(166, 9)
	_habitat_icons = Node2D.new()
	interface.add_child(_habitat_icons)
	var habitat_order := Adaptation.CATEGORIES
	for index in habitat_order.size():
		var kind: String = habitat_order[index]["id"]
		var at := Vector2(1004 + (index % 2) * 82, 328 + (index / 2) * 14)
		var icon := Insignia.new()
		icon.kind = kind
		icon.position = at
		_habitat_icons.add_child(icon)
		_adaptation_labels[kind] = _label("", Rect2(at + Vector2(17, -1), Vector2(65, 14)), 11, INK)
	_achievement_badge = Hardware.artwork(interface, Hardware.BADGE_PATH, Rect2(1145, 379, 24, 18))
	terminal_status = _label("", Rect2(1030, 446, 125, 29), 13, INK, true, true)

	back_button = _button("BACK", Rect2(78, 568, 93, 37), _back, 24, INK)
	back_button.name = "Back"
	codex_button = _button("GENES", Rect2(977, 526, 98, 31), _open_genes, 23, BONE)
	codex_button.name = "Genes"
	trial_key = TextureRect.new()
	trial_key.texture = preload("res://assets/environments/lab/isolation_well/key_teal.png")
	trial_key.material = $CodexKey.material
	trial_key.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trial_key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trial_key.position = Vector2(1098, 504)
	trial_key.size = Vector2(141, 76)
	interface.add_child(trial_key)
	trial_button = _button("TRIAL", Rect2(1125, 526, 98, 31), _open_trial, 23, BONE)
	trial_button.name = "Trial"
	specimen_status = _label("", Rect2(555, 663, 170, 26), 15, BONE, true, true)

func _label(caption: String, bounds: Rect2, font_size: int, color: Color,
		display := false, centered := false) -> Label:
	var label := Label.new()
	label.text = caption
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", Type.ENGLISH if display else (Type.TITLE if font_size >= 24 else Type.BODY))
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	interface.add_child(label)
	label.position = bounds.position
	label.size = bounds.size
	return label

func _button(caption: String, bounds: Rect2, action: Callable, font_size: int, color: Color,
		in_rack := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.add_theme_font_override("font", Type.ENGLISH)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", color)
	button.add_theme_color_override("font_hover_color", color.lightened(0.25))
	button.add_theme_color_override("font_pressed_color", color)
	button.add_theme_color_override("font_focus_color", color)
	button.add_theme_color_override("font_disabled_color", color.lerp(Color("#93a5b6"), 0.54))
	button.add_theme_constant_override("outline_size", 2 if color == BONE else 0)
	button.add_theme_color_override("font_outline_color", Color("#17272e"))
	button.add_theme_stylebox_override("focus", _socket(Color.TRANSPARENT, STATUS_MINT))
	if in_rack:
		button.add_theme_stylebox_override("normal", _socket(Color("#1b2c34"), Color("#49616b")))
		button.add_theme_stylebox_override("hover", _socket(Color("#284950"), Color("#88caca")))
		button.add_theme_stylebox_override("pressed", _socket(Color("#264341"), Color("#b3d58b")))
		button.add_theme_stylebox_override("hover_pressed", _socket(Color("#335957"), Color("#c7e7a3")))
		button.add_theme_stylebox_override("disabled", _socket(Color("#18242b"), Color("#31424a")))
		button.toggle_mode = true
	else:
		button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		button.add_theme_stylebox_override("hover", _socket(Color("#d8ffff24"), Color("#a0f8f0a1")))
		button.add_theme_stylebox_override("pressed", _socket(Color("#101b205a"), Color("#b0eafaac")))
		button.add_theme_stylebox_override("disabled", _socket(Color("#13212b40"), Color.TRANSPARENT))
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UiSounds.bind_key(button)
	button.pressed.connect(action)
	interface.add_child(button)
	button.position = bounds.position
	button.size = bounds.size
	return button

func _socket(face: Color, rim: Color) -> StyleBoxFlat:
	var shape := StyleBoxFlat.new()
	shape.bg_color = face
	shape.border_color = rim
	shape.set_border_width_all(1)
	shape.set_corner_radius_all(6)
	return shape

func _is_available(id: String) -> bool:
	if id.is_empty():
		return true
	if Catalog.FOREST_UNLOCKS.has(id):
		return review_session or WetlandSave.trial_completed(_workbench, Catalog.FOREST_UNLOCKS[id])
	var part: Dictionary = Catalog.MODULES.get(id, {})
	return not part.is_empty() and (unlock_for_testing or review_session or id in STARTER_GENES or part.get("canine", false))

func _select_slot(slot: String) -> void:
	if fitting:
		return
	selected_slot = "" if slot == selected_slot else slot
	status = ""
	_refresh()

func _open_genes() -> void:
	if fitting or is_instance_valid(genes_view):
		return
	var locked := PackedStringArray()
	for id: String in Catalog.MODULES:
		if not _is_available(id):
			locked.append(id)
	genes_view = GeneCodex.instantiate()
	genes_view.z_index = 8
	var fitted := Adaptation.resolved_parts(equipped)
	var form := Adaptation.visible_parts(equipped, torso)
	if not selected_slot.is_empty():
		genes_view.initial_id = form[selected_slot] if equipped[selected_slot].is_empty() else fitted[selected_slot]
	genes_view.locked_ids = locked
	genes_view.fitted_ids = PackedStringArray(fitted.values())
	genes_view.form_ids = PackedStringArray(form.values())
	genes_view.adaptation_preview = _preview_fit
	genes_view.tiger_base = torso == Adaptation.TIGER
	if not review_session:
		genes_view.observed_ids = WetlandSave.observations(profile_path)
		for id: String in Catalog.FOREST_UNLOCKS:
			if _is_available(id):
				genes_view.observed_ids.append(id)
	genes_view.leave_requested.connect(_close_genes)
	genes_view.equip_requested.connect(_fit_from_codex)
	rig.set_idle_enabled(false)
	_stop_tiger_idle()
	pipe_vents.set_enabled(false)
	instruments.set_process(false)
	interface.hide()
	add_child(genes_view)

func _fit_from_codex(id: String) -> void:
	if fitting or not is_instance_valid(genes_view):
		return
	var slot := Catalog.equipment_slot(id)
	var part_id := id if Catalog.MODULES.has(id) else ""
	if slot.is_empty() or not _is_available(part_id) or equipped[slot] == part_id:
		return
	var next := equipped.duplicate()
	next[slot] = part_id
	var preview := _preview_fit(id)
	if preview.get("blocked", false):
		genes_view.skill_hint.text = preview["summary"]
		return
	var target: String = preview["torso"]
	if not review_session and not WetlandSave.commit_mutation(profile_path, next, target):
		genes_view.skill_hint.text = "保存失败，请重试。"
		return
	_workbench = WetlandSave.load_config(profile_path) if not review_session else null
	_close_genes()
	_stop_tiger_idle()
	_torso_changed = torso != target
	fitting = true
	fitted_module = Catalog.MODULES.get(part_id, {})
	pipe_vents.set_enabled(false)
	status = "FITTING..."
	_refresh()
	cycle.transformed.connect(_reveal_fit.bind(next, target), CONNECT_ONE_SHOT)
	cycle.play(rig)

func _preview_fit(id: String) -> Dictionary:
	var next := equipped.duplicate()
	var slot := Catalog.equipment_slot(id)
	if slot.is_empty():
		return {}
	next[slot] = id if Catalog.MODULES.has(id) else ""
	var previous := Adaptation.scores(equipped, torso)
	var totals := Adaptation.scores(next, torso)
	var target := Adaptation.choose_torso(totals, torso)
	var values := PackedStringArray()
	for category: Dictionary in Adaptation.CATEGORIES:
		var key: String = category["id"]
		if previous[key] != totals[key] or key == "forest":
			values.append("%s %d→%d" % [category["name"], previous[key], totals[key]])
	return {"torso": target, "summary": " · ".join(values) + "  /  " + ("整只原生虎" if target == Adaptation.TIGER else "犬型")}

func _close_genes() -> void:
	remove_child(genes_view)
	genes_view.queue_free()
	genes_view = null
	interface.show()
	rig.set_idle_enabled(true)
	_start_tiger_idle()
	pipe_vents.set_enabled(true)
	instruments.set_process(true)
	codex_button.grab_focus()

func _back() -> void:
	if not checkpoint():
		status = "SAVE FAILED"
		_refresh()
		return
	if leave_requested.has_connections():
		leave_requested.emit()
	else:
		get_tree().change_scene_to_file("res://app/main.tscn")

func _open_trial() -> void:
	if fitting or is_instance_valid(genes_view):
		return
	if not checkpoint():
		status = "SAVE FAILED"
		_refresh()
		return
	trial_requested.emit(equipped.duplicate(), profile_path, review_session)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not fitting and not is_instance_valid(genes_view) and not is_instance_valid(_achievement_dialog):
		_back()
		get_viewport().set_input_as_handled()

func _reveal_fit(loadout: Dictionary, target: String) -> void:
	equipped = loadout
	torso = target
	_refresh()

func _finish_fit() -> void:
	if torso == Adaptation.TIGER:
		if _torso_changed:
			await _tiger_reveal()
	else:
		await rig.play_fit_reaction(fitted_module.get("reaction", ""), Catalog.fit_voice(fitted_module))
	fitted_module = {}
	fitting = false
	pipe_vents.set_enabled(true)
	status = "FIT COMPLETE"
	_refresh()
	_start_tiger_idle()
	_show_pending_achievement()

func _show_specimen(show_specimen: bool) -> void:
	rig.visible = show_specimen and torso == Adaptation.DOG
	tiger.visible = show_specimen and torso == Adaptation.TIGER
	# Bring the assembled tiger up behind the moving hood before the reveal cue.
	tiger.modulate.a = smoothstep(MutationCycle.LIFT, MutationCycle.LIFT + 0.25, cycle.clock) if (
		fitting and cycle.clock >= MutationCycle.LIFT) else 1.0

func _sync_tiger() -> void:
	if torso == Adaptation.TIGER and not _native_tiger_ready:
		tiger.assemble({})
		_native_tiger_ready = true
		var frame := tiger.art_bounds()
		tiger.scale = Vector2.ONE * TIGER_STAGE_SCALE
		_tiger_center = TIGER_FLOOR - Vector2(frame.get_center().x, frame.end.y) * TIGER_STAGE_SCALE
		tiger.position = _tiger_center
	_show_specimen(not fitting or cycle.clock < MutationCycle.SEAL or cycle.clock >= MutationCycle.LIFT)

func _tiger_reveal() -> void:
	var reveal := create_tween()
	reveal.tween_method(func(weight: float) -> void: tiger.pose_for_reveal(weight, 0.0), 0.0, 1.0, 0.16)
	reveal.tween_method(func(step: float) -> void:
		tiger.position = _tiger_center + Vector2(TIGER_STEP * step, -5.0 * sin(PI * step))
		tiger.pose_for_reveal(1.0 - step, sin(PI * step))
	, 0.0, 1.0, 0.32)
	await reveal.finished
	_roar_wave = RoarWave.new()
	_roar_wave.name = "TigerRoarWave"
	_roar_wave.z_index = 5
	add_child(_roar_wave)
	_roar_player = AudioStreamPlayer.new()
	_roar_player.name = "TigerRoarAudio"
	_roar_player.bus = &"Effects"
	_roar_player.volume_db = -3.0
	_roar_player.stream = RoarAudio
	add_child(_roar_player)
	_roar_player.finished.connect(_roar_player.queue_free)
	_roar_player.play()
	var scenery := {}
	for node in [$Background, $Deck, $ContactShadow, $Front, $SpecimenLight]:
		scenery[node] = node.position
	var howl := create_tween()
	howl.tween_method(_roar_frame.bind(scenery), 0.0, TIGER_ROAR_TIME, TIGER_ROAR_TIME)
	await howl.finished
	_roar_frame(TIGER_ROAR_TIME, scenery)
	_roar_wave.queue_free()
	var settle := create_tween()
	settle.tween_property(tiger, "position", _tiger_center, 0.19)
	await settle.finished

func _roar_frame(age: float, scenery: Dictionary) -> void:
	var power := (0.82 + sin(age * 27.0) * 0.18) * (1.0 - smoothstep(0.60, TIGER_ROAR_TIME, age))
	var impact := exp(-age * 4.6) * (1.0 - smoothstep(0.68, 0.86, age))
	var shake := Vector2(sin(age * 71.0) * 10.0, sin(age * 93.0) * 5.0) * impact
	for node in scenery:
		node.position = scenery[node] + shake
	tiger.position = _tiger_center + Vector2(TIGER_STEP, 0.0) + shake * 0.78
	tiger.pose_for_roar(power)
	_roar_wave.position = get_global_transform().affine_inverse() * tiger.roar_origin()
	_roar_wave.age = age
	_roar_wave.queue_redraw()

func _start_tiger_idle() -> void:
	if torso != Adaptation.TIGER or is_instance_valid(_idle_tween):
		return
	_idle_tween = create_tween().set_loops()
	_idle_tween.tween_method(func(weight: float) -> void:
		tiger.pose_for_reveal(weight, 0.0)
	, 0.0, 0.27, 1.35).set_trans(Tween.TRANS_SINE)
	_idle_tween.tween_method(func(weight: float) -> void:
		tiger.pose_for_reveal(weight, 0.0)
	, 0.27, 0.0, 1.35).set_trans(Tween.TRANS_SINE)

func _stop_tiger_idle() -> void:
	if is_instance_valid(_idle_tween):
		_idle_tween.kill()
		_idle_tween = null

func _show_pending_achievement() -> void:
	_start_tiger_idle()
	if review_session or fitting or is_instance_valid(_achievement_dialog) or not WetlandSave.forest_achievement_pending(_workbench):
		return
	_achievement_dialog = Control.new()
	_achievement_dialog.name = "ForestSovereign"
	interface.add_child(_achievement_dialog)
	_achievement_dialog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_achievement_dialog.mouse_filter = Control.MOUSE_FILTER_STOP
	var plate := Panel.new()
	plate.name = "AchievementPlate"
	plate.add_theme_stylebox_override("panel", Hardware.plate())
	_achievement_dialog.add_child(plate)
	plate.position = Vector2(963, 208)
	plate.size = Vector2(276, 289)
	Hardware.artwork(plate, Hardware.BADGE_PATH, Rect2(61, 22, 154, 134))
	var title := _label("林中霸主", Rect2(18, 150, 240, 42), 29, BONE, false, true)
	title.reparent(plate, false)
	_achievement_message = _label("森林适应超过 8 · 首次虎型变异", Rect2(16, 194, 244, 24), 13, MINT, false, true)
	_achievement_message.reparent(plate, false)
	var finish := _button("收下徽章", Rect2(49, 223, 178, 45), _acknowledge_forest_achievement, 18, BONE)
	finish.name = "ClaimForestBadge"
	finish.reparent(plate, false)
	finish.add_theme_font_override("font", Type.TITLE)
	Hardware.key(finish)
	finish.grab_focus()
	_refresh()

func _acknowledge_forest_achievement() -> void:
	if WetlandSave.acknowledge_forest_achievement(profile_path):
		_workbench = WetlandSave.load_config(profile_path)
		_achievement_dialog.queue_free()
		_achievement_dialog = null
		_refresh()
	else:
		_achievement_message.text = "徽章保存失败，请重试"

func _show_chamber_phase(phase: int) -> void:
	lamp_status.text = "CHAMBER  /  " + CHAMBER_PHASES[phase]
	instruments.set_working(phase == MutationCycle.Phase.SEALED or phase == MutationCycle.Phase.FITTING)

func _refresh() -> void:
	var locked := fitting or is_instance_valid(_achievement_dialog)
	rack_heading.text = "GENE SOURCES" if torso == Adaptation.TIGER else "FITTED PARTS"
	for slot: String in tab_buttons:
		var tab: Button = tab_buttons[slot]
		tab.set_pressed_no_signal(slot == selected_slot)
		tab.disabled = locked
		var id: String = equipped[slot]
		var short_id: String = Catalog.FOREST_CODES.get(id, id)
		tab.text = "%s  /  %s" % [SLOT_LABELS[slot], "BASE" if id.is_empty() else short_id]
		var part: Dictionary = Catalog.MODULES.get(id, {})
		rig.set(SLOT_FRAMES[slot], part.get("frame", 0))
	rig.position.x = _specimen_origin_x - (6.0 if equipped["fore"] == "A09" else 0.0)
	rig.set_forest_look(equipped)
	_sync_tiger()
	overview_button.set_pressed_no_signal(selected_slot.is_empty())
	overview_button.disabled = locked
	bench_status.text = status
	_show_chamber_phase(cycle.stage if fitting else MutationCycle.Phase.READY)
	count_label.text = "%d / %d %s" % [equipped.size() - equipped.values().count(""), SLOT_FRAMES.size(),
		"GENES" if torso == Adaptation.TIGER else "MODIFIED"]
	terminal_status.text = "SPECIMEN LINK"
	specimen_status.text = "TIGER" if torso == Adaptation.TIGER else "CANINE"
	back_button.disabled = locked
	codex_button.disabled = locked
	trial_button.visible = trial_requested.has_connections()
	trial_key.visible = trial_button.visible
	trial_button.disabled = locked
	_refresh_screen()

func _refresh_screen() -> void:
	var is_overview := selected_slot.is_empty()
	screen_footer.visible = is_overview
	forest_progress.visible = is_overview
	_habitat_icons.visible = is_overview
	_achievement_badge.hide()
	for label: Label in _adaptation_labels.values():
		label.visible = is_overview
	if is_overview:
		screen_tag.text = "SPECIMEN   /   OVERVIEW"
		screen_title.text = "TIGER" if torso == Adaptation.TIGER else "CANINE"
		screen_species.text = "PANTHERA TIGRIS" if torso == Adaptation.TIGER else "DOMESTIC DOG"
		screen_caption.text = "生境适应"
		var totals := Adaptation.scores(equipped, torso)
		forest_progress.value = totals["forest"]
		screen_body.text = ""
		for category: Dictionary in Adaptation.CATEGORIES:
			var key: String = category["id"]
			_adaptation_labels[key].text = "%s %d%s" % [category["name"], totals[key],
				" / %d" % Adaptation.FOREST_MINIMUM if key == "forest" else ""]
		var earned: bool = _workbench != null and _workbench.get_value(WetlandSave.ACHIEVEMENTS, Adaptation.FOREST_ACHIEVEMENT, "") == "shown"
		_achievement_badge.visible = earned
		screen_footer.text = "徽章 · 林中霸主" if earned else ("已变异 · 原生虎" if torso == Adaptation.TIGER else "森林超过 8 点触发变异")
		return
	var id: String = equipped[selected_slot]
	var part: Dictionary = Catalog.MODULES.get(id, {})
	var slot_label: String = SLOT_LABELS[selected_slot]
	screen_tag.text = "%s   /   %s" % [Catalog.FOREST_CODES.get(id, id) if not id.is_empty() else "FRAME 00",
		"GENE SOURCE" if torso == Adaptation.TIGER and not id.is_empty() else slot_label]
	screen_title.text = part.get("name", ("TIGER " if torso == Adaptation.TIGER else "CANINE ") + slot_label)
	screen_species.text = part.get("species", "PANTHERA TIGRIS" if torso == Adaptation.TIGER else "DOMESTIC DOG")
	if part.is_empty():
		screen_caption.text = "FITTING RECORD"
		screen_body.text = "当前躯干的原生部件。"
	else:
		screen_caption.text = part["terrain"]
		if part.has("energy"):
			screen_caption.text += "  /  %d ENERGY" % part["energy"]
		screen_body.text = part["effect"]

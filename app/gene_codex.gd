extends Control

signal leave_requested
signal equip_requested(id: String)

const Catalog = preload("res://content/wetland_codex_catalog.gd")
const Adaptation := preload("res://content/habitat_adaptation.gd")
const PartIcon := preload("res://app/codex_part_icon.gd")
const Insignia := preload("res://app/habitat_insignia.gd")
const Hardware := preload("res://app/habitat_ui.gd")
const Type := preload("res://app/ui_typography.gd")
const CARTRIDGE = preload("res://assets/environments/lab/isolation_well/gene_codex/cartridge.png")
const READER_KEY = preload("res://assets/environments/lab/isolation_well/gene_codex/reader_hardware_key.png")
const UiSounds = preload("res://app/ui_audio.gd")
const CEL_FRAME = preload("res://assets/environments/lab/isolation_well/cel_frame.tres")
const PHOTO_BOUNDS := Rect2(493, 237, 393, 245)
const PAPER := Color("#d2e0d9")
const INK := Color("#142930")
const MUTED_INK := Color("#3c555b")
const BONE := Color("#e5f0ee")
const EDGE := Color("#8abdbb")
const MINT := Color("#b4dfcc")
const ART_DARK := Color("#172c33")
const ART_BASE := Color("#98b2b0")
const STEEL_RIM := Color("#648388")
const READOUT := Color("#2b585d")

@export var initial_id := "A01"
@export var locked_ids := PackedStringArray(["A03", "A04", "A05", "A06"])

@onready var interface: Control = $Interface

var category := ""
var selected_part := ""
var selected_id := "A01"
var page_index := 0
var page_count := 1
var tabs: Dictionary = {}
var part_tabs: Dictionary = {}
var cards: Dictionary = {}
var adaptation_strip: Panel
var adaptation_labels: Dictionary = {}
var empty_state: Control
var group_grid: GridContainer
var part_grid: GridContainer
var specimen_grid: GridContainer
var photo: TextureRect
var annotation: Node2D
var annotation_kind := ""
var photo_empty: Label
var record_title: Label
var record_species: Label
var record_status: Label
var section_title: Label
var section_body: Label
var note: Label
var caption: Label
var credit: Label
var page_number: Label
var previous_button: Button
var next_button: Button
var back_button: Button
var sources_button: Button
var source_panel: PopupPanel
var source_links: VBoxContainer
var current_page: Dictionary
var fitted_ids := PackedStringArray()
var form_ids := PackedStringArray()
var observed_ids := PackedStringArray()
var showing_skills := true
var atlas_tab: Button
var skills_tab: Button
var atlas_view: Control
var skills_view: Control
var skill_art_frame: Panel
var skill_art: TextureRect
var skill_icon: TextureRect
var skill_slot: Label
var skill_heading: Label
var skill_name: Label
var skill_usage: Label
var skill_effect: Label
var skill_hint: Label
var forecast_plate: Panel
var forecast_state: Label
var equip_button: Button
var adaptation_preview: Callable
var tiger_base := false

func _ready() -> void:
	_build_index()
	_build_reader()
	_build_skills()
	_build_adaptation_strip()
	_build_sources()
	selected_id = initial_id if Catalog.ITEMS.has(initial_id) else "A01"
	_refresh_categories()
	_build_cards()
	_refresh_reader()
	back_button.grab_focus()
	await get_tree().process_frame
	var chosen: Button = cards.get(selected_id)
	if is_instance_valid(chosen):
		(specimen_grid.get_parent() as ScrollContainer).ensure_control_visible(chosen)

func _build_index() -> void:
	_panel(Rect2(469, 43, 308, 33), Color("#122126"), Color("#5e6b67"))
	_label(interface, "GENES   /   WETLAND FIELD ATLAS", Rect2(471, 44, 304, 31), 21, BONE, true, true)
	_label(interface, "SAMPLE RACK", Rect2(92, 163, 252, 32), 23, MINT, true)
	_label(interface, "身体部位", Rect2(90, 198, 254, 19), 14, BONE)
	part_grid = _scroll_grid(Rect2(89, 221, 269, 33), 8)
	part_grid.name = "BodyParts"
	part_grid.add_theme_constant_override("h_separation", 5)
	for part: String in [""] + Array(Catalog.parts_for_group("")):
		var button := _button("", Rect2(), _select_part.bind(part), 14, BONE, false, true, part_grid)
		button.name = "Part_" + ("all" if part.is_empty() else part)
		button.custom_minimum_size = Vector2(28, 31)
		button.tooltip_text = Catalog.BODY_PARTS.get(part, "全部部位")
		button.accessibility_name = button.tooltip_text
		_style_hardware(button)
		var icon := PartIcon.new()
		icon.kind = part
		icon.position = Vector2(4, 5)
		button.add_child(icon)
		_panel_for(button, Rect2(7, 26, 14, 2), MINT, MINT).name = "SelectedMark"
		part_tabs[part] = button

	_label(interface, "生物种类", Rect2(90, 263, 254, 19), 14, BONE)
	group_grid = _scroll_grid(Rect2(89, 286, 269, 101), 3)
	group_grid.name = "BiologicalGroups"
	for id: String in [""] + Catalog.GROUPS.keys():
		if Catalog.specimens_for(id, "").is_empty():
			continue
		var tab := _button(Catalog.GROUPS.get(id, "全部物种"), Rect2(), _select_group.bind(id),
			14, BONE, false, true, group_grid)
		tab.custom_minimum_size = Vector2(80, 29)
		tab.name = "Group_" + ("all" if id.is_empty() else id)
		_style_hardware(tab)
		tabs[id] = tab

	_label(interface, "标本", Rect2(90, 390, 254, 19), 14, BONE)
	specimen_grid = _scroll_grid(Rect2(89, 412, 269, 177), 2)
	specimen_grid.name = "Specimens"

	back_button = _button("BACK", Rect2(49, 596, 66, 28), _leave, 21, Color("#0d2533"), true)
	back_button.name = "Back"

func _scroll_grid(bounds: Rect2, columns: int) -> GridContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	interface.add_child(scroll)
	scroll.position = bounds.position
	scroll.size = bounds.size
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 5)
	scroll.add_child(grid)
	return grid

func _build_reader() -> void:
	atlas_tab = _button("图鉴", Rect2(490, 132, 100, 39), _select_reader_tab.bind(false), 17, BONE, false, true)
	atlas_tab.name = "AtlasTab"
	_style_hardware(atlas_tab)
	skills_tab = _button("技能效果", Rect2(596, 132, 126, 39), _select_reader_tab.bind(true), 17, BONE, false, true)
	skills_tab.name = "SkillsTab"
	_style_hardware(skills_tab)
	_panel(Rect2(475, 176, 686, 355), PAPER, STEEL_RIM)
	record_title = _label(interface, "", Rect2(493, 182, 388, 39), 29, INK)
	record_species = _label(interface, "", Rect2(897, 188, 244, 24), 15, MUTED_INK)
	record_status = _label(interface, "", Rect2(1031, 208, 112, 22), 13, READOUT)
	record_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	atlas_view = Control.new()
	atlas_view.name = "AtlasPage"
	atlas_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interface.add_child(atlas_view)
	_panel_for(atlas_view, Rect2(490, 234, 399, 251), ART_DARK, STEEL_RIM)
	photo = _texture(atlas_view, null, PHOTO_BOUNDS)
	photo.name = "SpecimenPhoto"
	photo_empty = _label(atlas_view, "", PHOTO_BOUNDS, 18, Color("#b0c7b8"), false, true)
	annotation = Node2D.new()
	annotation.name = "PhotoAnnotations"
	annotation.position = PHOTO_BOUNDS.position
	atlas_view.add_child(annotation)
	annotation.draw.connect(_draw_annotations)
	section_title = _label(atlas_view, "", Rect2(905, 234, 241, 50), 22, INK)
	section_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	section_body = _label(atlas_view, "", Rect2(905, 287, 239, 119), 16, INK)
	section_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	section_body.add_theme_constant_override("line_spacing", 5)
	_panel_for(atlas_view, Rect2(897, 416, 252, 104), Color("#bcd2cb"), Color("#90aaa3"))
	note = _label(atlas_view, "", Rect2(907, 422, 231, 89), 14, INK)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_constant_override("line_spacing", 3)
	caption = _label(atlas_view, "", Rect2(493, 486, 393, 20), 13, INK)
	credit = _label(atlas_view, "", Rect2(493, 508, 331, 17), 10, MUTED_INK)
	sources_button = _button("来源", Rect2(824, 498, 61, 28), _show_sources, 13, BONE, false, false, atlas_view)
	sources_button.name = "Sources"
	_style_hardware(sources_button, true)
	previous_button = _button("PREV", Rect2(583, 572, 69, 29), _turn.bind(-1), 21, BONE, true, false, atlas_view)
	previous_button.name = "Previous"
	next_button = _button("NEXT", Rect2(1084, 572, 69, 29), _turn.bind(1), 21, BONE, true, false, atlas_view)
	next_button.name = "Next"
	page_number = _label(atlas_view, "", Rect2(685, 559, 365, 48), 18, BONE, false, true)
	empty_state = Control.new()
	interface.add_child(empty_state)
	_label(empty_state, "当前筛选没有匹配的标本", Rect2(526, 273, 568, 47), 25, INK, false, true)
	var reset := _button("清除筛选", Rect2(746, 338, 128, 40), _reset_filters, 17, BONE, false, false, empty_state)
	reset.name = "ResetFilters"
	_style_hardware(reset, true)

func _build_adaptation_strip() -> void:
	adaptation_strip = _panel(Rect2(493, 533, 644, 30), Color("#14303e"), Color("#507f90"))
	adaptation_strip.name = "PartAdaptation"
	_label(adaptation_strip, "常驻适应值", Rect2(12, 2, 96, 25), 15, BONE)
	var x := 110
	for habitat: Dictionary in Adaptation.CATEGORIES:
		var id: String = habitat["id"]
		var icon := Insignia.new()
		icon.kind = id
		icon.position = Vector2(x, 8)
		adaptation_strip.add_child(icon)
		var value := _label(adaptation_strip, "", Rect2(x + 19, 2, 71, 25), 15, MINT)
		value.name = id
		adaptation_labels[id] = value
		x += 91

func _build_skills() -> void:
	skills_view = Control.new()
	skills_view.name = "SkillPage"
	skills_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interface.add_child(skills_view)
	skill_art_frame = _panel_for(skills_view, Rect2(493, 234, 284, 278), ART_DARK, STEEL_RIM)
	skill_art = _texture(skills_view, null, Rect2(510, 244, 250, 213), true)
	skill_art.name = "ModuleArt"
	skill_slot = _label(skills_view, "", Rect2(505, 462, 260, 38), 17, MINT, false, true)
	skill_icon = _texture(skills_view, null, Rect2(1045, 235, 93, 93), true)
	skill_icon.name = "SkillIcon"
	skill_heading = _label(skills_view, "专属技能", Rect2(802, 233, 327, 24), 15, MUTED_INK)
	skill_name = _label(skills_view, "", Rect2(802, 257, 234, 39), 28, INK)
	skill_usage = _label(skills_view, "", Rect2(802, 299, 234, 29), 16, READOUT)
	skill_effect = _label(skills_view, "", Rect2(802, 341, 327, 75), 19, INK)
	skill_effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	skill_effect.add_theme_constant_override("line_spacing", 5)
	forecast_plate = _panel_for(skills_view, Rect2(796, 415, 338, 42), Color("#173442"), Color("#4d7184"))
	var strip := StyleBoxFlat.new()
	strip.bg_color = Color("#14303e")
	strip.border_color = Color("#507f90")
	strip.set_border_width_all(2)
	strip.set_corner_radius_all(7)
	strip.shadow_color = Color("#13243165")
	strip.shadow_size = 2
	forecast_plate.add_theme_stylebox_override("panel", strip)
	skill_hint = _label(skills_view, "", Rect2(807, 419, 317, 34), 14, Hardware.LIGHT)
	skill_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	skill_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	forecast_state = _label(skills_view, "", Rect2(802, 470, 196, 30), 14, READOUT)
	equip_button = _button("装备", Rect2(1004, 465, 133, 43), _equip, 19, BONE, false, false, skills_view, true)
	equip_button.name = "EquipGene"
	_style_hardware(equip_button, true)

func _select_reader_tab(skills: bool) -> void:
	showing_skills = skills
	_refresh_reader()

func _equip() -> void:
	if showing_skills and not equip_button.disabled:
		equip_requested.emit(selected_id)

func _build_sources() -> void:
	source_panel = PopupPanel.new()
	var panel := _style(Color("#172b3d"), EDGE, 8)
	panel.content_margin_left = 18
	panel.content_margin_right = 18
	panel.content_margin_top = 14
	panel.content_margin_bottom = 14
	source_panel.add_theme_stylebox_override("panel", panel)
	source_links = VBoxContainer.new()
	source_links.add_theme_constant_override("separation", 12)
	source_links.custom_minimum_size.x = 340
	source_panel.add_child(source_links)
	add_child(source_panel)

func _select_group(id: String) -> void:
	category = id
	_refresh_filter_results()

func _select_part(part: String) -> void:
	selected_part = part
	_refresh_filter_results()

func _reset_filters() -> void:
	category = ""
	selected_part = ""
	_refresh_filter_results()
	(part_tabs[""] as Button).grab_focus()

func _refresh_filter_results() -> void:
	_refresh_categories()
	var results := Catalog.specimens_for(category, selected_part)
	if selected_id not in results:
		selected_id = results[0] if not results.is_empty() else ""
	_build_cards()
	_select_card(selected_id)
	var chosen: Button = cards.get(selected_id)
	if is_instance_valid(chosen):
		var scroll := specimen_grid.get_parent() as ScrollContainer
		scroll.ensure_control_visible.call_deferred(chosen)

func _select_card(id: String) -> void:
	selected_id = id
	page_index = 0
	for key: String in cards:
		var card: Button = cards[key]
		card.set_pressed_no_signal(key == id)
		card.get_node("Selection").visible = key == id
	_refresh_reader()

func _refresh_categories() -> void:
	for key: String in tabs:
		tabs[key].set_pressed_no_signal(key == category)
	for key: String in part_tabs:
		var button: Button = part_tabs[key]
		button.set_pressed_no_signal(key == selected_part)
		button.get_node("SelectedMark").visible = key == selected_part

func _build_cards() -> void:
	for card: Button in cards.values():
		specimen_grid.remove_child(card)
		card.queue_free()
	cards.clear()
	var scroll := specimen_grid.get_parent() as ScrollContainer
	scroll.scroll_vertical = 0
	for id: String in Catalog.specimens_for(category, selected_part):
		var entry: Dictionary = Catalog.ITEMS[id]
		var is_locked := id in locked_ids
		var card := _button("", Rect2(), _select_card.bind(id), 14, BONE, false, true, specimen_grid)
		card.name = "Specimen_" + id
		card.custom_minimum_size = Vector2(124, 107)
		_texture(card, CARTRIDGE, Rect2(0, 0, 124, 107)).material = CEL_FRAME
		_panel_for(card, Rect2(5, 5, 114, 97), Color.TRANSPARENT, EDGE).name = "Selection"
		var pages: Array = entry.get("pages", [entry])
		_panel_for(card, Rect2(15, 10, 94, 46), ART_DARK, STEEL_RIM)
		var thumbnail := Catalog.observation_photo(pages[0])
		if Catalog.FOREST_UNLOCKS.has(id):
			thumbnail = Catalog.part_art(entry)
		_texture(card, thumbnail, Rect2(16, 11, 92, 44), true)
		if is_locked:
			_panel_for(card, Rect2(84, 11, 25, 15), ART_DARK, STEEL_RIM)
			_label(card, "锁定", Rect2(84, 11, 25, 15), 10, EDGE, false, true)
		var specimen_name: String = entry["name"]
		var name_size := clampi(floori(108.0 / specimen_name.length()), 9, 15)
		_label(card, specimen_name, Rect2(8, 59, 108, 20), name_size, BONE, false, true)
		_label(card, entry["species"], Rect2(8, 80, 108, 16), 11, MINT, false, true)
		card.tooltip_text = ("装配条件 · " + entry["unlock"]) if is_locked else entry["name"]
		card.set_pressed_no_signal(id == selected_id)
		card.get_node("Selection").visible = id == selected_id
		cards[id] = card

func _refresh_reader() -> void:
	var has_record := Catalog.ITEMS.has(selected_id)
	empty_state.visible = not has_record
	for node: Control in [record_title, record_species, record_status, adaptation_strip]:
		node.visible = has_record
	atlas_tab.disabled = not has_record
	skills_tab.disabled = not has_record
	atlas_view.visible = has_record and not showing_skills
	skills_view.visible = has_record and showing_skills
	$PreviousKey.visible = atlas_view.visible
	$NextKey.visible = atlas_view.visible
	if not has_record:
		return
	var entry: Dictionary = Catalog.ITEMS[selected_id]
	var is_locked := selected_id in locked_ids
	var is_base := entry.has("base_slot")
	var is_reference: bool = entry.get("reference_only", false)
	var is_fitted := selected_id in fitted_ids
	var display_id: String = entry.get("display_id", Catalog.FOREST_CODES.get(selected_id, selected_id))
	record_title.text = "%s  %s" % [display_id, entry["name"]]
	record_species.text = entry["scientific"]
	record_status.text = "装配锁定" if is_locked else ("已装备" if is_fitted else ("可恢复" if is_base else "可装配"))
	if tiger_base and is_fitted and not is_base:
		record_status.text = "基因来源"
	if is_reference:
		if Catalog.body_part(entry) == "torso":
			record_status.text = "当前躯干" if selected_id in form_ids else "结构标本"
		else:
			record_status.text = "当前原生部件" if selected_id in form_ids else "原生标本"
	if selected_id in observed_ids and not is_locked:
		record_status.text = "已观察 · " + record_status.text
	atlas_tab.set_pressed_no_signal(not showing_skills)
	skills_tab.set_pressed_no_signal(showing_skills)
	var values := Adaptation.part_scores(selected_id)
	for habitat: Dictionary in Adaptation.CATEGORIES:
		var id: String = habitat["id"]
		var amount: int = values[id]
		adaptation_labels[id].text = "%s %s%d" % [habitat["name"], "+" if amount > 0 else "", amount]
	if showing_skills:
		_refresh_skills(entry, is_locked, is_fitted)
		return
	var pages: Array = entry.get("pages", [entry])
	page_count = pages.size()
	current_page = pages[page_index]
	section_title.text = current_page["title"]
	section_body.text = current_page["body"]
	note.text = current_page.get("note", "")
	if is_locked:
		note.text += "\n取得条件 · " + entry["unlock"]
	caption.text = current_page.get("caption", "")
	var photo_credit := Catalog.observation_credit(current_page)
	credit.text = photo_credit.get("credit", "")
	photo.texture = Catalog.observation_photo(current_page)
	photo_empty.visible = photo.texture == null
	photo_empty.text = "照片待入档"
	sources_button.visible = not photo_credit.is_empty() or current_page.has("source")
	annotation_kind = current_page.get("overlay", "") if photo.texture != null else ""
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if annotation_kind.is_empty() else TextureRect.STRETCH_SCALE
	annotation.queue_redraw()
	page_number.text = "%02d / %02d    %s" % [page_index + 1, page_count, current_page.get("label", "观察档案")]
	previous_button.disabled = page_index <= 0
	next_button.disabled = page_index >= page_count - 1
	$PreviousKey.modulate = Color("#849398") if previous_button.disabled else Color.WHITE
	$NextKey.modulate = Color("#849398") if next_button.disabled else Color.WHITE

func _refresh_skills(entry: Dictionary, is_locked: bool, is_fitted: bool) -> void:
	var part: Dictionary = Catalog.MODULES.get(selected_id, {})
	var is_base := entry.has("base_slot")
	var slot := Catalog.equipment_slot(selected_id)
	var available := not slot.is_empty()
	skill_art.texture = Catalog.part_art(entry)
	skill_icon.texture = Catalog.skill_icon(part)
	skill_icon.visible = skill_icon.texture != null
	skill_art_frame.add_theme_stylebox_override("panel", _style(ART_BASE if is_base else ART_DARK, STEEL_RIM))
	skill_slot.text = Catalog.SLOT_NAMES.get(slot, Catalog.BODY_PARTS.get(Catalog.body_part(entry), "图鉴标本"))
	skill_slot.add_theme_color_override("font_color", INK if is_base else MINT)
	skill_heading.text = "基础效果" if is_base else "专属技能"
	if Catalog.FOREST_UNLOCKS.has(selected_id):
		skill_heading.text = "战斗效果"
	if part.get("canine", false):
		skill_heading.text = "犬型招式" if part.has("motion") else "装配效果"
	if is_base:
		skill_name.text = "移除改造基因"
		skill_usage.text = "无专属技能"
		skill_effect.text = "移除此槽的改造基因并重新计算适应值。"
	elif entry.get("reference_only", false):
		skill_heading.text = "标本说明"
		skill_name.text = "无专属战斗技能"
		skill_usage.text = "结构躯干" if Catalog.body_part(entry) == "torso" else "原生部件"
		skill_effect.text = entry["body"]
	else:
		skill_name.text = part.get("skill", "待收录")
		skill_usage.text = part.get("terrain_cn", "")
		if part.has("energy"):
			skill_usage.text += "  /  %d 点能量" % part["energy"]
		skill_effect.text = part.get("effect_cn", "此标本暂无可装配部件。")
	skill_hint.text = ""
	forecast_state.text = ""
	equip_button.visible = available
	equip_button.disabled = not available or is_locked or is_fitted or not equip_requested.has_connections()
	equip_button.text = "恢复原生" if is_base else "装备"
	if is_locked:
		skill_hint.text = "解锁条件 · " + entry["unlock"]
		forecast_state.text = "未解锁"
		equip_button.text = "未解锁"
	elif is_fitted and available:
		skill_hint.text = "计入基因总分。当前外观由整只虎型决定。" if tiger_base else "该部件已装在当前生物身上。"
		equip_button.text = "已装备"
	elif part.has("asset"):
		skill_hint.text = "技能效果设计稿"
	if available and adaptation_preview.is_valid():
		var preview: Dictionary = adaptation_preview.call(selected_id)
		if not is_locked and not is_fitted:
			skill_hint.text = preview.get("summary", skill_hint.text)
			equip_button.disabled = equip_button.disabled or preview.get("blocked", false)
			forecast_state.text = "预计达标 · 虎型" if preview.get("torso") == "tiger_torso" and not equip_button.disabled else ""
		elif is_fitted and tiger_base:
			forecast_state.text = "森林已达标 · 虎型"
	forecast_plate.visible = not skill_hint.text.is_empty()

func _turn(direction: int) -> void:
	var target := clampi(page_index + direction, 0, page_count - 1)
	if target != page_index:
		var return_focus := previous_button.has_focus() or next_button.has_focus()
		page_index = target
		_refresh_reader()
		if return_focus:
			var focus_button := next_button if direction > 0 else previous_button
			if focus_button.disabled:
				focus_button = previous_button if direction > 0 else next_button
			focus_button.grab_focus()

func _show_sources() -> void:
	for node in source_links.get_children():
		source_links.remove_child(node)
		node.queue_free()
	var heading := Label.new()
	heading.add_theme_font_override("font", Type.TITLE)
	var photo_credit := Catalog.observation_credit(current_page)
	heading.text = photo_credit.get("credit", "生物资料来源")
	source_links.add_child(heading)
	for pair in [
		["照片原页", photo_credit.get("photo_source", "")],
		["照片许可", photo_credit.get("license", "")],
		["生物资料", current_page.get("source", "")],
	]:
		var url: String = pair[1]
		if url.is_empty():
			continue
		var link := LinkButton.new()
		UiSounds.bind_key(link)
		link.add_theme_font_override("font", Type.BODY)
		link.text = pair[0]
		link.uri = url
		source_links.add_child(link)
	source_panel.popup_centered()

func _leave() -> void:
	if leave_requested.has_connections():
		leave_requested.emit()
	else:
		get_tree().change_scene_to_file("res://app/wetland_lab.tscn")

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or source_panel.visible or not atlas_view.visible:
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus != null and (group_grid.is_ancestor_of(focus) or part_grid.is_ancestor_of(focus) or specimen_grid.is_ancestor_of(focus)):
		return
	if event.is_action_pressed("ui_left"):
		_turn(-1)
	elif event.is_action_pressed("ui_right"):
		_turn(1)
	else:
		return
	get_viewport().set_input_as_handled()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_leave()
		get_viewport().set_input_as_handled()

func _draw_annotations() -> void:
	if annotation_kind == "anatomy":
		_callout(Vector2(69, 183), Vector2(193, 183), Vector2(224, 157), "趾")
		_callout(Vector2(332, 82), Vector2(294, 82), Vector2(273, 140), "蹼膜")
	elif annotation_kind == "motion":
		var line := PackedVector2Array([Vector2(193, 185), Vector2(89, 185), Vector2(103, 176)])
		annotation.draw_polyline(line, Color("#17272e"), 6, true)
		annotation.draw_polyline(line, BONE, 2, true)
		annotation.draw_line(Vector2(89, 185), Vector2(103, 195), BONE, 2, true)

func _callout(point: Vector2, elbow: Vector2, target: Vector2, text: String) -> void:
	var line := PackedVector2Array([point, elbow, target])
	annotation.draw_polyline(line, Color("#18292e"), 5, true)
	annotation.draw_polyline(line, BONE, 2, true)
	annotation.draw_circle(target, 4, BONE)
	annotation.draw_rect(Rect2(point - Vector2(18, 14), Vector2(54, 27)), Color("#13282be8"))
	annotation.draw_string(Type.BODY, point + Vector2(-8, 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, BONE)

func _texture(parent: Control, texture: Texture2D, bounds: Rect2,
		contain := false) -> TextureRect:
	var view := TextureRect.new()
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if contain else TextureRect.STRETCH_SCALE
	view.texture = texture
	parent.add_child(view)
	view.position = bounds.position
	view.size = bounds.size
	return view

func _label(parent: Control, text: String, bounds: Rect2, font_size: int, color: Color,
		display := false, centered := false) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = text
	label.add_theme_font_override("font", Type.ENGLISH if display else (Type.TITLE if font_size >= 24 else Type.BODY))
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(label)
	label.position = bounds.position
	label.size = bounds.size
	return label

func _button(text: String, bounds: Rect2, action: Callable, font_size: int, color: Color,
		physical := false, toggle := false, parent: Control = null, confirm := false) -> Button:
	var button := Button.new()
	button.text = text
	button.toggle_mode = toggle
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", Type.ENGLISH if physical else Type.TITLE)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", color)
	button.add_theme_color_override("font_hover_color", color.lightened(0.18))
	button.add_theme_color_override("font_pressed_color", BONE)
	button.add_theme_color_override("font_focus_color", color)
	button.add_theme_color_override("font_disabled_color", color.darkened(0.42))
	button.add_theme_stylebox_override("normal", StyleBoxEmpty.new() if physical else _style(Color("#18313a"), Color("#55706d")))
	button.add_theme_stylebox_override("hover", _style(Color("#94d4c23b"), EDGE))
	button.add_theme_stylebox_override("pressed", _style(Color("#35534d"), EDGE))
	button.add_theme_stylebox_override("hover_pressed", _style(Color("#45635d"), EDGE))
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, MINT))
	button.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
	UiSounds.bind_key(button, confirm)
	if action.is_valid():
		button.pressed.connect(action)
	var target := parent if parent != null else interface
	target.add_child(button)
	button.position = bounds.position
	button.size = bounds.size
	return button

func _style_hardware(button: Button, action := false) -> void:
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var tones := {
		"normal": Color("#a9dbd6") if action else Color("#879fac"),
		"hover": Color("#b6dedb"),
		"pressed": Color("#c6f5e0"),
		"hover_pressed": Color("#d6f8e7"),
		"disabled": Color("#738688"),
	}
	for state: String in tones:
		var face := StyleBoxTexture.new()
		face.texture = READER_KEY
		face.modulate_color = tones[state]
		face.content_margin_left = 12
		face.content_margin_right = 10
		button.add_theme_stylebox_override(state, face)
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, MINT, 9))
	button.add_theme_constant_override("outline_size", 2)
	button.add_theme_color_override("font_outline_color", Color("#101d22"))
	button.add_theme_color_override("font_pressed_color", Color("#d6ffec"))
	button.add_theme_color_override("font_disabled_color", Color("#aebdce"))

func _panel(bounds: Rect2, color: Color, edge: Color) -> Panel:
	return _panel_for(interface, bounds, color, edge)

func _panel_for(parent: Control, bounds: Rect2, color: Color, edge: Color) -> Panel:
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _style(color, edge))
	parent.add_child(panel)
	panel.position = bounds.position
	panel.size = bounds.size
	return panel

func _style(color: Color, edge: Color, radius := 5) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	return style


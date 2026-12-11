extends Control

signal slot_chosen(slot: int)
signal quit_requested

const Saves := preload("res://save/wetland_save.gd")
const Type := preload("res://app/ui_typography.gd")
const UiSounds := preload("res://app/ui_audio.gd")
const COVER := preload("res://art/home/cover.png")
const MOTION := preload("res://art/home/motion.gdshader")
const TITLE := preload("res://art/home/title.tres")
const SAVE_RACK := preload("res://art/home/saves/rack.png")
const SAVE_SLOT := preload("res://art/home/saves/slot.png")
const SAVE_BACK := preload("res://art/home/saves/back.png")
const KEYS := {
	"START GAME": preload("res://art/home/start.tres"),
	"SETTINGS": preload("res://art/home/settings.tres"),
	"STORY": preload("res://art/home/story.tres"),
	"EXIT GAME": preload("res://art/home/exit.tres"),
}
const PANEL := Color("#0e1f2bee")
const FACE := Color("#24424e")
const EDGE := Color("#50767c")
const TEXT := Color("#e6f3ee")
const MINT := Color("#a6dbca")
const SOUND_LABELS := {"Master": "总音量", "Music": "背景音乐", "Effects": "音效"}

var save_directory := "user://"
var _sheet: Control
var _screen := "title"
var _status: Label

@onready var _audio: UiSounds = get_node("/root/UiAudio")

func _ready() -> void:
	var cover := _picture(COVER)
	cover.name = "AnimatedCover"
	cover.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var material := ShaderMaterial.new()
	material.shader = MOTION
	cover.material = material
	add_child(cover)
	show_home()

func show_home() -> void:
	_replace_sheet("title")
	var logo := _picture(TITLE)
	logo.name = "TitleLogo"
	logo.accessibility_name = "适应者图鉴"
	logo.position = Vector2(53, 101)
	logo.size = Vector2(355, 106)
	_sheet.add_child(logo)
	var menu := VBoxContainer.new()
	menu.position = Vector2(62, 265)
	menu.add_theme_constant_override("separation", 10)
	_sheet.add_child(menu)
	var callbacks := [show_saves, show_settings, show_story, quit_requested.emit]
	var index := 0
	for label: String in KEYS:
		var button := _illustrated_button(label, callbacks[index])
		menu.add_child(button)
		index += 1

func show_saves() -> void:
	_replace_sheet("saves")
	var rack := _picture(SAVE_RACK)
	rack.name = "SaveRack"
	rack.position = Vector2(47, 89)
	rack.size = Vector2(500, 491)
	rack.stretch_mode = TextureRect.STRETCH_SCALE
	_sheet.add_child(rack)
	var heading := _label("选择存档", 33, MINT)
	heading.position = Vector2(92, 141)
	_sheet.add_child(heading)
	var body := VBoxContainer.new()
	body.position = Vector2(87, 194)
	body.add_theme_constant_override("separation", 12)
	_sheet.add_child(body)
	for slot in range(1, Saves.SLOT_COUNT + 1):
		var config := Saves.slot_config(save_directory, slot)
		var path := Saves.slot_path(save_directory, slot)
		var unreadable := config == null and Saves.has_files(path)
		var detail := "空存档  /  新建"
		if unreadable:
			detail = "存档无法读取"
		elif config != null:
			var configured := 0
			for key: String in Saves.Adaptation.SLOTS:
				configured += int(not str(config.get_value(Saves.SECTION, key, "")).is_empty())
			detail = "湿地实验室  /  %d 个已装模块" % configured
		var button := _illustrated_button("Slot_%d" % slot, slot_chosen.emit.bind(slot), SAVE_SLOT, Vector2(420, 69))
		button.accessibility_name = "存档 %d，%s" % [slot, detail]
		button.disabled = unreadable
		var state_ink := Color("#dcb18d") if unreadable else (MINT if config != null else Color("#9fb3bb"))
		var number := _label("存档", 18, TEXT)
		number.add_theme_font_override("font", Type.TITLE)
		var digits := _label("%02d" % slot, 27, TEXT)
		digits.name = "SlotNumber"
		digits.add_theme_font_override("font", Type.NUMBERS)
		digits.position = Vector2(72, 16)
		digits.mouse_filter = MOUSE_FILTER_IGNORE
		var summary := _label(detail, 17, state_ink)
		number.position = Vector2(30, 21)
		summary.position = Vector2(136, 22)
		number.mouse_filter = MOUSE_FILTER_IGNORE
		summary.mouse_filter = MOUSE_FILTER_IGNORE
		button.add_child(number)
		button.add_child(digits)
		button.add_child(summary)
		body.add_child(button)
	_status = _label("", 15, Color("#ffc18c"))
	_status.position = Vector2(94, 450)
	_sheet.add_child(_status)
	var back := _illustrated_button("BACK", show_home, SAVE_BACK, Vector2(138, 47))
	back.name = "Back"
	back.position = Vector2(91, 483)
	_sheet.add_child(back)
	for child in body.get_children():
		if child is Button and child.name.begins_with("Slot_") and not child.disabled:
			child.grab_focus()
			break

func show_settings() -> void:
	var body := _section("settings", "声音设置")
	for channel: String in SOUND_LABELS:
		var row := HBoxContainer.new()
		var caption := _label(SOUND_LABELS[channel], 19)
		caption.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(caption)
		var slider := HSlider.new()
		slider.name = channel + "Slider"
		slider.accessibility_name = SOUND_LABELS[channel]
		slider.min_value = 0
		slider.max_value = 100
		slider.step = 1
		slider.value = _audio.levels[channel]
		slider.custom_minimum_size.x = 163
		row.add_child(slider)
		var meter := _label("%d%%" % slider.value, 15, MINT)
		meter.add_theme_font_override("font", Type.NUMBERS)
		meter.custom_minimum_size.x = 55
		meter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(meter)
		slider.value_changed.connect(func(value: float) -> void:
			_audio.set_level(channel, value)
			meter.text = "%d%%" % value)
		if channel == "Effects":
			slider.drag_ended.connect(func(changed: bool) -> void:
				if changed:
					_audio.play_latch())
		body.add_child(row)
	_add_footer(body, _finish_settings)

func show_story() -> void:
	var body := _section("story", "背景故事")
	for text in [
		"雨季过后，湿地的水线一夜间漫过旧观测站。巡护员带回一册被雨浸湿的图鉴，上面还留着鸟喙、蹼足和甲壳的观察记录。",
		"你接手了观测站的实验室。用犬形模拟体还原这些部位，观察长喙怎样捕食、后腿怎样蹬地，以及不同的体表如何藏进环境。",
		"每一项改造都在模拟舱内完成。把观察记回图鉴，让后来的人也能认出湿地里的这些本领。",
	]:
		var paragraph := _label(text, 20)
		paragraph.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		paragraph.add_theme_constant_override("line_spacing", 6)
		body.add_child(paragraph)
	_add_footer(body, show_home)

func show_error(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message

func _finish_settings() -> void:
	if _audio.save_settings():
		show_home()
	else:
		show_error("无法保存音量设置。")

func _unhandled_key_input(event: InputEvent) -> void:
	if _screen == "title" or not event.is_action_pressed("ui_cancel"):
		return
	if _screen == "settings":
		_finish_settings()
	else:
		show_home()
	get_viewport().set_input_as_handled()

func _replace_sheet(screen: String) -> void:
	if is_instance_valid(_sheet):
		remove_child(_sheet)
		_sheet.queue_free()
	_status = null
	_screen = screen
	_sheet = Control.new()
	_sheet.name = "Home_" + screen
	_sheet.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_sheet.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_sheet)

func _section(screen: String, heading: String) -> VBoxContainer:
	_replace_sheet(screen)
	var frame := PanelContainer.new()
	frame.position = Vector2(50, 90)
	frame.custom_minimum_size = Vector2(416, 488)
	frame.add_theme_stylebox_override("panel", _style(PANEL, EDGE, 23))
	_sheet.add_child(frame)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 15)
	frame.add_child(stack)
	stack.add_child(_label(heading, 33, MINT))
	var rule := HSeparator.new()
	stack.add_child(rule)
	return stack

func _add_footer(body: VBoxContainer, action: Callable) -> void:
	var filler := Control.new()
	filler.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(filler)
	_status = _label("", 15, Color("#ffc18c"))
	body.add_child(_status)
	var back := _control_button("BACK", action)
	back.name = "Back"
	back.size_flags_horizontal = SIZE_SHRINK_BEGIN
	back.custom_minimum_size.x = 113
	body.add_child(back)

func _picture(texture: Texture2D) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	return picture

func _illustrated_button(label: String, callback: Callable, texture: Texture2D = null,
		minimum_size := Vector2(278, 73)) -> Button:
	var button := Button.new()
	button.name = label.replace(" ", "_")
	button.accessibility_name = label
	button.custom_minimum_size = minimum_size
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "disabled"]:
		var skin := StyleBoxTexture.new()
		skin.texture = KEYS[label] if texture == null else texture
		match state:
			"hover": skin.modulate_color = Color(1.16, 1.17, 1.17)
			"pressed": skin.modulate_color = Color("#a5c7c8")
			"disabled": skin.modulate_color = Color("#7c8990")
		button.add_theme_stylebox_override(state, skin)
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, MINT, 0))
	button.pressed.connect(_audio.play_latch)
	button.pressed.connect(callback)
	return button

func _control_button(label: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.add_theme_font_override("font", Type.ENGLISH)
	button.custom_minimum_size.y = 42
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.add_theme_stylebox_override("normal", _style(FACE, EDGE, 10))
	button.add_theme_stylebox_override("hover", _style(FACE.lightened(0.14), MINT, 10))
	button.add_theme_stylebox_override("pressed", _style(FACE.darkened(0.27), MINT, 10))
	button.add_theme_stylebox_override("disabled", _style(FACE.darkened(0.3), EDGE.darkened(0.25), 10))
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, MINT, 0))
	UiSounds.bind_key(button)
	button.pressed.connect(callback)
	return button

func _style(color: Color, rim: Color, margin: float) -> StyleBoxFlat:
	var skin := StyleBoxFlat.new()
	skin.bg_color = color
	skin.border_color = rim
	skin.set_border_width_all(2)
	skin.set_corner_radius_all(7)
	skin.content_margin_left = margin
	skin.content_margin_right = margin
	skin.content_margin_top = margin
	skin.content_margin_bottom = margin
	return skin

func _label(text: String, size: int, ink := TEXT) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", Type.TITLE if size >= 30 else Type.BODY)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", ink)
	return label

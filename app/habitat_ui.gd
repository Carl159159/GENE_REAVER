extends RefCounted

const PANEL_PATH := "res://assets/ui/habitat/steel_panel.png"
const BADGE_PATH := "res://assets/ui/habitat/forest_badge.png"
const READER_KEY := preload("res://assets/environments/lab/isolation_well/gene_codex/reader_hardware_key.png")
const LIGHT := Color("#dff1ef")
const MINT := Color("#8ce9d2")

static func plate(selected := false, locked := false) -> StyleBox:
	var texture := load(PANEL_PATH) as Texture2D
	var frame := StyleBoxTexture.new()
	frame.texture = texture
	frame.modulate_color = Color("#7d8d9c") if locked else (Color("#b4fff0") if selected else Color.WHITE)
	frame.texture_margin_left = 27
	frame.texture_margin_right = 27
	frame.texture_margin_top = 29
	frame.texture_margin_bottom = 29
	frame.content_margin_left = 21
	frame.content_margin_right = 21
	frame.content_margin_top = 21
	frame.content_margin_bottom = 21
	return frame

static func key(button: Button) -> void:
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var face := StyleBoxTexture.new()
		face.texture = READER_KEY
		face.modulate_color = {"normal": Color("#b5dbed"), "hover": Color("#acfff0"),
			"pressed": Color("#75cfc1"), "disabled": Color("#7f8a91")}[state]
		button.add_theme_stylebox_override(state, face)
	var outline := StyleBoxFlat.new()
	outline.draw_center = false
	outline.border_color = MINT
	outline.set_border_width_all(2)
	outline.set_corner_radius_all(8)
	button.add_theme_stylebox_override("focus", outline)
	button.add_theme_color_override("font_color", LIGHT)
	button.add_theme_color_override("font_disabled_color", Color("#bac6cb"))
	button.add_theme_color_override("font_outline_color", Color("#0a1525"))
	button.add_theme_constant_override("outline_size", 3)

static func artwork(parent: Control, path: String, bounds: Rect2) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = load(path)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.position = bounds.position
	picture.size = bounds.size
	parent.add_child(picture)
	return picture

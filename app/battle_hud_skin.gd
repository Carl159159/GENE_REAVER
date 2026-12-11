extends RefCounted

const ATLAS := preload("res://assets/ui/battle/reed_shoal_hud.png")
const ICONS := preload("res://assets/ui/battle/reed_shoal_skill_icons.png")
const BITE := preload("res://assets/ui/battle/bite_icon.png")
const KICK := preload("res://assets/creatures/dog/base/frame_0/redrawn/hindleg.png")
const HEALTH := Rect2(8, 241, 485, 111)
const DUEL := Rect2(589, 85, 342, 406)
const SKILL := Rect2(1077, 89, 378, 381)
const UTILITY := Rect2(70, 605, 324, 313)
const RAIL := Rect2(473, 704, 524, 114)
const CARD := Rect2(1039, 632, 476, 263)
const ACTIONS := {
	"scratch": Rect2(21, 22, 474, 478),
	"brace": Rect2(571, 38, 393, 458),
	"A01": Rect2(1037, 43, 485, 438),
	"A02": Rect2(20, 597, 464, 365),
	"refresh": Rect2(545, 536, 448, 472),
	"leave": Rect2(1046, 534, 468, 441),
}

static func action_icon(id: String) -> Texture2D:
	if id == "bite":
		return texture(Rect2(366, 112, 804, 805), BITE)
	if id == "kick":
		return KICK
	if not ACTIONS.has(id):
		return null
	return texture(ACTIONS[id], ICONS)

static func texture(region: Rect2, atlas: Texture2D = ATLAS) -> AtlasTexture:
	var slice := AtlasTexture.new()
	slice.atlas = atlas
	slice.region = region
	slice.filter_clip = true
	return slice

static func plaque(region: Rect2, tint := Color.WHITE, pad := 0) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = ATLAS
	box.region_rect = region
	if region == CARD:
		box.set_texture_margin_all(14.0)
	box.modulate_color = tint
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_content_margin(side, pad)
	return box

static func button(button: Button, region: Rect2) -> void:
	button.add_theme_stylebox_override("normal", plaque(region, Color.WHITE, 15))
	button.add_theme_stylebox_override("hover", plaque(region, Color(1.21, 1.28, 1.15), 15))
	button.add_theme_stylebox_override("pressed", plaque(region, Color("#a0b7a0"), 15))
	button.add_theme_stylebox_override("disabled", plaque(region, Color("#677470"), 15))
	var focus := enamel(Color.TRANSPARENT, Color("#d5dfaa"))
	focus.draw_center = false
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_disabled_color", Color("#9aa79c"))
	button.add_theme_color_override("icon_disabled_color", Color("#78877e"))

static func enamel(fill: Color, edge: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(2)
	box.set_corner_radius_all(4)
	return box

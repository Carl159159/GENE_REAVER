extends RefCounted

const SC := preload("res://assets/ui/fonts/NotoSansSC-UIBody.ttf")
const SC_HEADING := preload("res://assets/ui/fonts/NotoSansSC-UIHeading.ttf")
const CONDENSED := preload("res://assets/ui/fonts/BarlowCondensed-SemiBold.ttf")
const DAMAGE := preload("res://assets/ui/battle/reed_damage_digits.fnt")

static var BODY: Font = _chinese(SC)
static var TITLE: Font = _chinese(SC_HEADING)
static var ENGLISH: Font = _variation(CONDENSED, TITLE)
static var NUMBERS: Font = _numbers()

static func _chinese(base: FontFile) -> FontVariation:
	var fallback := SystemFont.new()
	fallback.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC"])
	return _variation(base, fallback)

static func _numbers() -> FontVariation:
	var face := _variation(CONDENSED, BODY)
	face.opentype_features = {TextServerManager.get_primary_interface().name_to_tag("tnum"): 1}
	return face

static func _variation(base: Font, fallback: Font) -> FontVariation:
	var face := FontVariation.new()
	face.base_font = base
	face.fallbacks = [fallback]
	return face

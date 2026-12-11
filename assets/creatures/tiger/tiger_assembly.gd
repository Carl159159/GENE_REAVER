extends Node2D

const ART := "res://assets/creatures/tiger/"
const DOG_ART := "res://assets/creatures/dog/base/frame_0/redrawn/"
const MOUNTS := {
	"tail": Vector2(-133, -174), "hind_far": Vector2(-99, -147), "fore_far": Vector2(103, -162),
	"head": Vector2(102, -205), "coat": Vector2(0, -235),
	"hind_near": Vector2(-126, -151), "fore_near": Vector2(77, -170),
}
const MODULES := {
	"A01": "fore", "A02": "coat", "A03": "hind", "A04": "head", "A05": "tail", "A06": "hind",
	"A07": "head", "A08": "head", "A09": "fore", "A10": "hind", "A11": "coat", "A12": "tail",
	"A13": "head", "A14": "head", "A15": "fore", "A16": "fore", "A17": "coat", "A18": "coat",
	"A19": "hind", "A20": "hind", "A21": "tail", "A22": "tail",
	"forest_ambush_claws": "fore", "tiger_striped_coat": "coat", "cougar_hindlegs": "hind",
}
const NATIVE_PARTS := {"head": "head_upper", "fore": "fore", "coat": "native_coat", "hind": "hind", "tail": "tail"}
const SPLIT_PARTS := {
	"head_upper": ["head_upper", "head_lower"],
	"A02": ["A02", "A02_far"], "A04": ["A04", "head_upper", "head_lower"],
	"A07": ["A07_upper", "A07_lower"], "A08": ["A08_upper", "A08_lower"],
	"A09": ["A09_arm", "A09_palm", "A09_finger"],
	"A10": ["A10_femur", "A10_tibia", "A10_foot"],
	"A13": ["A13_upper", "A13_lower"], "A14": ["A14_upper", "A14_lower"],
	"forest_ambush_claws": ["tiger_forest_claws"],
	"tiger_striped_coat": ["tiger_tiger_coat"], "cougar_hindlegs": ["tiger_cougar_legs"],
}
const FAR := Color(0.71, 0.73, 0.80)

var _pivots: Dictionary[String, Node2D] = {}

static func has_slot_art(slot: String, id: String) -> bool:
	if not id.is_empty() and MODULES.get(id) != slot:
		return false
	var key: String = NATIVE_PARTS[slot] if id.is_empty() else id
	for file: String in SPLIT_PARTS.get(key, [key]):
		if not ResourceLoader.exists(ART + file + ".png", "Texture2D"):
			return false
	return true

static func preview_texture(slot: String, id: String) -> Texture2D:
	if not has_slot_art(slot, id):
		return null
	var key: String = NATIVE_PARTS[slot] if id.is_empty() else id
	var files: Array = SPLIT_PARTS.get(key, [key])
	return load(ART + files[0] + ".png")

func assemble(equipped: Dictionary, canine := false) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_pivots.clear()
	var tail := _mount("tail")
	var tail_id: String = equipped.get("tail", "")
	var tail_box := Rect2(-143, -19, 155, 99)
	if tail_id == "A12" or tail_id == "A22":
		tail_box = Rect2(-108, -78, 120, 105)
	elif tail_id == "A21":
		tail_box = Rect2(-181, -27, 194, 80)
	var tail_texture := DOG_ART + "tail.png" if canine else ART + "tail.png"
	if not tail_id.is_empty():
		tail_texture = ART + tail_id + ".png"
	_sprite(tail, tail_texture, tail_box if not canine else Rect2(-76, -14, 87, 54))
	_limb("hind_far", equipped.get("hind", ""), canine, true)
	_limb("fore_far", equipped.get("fore", ""), canine, true)
	if equipped.get("coat") == "A02":
		_sprite(_mount("coat_far", MOUNTS["coat"]), ART + "A02_far.png", Rect2(-157, -37, 308, 85), FAR)
	var body_texture := DOG_ART + "torso.png" if canine else ART + "torso.png"
	_sprite(self, body_texture, Rect2(-155, -239, 310, 145) if not canine else Rect2(-149, -223, 300, 137))
	_coat(equipped.get("coat", ""), canine)
	_limb("hind_near", equipped.get("hind", ""), canine, false)
	_limb("fore_near", equipped.get("fore", ""), canine, false)
	_head(equipped.get("head", ""), canine)

func _coat(id: String, canine: bool) -> void:
	if id.is_empty() and canine:
		return
	var file := "native_coat" if id.is_empty() else id
	if id == "tiger_striped_coat":
		file = "dog_tiger_coat" if canine else "tiger_tiger_coat"
	var box := Rect2(-145, -9, 283, 82)
	if id in ["A02", "A11", "A18"]:
		box = Rect2(-151, -42, 312, 106)
	elif canine:
		box = Rect2(-143, 5, 273, 71)
	_sprite(_mount("coat"), ART + file + ".png", box)

func _limb(key: String, id: String, canine: bool, far_side: bool) -> void:
	var is_fore := key.begins_with("fore")
	var limb := _mount(key)
	var tint := FAR if far_side else Color.WHITE
	var floor_y := -12.0 if far_side else 0.0
	var width := 93.0 if is_fore else 110.0
	if id == "A09":
		_sprite(limb, ART + "A09_arm.png", Rect2(-52, -24, 109, 122), tint)
		var wrist := _mount_at(limb, Vector2(29, 74))
		var finger := _mount_at(wrist, Vector2(5, 36))
		_pivots[key + "_finger"] = finger
		_sprite(finger, ART + "A09_finger.png", Rect2(-14, -6, 119, 59), tint)
		_sprite(wrist, ART + "A09_palm.png", Rect2(-12, -29, 154, 85), tint)
		return
	if id == "A10":
		var knee := _mount_at(limb, Vector2(34, -29))
		var ankle := _mount_at(limb, Vector2(-35, floor_y - limb.position.y - 21))
		_pivots[key + "_ankle"] = ankle
		var thigh := _mount_at(limb, Vector2(-51, 17))
		var thigh_vector := knee.position - thigh.position
		thigh.rotation = thigh_vector.angle()
		_sprite(thigh, ART + "A10_femur.png", Rect2(-8, -38, thigh_vector.length() + 17, 74), tint)
		var shin_vector := ankle.position - knee.position
		knee.rotation = shin_vector.angle()
		_sprite(knee, ART + "A10_tibia.png", Rect2(-8, -18, shin_vector.length() + 16, 36), tint)
		_sprite(ankle, ART + "A10_foot.png", Rect2(-18, -4, 84, 25), tint)
		return
	if id == "A03":
		width = 76.0
	elif id in ["A06", "A19", "cougar_hindlegs"]:
		width = 125.0
	var file := id
	if id.is_empty():
		file = "fore" if is_fore else "hind"
	elif id == "forest_ambush_claws":
		file = "dog_forest_claws" if canine else "tiger_forest_claws"
	elif id == "cougar_hindlegs":
		file = "dog_cougar_legs" if canine else "tiger_cougar_legs"
	var texture := ART + file + ".png"
	if canine and id.is_empty():
		texture = DOG_ART + ("foreleg.png" if is_fore else "hindleg.png")
	var root_offset := -32.0 if is_fore else -43.0
	_sprite(limb, texture, Rect2(-width * 0.52, root_offset, width,
		floor_y - limb.position.y - root_offset), tint)

func _head(id: String, canine: bool) -> void:
	var neck := _mount("head")
	if canine:
		var skull := _mount_at(neck, Vector2(-44, -88))
		var jaw_axis := _mount_at(skull, Vector2(110, 202) * 0.425)
		_pivots["jaw"] = jaw_axis
		_dog_head_sprite(skull, "far_ear", 127.0, Vector2(103, -38), FAR)
		var lower_texture: Texture2D = load(DOG_ART + "dog_lower.png")
		var lower_scale := 343.0 / lower_texture.get_width()
		_dog_head_sprite(jaw_axis, "dog_lower", 343.0, -Vector2(125, 152) * lower_scale)
		_dog_head_sprite(skull, "dog_upper", 422.0, Vector2.ZERO)
		_dog_head_sprite(skull, "near_ear", 149.0, Vector2(45, -18))
		_dog_head_sprite(skull, "eye", 80.0, Vector2(206, 64))
		return
	var jaw := _mount_at(neck, Vector2(19, 19))
	_pivots["jaw"] = jaw
	var upper := "head_upper" if id.is_empty() or id == "A04" else id + "_upper"
	var lower := "head_lower" if id.is_empty() or id == "A04" else id + "_lower"
	var upper_box := Rect2(-29, -78, 172, 118)
	var lower_box := Rect2(-17, -9, 124, 48)
	match id:
		"A07":
			upper_box = Rect2(-41, -61, 232, 91)
			jaw.position = Vector2(72, -6)
			lower_box = Rect2(-5, -4, 124, 22)
		"A08":
			upper_box = Rect2(-32, -84, 245, 120)
			lower_box = Rect2(-11, -9, 190, 53)
		"A13", "A14":
			upper_box = Rect2(-27, -76, 170, 109)
	_sprite(jaw, ART + lower + ".png", lower_box)
	_sprite(neck, ART + upper + ".png", upper_box)
	if id == "A04":
		_sprite(neck, ART + "A04.png", Rect2(68, -1, 112, 33))

func _dog_head_sprite(parent: Node2D, file: String, width: float, at: Vector2, tint := Color.WHITE) -> void:
	var path := DOG_ART + file + ".png"
	var texture: Texture2D = load(path)
	var size := texture.get_size() * (width * 0.425 / texture.get_width())
	_sprite(parent, path, Rect2(at * 0.425, size), tint)

func _mount(key: String, point := Vector2.INF) -> Node2D:
	var node := _mount_at(self, MOUNTS[key] if point == Vector2.INF else point)
	_pivots[key] = node
	return node

func _mount_at(parent: Node2D, point: Vector2) -> Node2D:
	var node := Node2D.new()
	node.position = point
	parent.add_child(node)
	return node

func _sprite(parent: Node2D, path: String, rect: Rect2, tint := Color.WHITE) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.centered = false
	sprite.position = rect.position
	sprite.scale = rect.size / sprite.texture.get_size()
	sprite.modulate = tint
	parent.add_child(sprite)

func pose_for_review() -> void:
	_pivots["head"].rotation_degrees = -7.0
	_pivots["jaw"].rotation_degrees = 16.0
	_pivots["tail"].rotation_degrees = 11.0
	_pivots["fore_near"].rotation_degrees = 9.0
	_pivots["hind_near"].rotation_degrees = -5.0
	if _pivots.has("fore_near_finger"):
		_pivots["fore_near_finger"].rotation_degrees = 12.0
	if _pivots.has("hind_near_ankle"):
		_pivots["hind_near_ankle"].rotation_degrees = -11.0

func pose_for_reveal(weight: float, step: float) -> void:
	_pivots["head"].rotation_degrees = 9.0 * weight - 7.0 * step
	_pivots["jaw"].rotation_degrees = 18.0 * step
	_pivots["fore_near"].rotation_degrees = -12.0 * step
	_pivots["tail"].rotation_degrees = 8.0 * step

func pose_for_roar(power: float) -> void:
	_pivots["head"].rotation_degrees = -13.0 * power
	_pivots["jaw"].rotation_degrees = 39.0 * power
	_pivots["tail"].rotation_degrees = -8.0 * power

func roar_origin() -> Vector2:
	return _pivots["head"].to_global(Vector2(123, 23))

func art_bounds() -> Rect2:
	var result := Rect2()
	for node in find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		var placement := global_transform.affine_inverse() * sprite.global_transform
		var frame: Rect2 = placement * sprite.get_rect()
		result = frame if not result.has_area() else result.merge(frame)
	return result

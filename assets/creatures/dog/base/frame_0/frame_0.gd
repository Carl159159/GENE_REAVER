@tool
extends "res://assets/creatures/creature_pose.gd"

const BASE_FORELEG: Texture2D = preload("res://assets/creatures/dog/base/frame_0/parts/fore_leg.png")
const WEBBED_FORELEG: Texture2D = preload("res://assets/creatures/dog/modules/wet_webbed_paw/frame_1/wet_webbed_paw.png")
const LOBSTER_FORELEG: Texture2D = preload("res://assets/creatures/dog/modules/wetland_expansion/lobster/whole.tres")
const LOBSTER_CUTTER: Texture2D = preload("res://assets/creatures/dog/modules/wetland_expansion/lobster/cutter.tres")
const CLAW_IDLE := &"module_idle/claw_clack"
const FROG_IDLE := &"module_idle/frog_hop"
const BASE_UPPER: Texture2D = preload("res://assets/creatures/dog/base/frame_0/parts/upper_jaw.png")
const BASE_LOWER: Texture2D = preload("res://assets/creatures/dog/base/frame_0/parts/lower_jaw.png")
const ATTACHMENT_TINT := preload("res://assets/creatures/dog/base/frame_0/attachment_tint.gdshader")
const HEAD_UPPER: Array[Texture2D] = [
	preload("res://assets/creatures/dog/modules/wetland_expansion/heron/upper.tres"),
	preload("res://assets/creatures/dog/modules/wetland_expansion/alligator/upper.tres"),
]
const HEAD_LOWER: Array[Texture2D] = [
	preload("res://assets/creatures/dog/modules/wetland_expansion/heron/lower.tres"),
	preload("res://assets/creatures/dog/modules/wetland_expansion/alligator/lower.tres"),
]
const HIND_TEXTURES: Array[Texture2D] = [
	preload("res://assets/creatures/dog/base/frame_0/parts/hind_leg.png"),
	preload("res://assets/creatures/dog/modules/wet_heron_stride/frame_1/wet_heron_stride.png"),
	preload("res://assets/creatures/dog/modules/wet_frog_leap/frame_2/wet_frog_leap.png"),
	preload("res://assets/creatures/dog/modules/wetland_expansion/grasshopper/whole.tres"),
]
const TAIL_TEXTURES: Array[Texture2D] = [
	preload("res://assets/creatures/dog/base/frame_0/parts/tail.png"),
	preload("res://assets/creatures/dog/modules/wet_beaver_tail/frame_1/wet_beaver_tail.png"),
	preload("res://assets/creatures/dog/modules/wetland_expansion/chameleon/whole.tres"),
]

# Rectangles use each Sprite2D's rest pivot as their origin.
const BASE_NEAR := Rect2(-111.51, -71.8, 177, 359)
const BASE_FAR := Rect2(-92.61, -64, 147, 320)
const WEBBED_NEAR := Rect2(-112.51, -71.8, 209, 359)
const WEBBED_FAR := Rect2(-93.61, -64, 173, 320)
const LOBSTER_NEAR := Rect2(-128, -95, 420, 382)
const LOBSTER_FAR := Rect2(-95, -78, 372, 334)
const HEAD_UPPER_BOUNDS: Array[Rect2] = [
	Rect2(-117, -361, 470, 268),
	Rect2(-159, -235, 506, 226),
]
const HEAD_LOWER_BOUNDS: Array[Rect2] = [
	Rect2(-24, -262, 318, 64),
	Rect2(-193, -157, 500, 126),
]
const HIND_NEAR: Array[Rect2] = [
	Rect2(-164.43, -87.6, 261, 365),
	Rect2(-185.43, -87.6, 248, 365),
	Rect2(-214.43, -87.6, 288, 365),
	Rect2(-88, -109, 266, 386),
]
const HIND_FAR: Array[Rect2] = [
	Rect2(-140.49, -76.13, 223, 331),
	Rect2(-161.49, -76.13, 215, 331),
	Rect2(-180.49, -76.13, 242, 331),
	Rect2(-101, -100, 235, 355),
]
const TAIL_BOUNDS: Array[Rect2] = [
	Rect2(-157.7, -38.24, 190, 239),
	Rect2(-244.7, -23.24, 278, 210),
	Rect2(-236, -107, 279, 244),
]

@export_enum("Base:0", "A01 Wet Webbed Paw:1", "A09 Shellbreaker:2") var foreleg_frame: int = 0:
	set(value):
		var frame := clampi(value, 0, 2)
		if foreleg_frame == frame:
			return
		foreleg_frame = frame
		if is_node_ready():
			_apply_foreleg_frame()
			_refresh_idle_gestures()

@export_enum("Base:0", "A02 Mussel Guard:1", "A11 Cuttlefish Mantle:2") var coat_frame: int = 0:
	set(value):
		coat_frame = clampi(value, 0, 2)
		if is_node_ready():
			_apply_coat_frame()

@export_enum("Base:0", "A03 Heron Stride:1", "A06 Bullfrog Leap:2", "A10 Spring Legs:3") var hind_leg_frame: int = 0:
	set(value):
		var frame := clampi(value, 0, HIND_TEXTURES.size() - 1)
		if hind_leg_frame == frame:
			return
		hind_leg_frame = frame
		if is_node_ready():
			_apply_hind_leg_frame()
			_refresh_idle_gestures()

@export_enum("Base:0", "A04 Otter Whiskers:1", "A07 Heron Beak:2", "A08 Sawtooth Head:3") var head_frame: int = 0:
	set(value):
		head_frame = clampi(value, 0, 3)
		if is_node_ready():
			_apply_head_frame()

@export_enum("Base:0", "A05 Beaver Rudder Tail:1", "A12 Anchor Tail:2") var tail_frame: int = 0:
	set(value):
		tail_frame = clampi(value, 0, TAIL_TEXTURES.size() - 1)
		if is_node_ready():
			_apply_tail_frame()

@onready var _near_foreleg: Sprite2D = $arm1
@onready var _far_foreleg: Sprite2D = $arm2
@onready var _near_hind_leg: Sprite2D = $leg1
@onready var _far_hind_leg: Sprite2D = $leg2
@onready var _tail: Sprite2D = $tail
@onready var _coat: Node2D = $body/coat
@onready var _mantle: Sprite2D = $body/mantle
@onready var _whisker_addon: Node2D = $head/whisker_addon
@onready var _heron_neck: Node2D = $HeronNeck
@onready var _upper: Sprite2D = $head/upper_jaw
@onready var _lower: Sprite2D = $head/lower_jaw
@onready var _base_upper_bounds := Rect2(_upper.offset * _upper.scale, BASE_UPPER.get_size() * _upper.scale)
@onready var _base_lower_bounds := Rect2(_lower.offset * _lower.scale, BASE_LOWER.get_size() * _lower.scale)
@onready var _canine_details: Array[Sprite2D] = [$head/far_ear, $head/near_ear, $head/eye]
@onready var _near_hind_rest := _near_hind_leg.position
@onready var _far_hind_rest := _far_hind_leg.position

var _attachment_materials: Dictionary[Sprite2D, ShaderMaterial] = {}
var _hop_floor_y := 0.0
var idle_hop_height := 0.0:
	set(value):
		if is_zero_approx(idle_hop_height):
			_hop_floor_y = position.y
		idle_hop_height = value
		# Preserve clearance under the raised chamber hood when the long neck is mounted.
		position.y = _hop_floor_y - value * absf(scale.y) * (0.50 if head_frame == 2 else 1.0)
var idle_claw_closure := 0.0:
	set(value):
		idle_claw_closure = value
		if foreleg_frame == 2 and is_node_ready():
			_set_claw_closure()


func _ready() -> void:
	super._ready()
	_apply_foreleg_frame()
	_apply_hind_leg_frame()
	_apply_tail_frame()
	_apply_coat_frame()
	_apply_head_frame()


func _apply_foreleg_frame() -> void:
	match foreleg_frame:
		1:
			_set_part(_near_foreleg, WEBBED_FORELEG, WEBBED_NEAR)
			_set_part(_far_foreleg, WEBBED_FORELEG, WEBBED_FAR)
		2:
			_set_part(_near_foreleg, LOBSTER_FORELEG, LOBSTER_NEAR)
			_set_part(_far_foreleg, LOBSTER_CUTTER, LOBSTER_FAR)
		_:
			_set_part(_near_foreleg, BASE_FORELEG, BASE_NEAR)
			_set_part(_far_foreleg, BASE_FORELEG, BASE_FAR)
	_tint_attachment(_near_foreleg, foreleg_frame == 2, Vector2(0.2, 0.05), Vector2(0.19, 0.98), Vector2(0.07, 0.55))
	_tint_attachment(_far_foreleg, foreleg_frame == 2, Vector2(0.2, 0.05), Vector2(0.19, 0.98), Vector2(0.07, 0.55))
	if foreleg_frame == 2:
		_attachment_materials[_near_foreleg].set_shader_parameter("pincer", Vector4(0.51, 0.84, 0.824, 0.32))
		_attachment_materials[_far_foreleg].set_shader_parameter("pincer", Vector4(0.49, 0.88, 0.924, 0.14))
		_set_claw_closure()


func _set_claw_closure() -> void:
	_attachment_materials[_near_foreleg].set_shader_parameter("pincer_closure", idle_claw_closure)
	_attachment_materials[_far_foreleg].set_shader_parameter("pincer_closure", idle_claw_closure)


func _allows_idle_gesture(clip: StringName) -> bool:
	match clip:
		CLAW_IDLE: return foreleg_frame == 2
		FROG_IDLE: return hind_leg_frame == 2
		_: return true


func _reset_module_idle() -> void:
	idle_claw_closure = 0.0
	idle_hop_height = 0.0
	_near_hind_leg.position = _near_hind_rest
	_far_hind_leg.position = _far_hind_rest
	_near_hind_leg.rotation = 0.0
	_far_hind_leg.rotation = 0.0
	_far_foreleg.rotation = 0.0
	$IdleSound.stop()


func _apply_head_frame() -> void:
	var canine := head_frame < 2
	_heron_neck.visible = head_frame == 2
	_heron_neck.set_process(_heron_neck.visible)
	_heron_neck.queue_redraw()
	_whisker_addon.visible = head_frame == 1
	for detail in _canine_details:
		detail.visible = canine
	if canine:
		_set_part(_upper, BASE_UPPER, _base_upper_bounds)
		_set_part(_lower, BASE_LOWER, _base_lower_bounds)
	else:
		var index := head_frame - 2
		_set_part(_upper, HEAD_UPPER[index], HEAD_UPPER_BOUNDS[index])
		_set_part(_lower, HEAD_LOWER[index], HEAD_LOWER_BOUNDS[index])
	if head_frame == 2:
		_tint_attachment(_upper, true, Vector2(0.13, 0.87), Vector2(0.6, -0.8), Vector2(-0.015, 0.32))
	else:
		_tint_attachment(_upper, head_frame == 3, Vector2.ZERO, Vector2.RIGHT, Vector2(0.04, 0.30))
	_tint_attachment(_lower, head_frame == 3, Vector2.ZERO, Vector2.RIGHT, Vector2(0.04, 0.30))


func _apply_coat_frame() -> void:
	_coat.visible = coat_frame == 1
	_mantle.visible = coat_frame == 2
	_tint_attachment(_mantle, _mantle.visible, Vector2(0.0, 0.98), Vector2.UP, Vector2(0.01, 0.26))


func _apply_hind_leg_frame() -> void:
	var texture := HIND_TEXTURES[hind_leg_frame]
	_set_part(_near_hind_leg, texture, HIND_NEAR[hind_leg_frame])
	_set_part(_far_hind_leg, texture, HIND_FAR[hind_leg_frame])
	_tint_attachment(_near_hind_leg, hind_leg_frame == 3, Vector2(0.10, 0.22), Vector2(0.81, 0.59), Vector2(0.05, 0.39))
	_tint_attachment(_far_hind_leg, hind_leg_frame == 3, Vector2(0.10, 0.22), Vector2(0.81, 0.59), Vector2(0.05, 0.39))
	if hind_leg_frame == 3:
		_attachment_materials[_near_hind_leg].set_shader_parameter("knee_drop", 0.31)
		_attachment_materials[_far_hind_leg].set_shader_parameter("knee_drop", 0.31)


func _apply_tail_frame() -> void:
	_set_part(_tail, TAIL_TEXTURES[tail_frame], TAIL_BOUNDS[tail_frame])
	_tint_attachment(_tail, tail_frame == 2, Vector2(0.97, 0.39), Vector2.LEFT, Vector2(0.04, 0.37))


func _set_part(sprite: Sprite2D, texture: Texture2D, bounds: Rect2) -> void:
	sprite.texture = texture
	sprite.scale = bounds.size / texture.get_size()
	sprite.offset = bounds.position / sprite.scale


func _tint_attachment(sprite: Sprite2D, enabled: bool, root: Vector2, outward: Vector2, fade: Vector2) -> void:
	if not enabled:
		sprite.material = null
		return
	if not _attachment_materials.has(sprite):
		var material := ShaderMaterial.new()
		material.shader = ATTACHMENT_TINT
		_attachment_materials[sprite] = material
	var tint: ShaderMaterial = _attachment_materials[sprite]
	var bounds := sprite.get_rect()
	tint.set_shader_parameter("sprite_bounds", Vector4(bounds.position.x, bounds.position.y, bounds.size.x, bounds.size.y))
	tint.set_shader_parameter("root", root)
	tint.set_shader_parameter("outward", outward)
	tint.set_shader_parameter("fade", fade)
	sprite.material = tint

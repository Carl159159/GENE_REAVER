extends Sprite2D

const FRAME_RATE := 30.0
const COLUMNS := 5
const CONTACT_FRAME := 3
const CONTACT_TIME := CONTACT_FRAME / FRAME_RATE
const BLOCK_TINT := preload("res://assets/effects/contact/blocked_contact.gdshader")
const SEQUENCES := {
	&"canine_scratch": [preload("res://assets/effects/contact/canine_scratch.png"), 23, 0.93],
	&"beak_peck": [preload("res://assets/effects/contact/beak_peck.png"), 19, 0.88],
	&"rudder_sweep": [preload("res://assets/effects/contact/rudder_sweep.png"), 25, 0.99],
}

var kind: StringName
var direction := 1.0
var damage := 0
var blocked := 0
var size_multiplier := 1.0
var landed := false
var _elapsed := 0.0
var _frame_count: int

func _ready() -> void:
	var sequence: Array = SEQUENCES[kind]
	texture = sequence[0]
	_frame_count = sequence[1]
	hframes = COLUMNS
	vframes = ceili(float(_frame_count) / COLUMNS)
	flip_h = direction < 0.0
	z_index = 6
	var size: float = sequence[2] * size_multiplier
	if blocked > 0:
		if damage == 0:
			var tint := ShaderMaterial.new()
			tint.shader = BLOCK_TINT
			material = tint
			size *= 0.69
			modulate.a = 0.81
		else:
			size *= 0.88
			modulate.a = 0.88
	scale = Vector2.ONE * size

func land(point: Vector2) -> void:
	position = point
	landed = true
	_elapsed = CONTACT_TIME
	frame = CONTACT_FRAME

func _process(delta: float) -> void:
	_elapsed += delta
	var next := int(_elapsed * FRAME_RATE)
	if not landed:
		frame = mini(next, CONTACT_FRAME - 1)
		return
	if next >= _frame_count:
		queue_free()
	else:
		frame = next

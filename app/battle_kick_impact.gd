extends Sprite2D

# Original 30 fps efx_leg_02 timeline from MFC2's EmbeddedAssets_menu_ingame (156).
# The final frames also use its hit_smoke and hit_1 particle textures.
const SHEET := preload("res://assets/effects/kick/leg_02_impact.png")
const FRAME_RATE := 30.0
const CONTACT_TIME := 7.0 / FRAME_RATE
const FRAME_COUNT := 25

var _age := 0.0

func _ready() -> void:
	texture = SHEET
	hframes = 5
	vframes = 5
	centered = false
	offset = Vector2(-553, -168)
	scale = Vector2.ONE * 0.81
	z_index = 6

func _process(delta: float) -> void:
	_age += delta
	var next := int(_age * FRAME_RATE)
	if next >= FRAME_COUNT:
		queue_free()
	else:
		frame = next

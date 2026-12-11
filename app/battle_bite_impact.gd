extends Node2D

# MFC2 index.swf, EmbeddedAssets_menu_ingame (156): efx_teeth_03 Flump timeline.
const TEETH := preload("res://assets/effects/bite/teeth_03.png")
# MFC2 ParticleManager "hit_2": EmbeddedAssets_png_bigspark00–02.
const FLASH := preload("res://assets/effects/bite/bigspark00.png")
const RAYS := preload("res://assets/effects/bite/bigspark01.png")
const RING := preload("res://assets/effects/bite/bigspark02.png")
const FRAME_RATE := 30.0
const CONTACT_TIME := 5.0 / FRAME_RATE
const FLASH_TIME := 6.0 / FRAME_RATE
const DURATION := FLASH_TIME + 0.46

var _age := 0.0
var _teeth: Sprite2D
var _flash: Sprite2D
var _rays: Sprite2D
var _ring: Sprite2D

func _ready() -> void:
	z_index = 6
	scale = Vector2.ONE * 0.86
	_teeth = Sprite2D.new()
	_teeth.texture = TEETH
	_teeth.hframes = 4
	_teeth.vframes = 4
	_teeth.centered = false
	_teeth.position = Vector2(-320, -222)
	add_child(_teeth)

	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_ring = _light(RING, additive)
	_rays = _light(RAYS, additive)
	_flash = _light(FLASH, additive)

func _process(delta: float) -> void:
	_age += delta
	if _age >= DURATION:
		queue_free()
		return
	var frame := int(_age * FRAME_RATE)
	_teeth.visible = frame < 16
	if _teeth.visible:
		_teeth.frame = frame
	var time := _age - FLASH_TIME
	_expand(_flash, time, 0.30, 110.0, 275.0, 1.0)
	_expand(_rays, time, 0.24, 195.0, 365.0, 0.8)
	_expand(_ring, time + 0.02, 0.46, 55.0, 215.0, 0.6)

func _light(texture: Texture2D, additive: CanvasItemMaterial) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.material = additive
	sprite.position = Vector2(23, 0)
	sprite.hide()
	add_child(sprite)
	return sprite

func _expand(sprite: Sprite2D, time: float, lifetime: float,
		start_width: float, end_width: float, brightness: float) -> void:
	sprite.visible = time >= 0.0 and time < lifetime
	if sprite.visible:
		var phase := time / lifetime
		var width := lerpf(start_width, end_width, phase)
		sprite.scale = Vector2.ONE * width / sprite.texture.get_width()
		sprite.rotation = phase * 0.35
		sprite.modulate.a = brightness * (1.0 - phase)

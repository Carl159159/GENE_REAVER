extends Node2D

const WHITE := Color("#f1f8ff")
const BLUE := Color("#3f94ff")
const RED := Color("#ff2748")
const DURATION := 0.40

var kind: StringName
var direction := 1.0
var _age := 0.0

func _ready() -> void:
	var blend := CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = blend
	z_index = 4

func _process(delta: float) -> void:
	_age += delta
	if _age >= DURATION:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	match kind:
		&"scratch":
			_draw_rake()
		&"A09":
			var phase := _age / 0.24
			_ribbon(Vector2(-61, -60), Vector2(31, 7), -32, phase, 15, RED)
			_ribbon(Vector2(-61, 60), Vector2(31, -7), 32, phase, 15, RED)
			_burst(RED)
		&"A10", &"kick":
			var phase := _age / 0.26
			_ribbon(Vector2(-104, 38), Vector2(62, -27), -30, phase, 16, BLUE)
			_ribbon(Vector2(-90, 53), Vector2(42, -9), -28, phase, 9, BLUE)
			_burst(BLUE)
		&"ground":
			_draw_ground()
		_:
			var wash := _age / 0.30
			_ribbon(Vector2(-66, 20), Vector2(52, -30), -39, wash, 12, BLUE)
			_burst(BLUE)

func _draw_rake() -> void:
	for lane in 3:
		var phase := (_age - float(lane) * 0.026) / 0.29
		var shift := Vector2(16 * lane, -17 * lane)
		_ribbon(Vector2(-94, -81) + shift, Vector2(96, 70) + shift,
			-51 + 9 * lane, phase, 16.0 - 1.3 * lane, RED)
	_burst(RED)

func _draw_ground() -> void:
	var phase := _age / 0.28
	var mist := Color(BLUE, maxf(0.0, 1.0 - phase) * 0.31)
	var oval := PackedVector2Array()
	for i in range(25):
		var angle := float(i) / 24.0 * TAU
		oval.append(Vector2(cos(angle) * 61, sin(angle) * 11) * lerpf(0.38, 1.0, minf(phase, 1.0)))
	draw_polyline(oval, mist, 1.4, true)
	for i in 8:
		var side := -1.0 if i % 2 else 1.0
		var point := Vector2(side * (5.0 + 10.0 * i) * phase, -sin(PI * minf(phase, 1.0)) * (8.0 + 3.0 * i))
		draw_circle(point, 2.0, mist, true, -1, true)

func _ribbon(a: Vector2, b: Vector2, bow: float, phase: float, width: float, ink: Color) -> void:
	if phase < 0.015 or phase >= 1.0:
		return
	var front := smoothstep(0.0, 0.34, phase)
	var trail := smoothstep(0.12, 1.0, phase) * 0.93
	var fade := 1.0 - smoothstep(0.27, 1.0, phase)
	var side := (b - a).orthogonal().normalized()
	var center := PackedVector2Array()
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in range(21):
		var s := float(i) / 20.0
		var t := lerpf(trail, front, s)
		var p := a.lerp(b, t) + side * sin(t * PI) * bow
		var half_width := sin(s * PI) * width * 0.5
		center.append(_facing(p))
		left.append(_facing(p + side * half_width))
		if i > 0 and i < 20:
			right.append(_facing(p - side * half_width))
	right.reverse()
	draw_polyline(center, Color(ink, fade * 0.14), width * 2.1, true)
	draw_colored_polygon(left + right, Color(ink, fade * 0.55))
	draw_polyline(center, Color(WHITE, fade * 0.58), 1.8, true)

func _burst(ink: Color, delay := 0.0) -> void:
	var time := _age - delay
	if time < 0:
		return
	var core := maxf(0.0, 1.0 - time / 0.105)
	_light_cross(Vector2.ZERO, 24, Color(WHITE, core * 0.9))
	for i in range(13):
		var ray := Vector2.from_angle(i * 2.39996)
		var p := _facing(ray * (8.0 + time * float(108 + 12 * i)))
		var alpha := maxf(0.0, 1.0 - time / 0.31)
		draw_line(p - ray * 7, p + ray * 3, Color(ink, alpha * 0.60), 2.1, true)
		if i % 3 == 0:
			_light_cross(p, 4 + float(i % 4), Color(WHITE, alpha * 0.80))

func _light_cross(point: Vector2, size: float, ink: Color) -> void:
	var diamond := PackedVector2Array([
		point + Vector2(-size, 0), point + Vector2(-2, -2), point + Vector2(0, -size * 0.68),
		point + Vector2(2, -2), point + Vector2(size, 0), point + Vector2(2, 2),
		point + Vector2(0, size * 0.68), point + Vector2(-2, 2),
	])
	draw_colored_polygon(diamond, ink)

func _facing(point: Vector2) -> Vector2:
	return Vector2(point.x * direction, point.y)

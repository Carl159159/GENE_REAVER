extends Node2D

const HeaderFlow := preload("res://assets/environments/lab/isolation_well/header_flow.gdshader")
const GAUGES: Array[Vector2] = [Vector2(965.5, 47.5), Vector2(1030, 47)]
const DIAL_FACE := Color("#c9e6f7")
const DIAL_INK := Color("#17324c")

@onready var _header: TextureRect = $"../TopFrame"

var _hose: ShaderMaterial
var _time := 0.0
var _flow := 0.0
var _bubble_clock := 0.0
var _pressure := 0.0
var _running_load := false

func _ready() -> void:
	_hose = ShaderMaterial.new()
	_hose.shader = HeaderFlow
	_header.material = _hose

func set_working(active: bool) -> void:
	_running_load = active

func _process(delta: float) -> void:
	_time += delta
	_pressure = move_toward(_pressure, 1.0 if _running_load else 0.0, delta * 1.15)
	_flow = fmod(_flow + delta * (0.54 + 0.55 * _pressure), 1.5)
	_bubble_clock = fmod(_bubble_clock + delta * (0.58 + _pressure * 0.4), 1.0)
	_hose.set_shader_parameter("flow_phase", _flow - 0.22)
	_hose.set_shader_parameter("pressure", _pressure)
	queue_redraw()

func _draw() -> void:
	for index in GAUGES.size():
		var resistance := sin(_time * (2.0 + index * 0.53) + index * 1.7)
		var valve := sin(_time * (4.9 + index) + index)
		var reading := 0.35 + resistance * 0.17 + valve * 0.032 + _pressure * (0.39 + index * 0.05)
		_draw_dial(GAUGES[index], reading)
	draw_set_transform(Vector2.ZERO)
	_draw_coolant()

func _draw_dial(center: Vector2, reading: float) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, 0.52))
	draw_circle(Vector2.ZERO, 22.1, DIAL_FACE, true, -1.0, true)
	draw_arc(Vector2.ZERO, 21.1, 0, TAU, 32, Color("#9fbfd3"), 1.1, true)
	for index in 7:
		var tick := Vector2.from_angle(deg_to_rad(151.0 + index * 37.0))
		draw_line(tick * (15.0 if index % 3 == 0 else 17.0), tick * 20.0, DIAL_INK, 1.45, true)
	var direction := Vector2.from_angle(deg_to_rad(151.0 + 222.0 * reading))
	draw_line(-direction * 5.0, direction * 16.4, DIAL_INK, 3.1, true)
	draw_line(direction * 9.0, direction * 18.0, Color("#346883").lerp(Color("#ac5e7a"), _pressure), 1.45, true)
	draw_circle(Vector2.ZERO, 3.4, DIAL_INK, true, -1.0, true)

func _draw_coolant() -> void:
	var left := 204.0
	var right := 235.0
	var bottom := 166.0
	var glass := PackedVector2Array([Vector2(left, 149), Vector2(right, 149),
		Vector2(right, bottom), Vector2(left, bottom)])
	draw_colored_polygon(glass, Color("#377128"))
	var fill := PackedVector2Array()
	for index in 8:
		var x := lerpf(left, right, index / 7.0)
		var surface := 152.0 + sin(index * 0.82 + _time * 6.4) * (1.0 + _pressure * 0.77)
		fill.append(Vector2(x, surface))
	fill.append(Vector2(right, bottom))
	fill.append(Vector2(left, bottom))
	var light := 0.5 + 0.5 * sin(_time * 2.3)
	draw_colored_polygon(fill, Color("#75d51e").lerp(Color("#a5ef47"), light * 0.73 + _pressure * 0.16))
	for index in 5:
		var age := fmod(_bubble_clock + index * 0.223, 1.0)
		var x := left + 3.5 + index * 5.9 + sin(age * 7.0 + index) * 1.4
		var y := bottom - 2.0 - 11.0 * age
		var radius := 1.25 + (index % 3) * 0.28
		draw_circle(Vector2(x, y), radius, Color(0.88, 1.0, 0.61, sin(age * PI) * 0.9), false, 1.1, true)
	draw_line(Vector2(206, 152.5), Vector2(206, 161.0), Color("#daf8999b"), 1.4, true)

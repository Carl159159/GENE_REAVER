@tool
extends Node2D

const SECTIONS := 18
const BASE_SOCKET := Vector2(163, -16)
const SKULL_SOCKET := Vector2(-24, -154)
const STEP: Array[float] = [-1.0, -0.65, -0.38, -0.35, 0.44, 0.47, 1.0]
const FUR: Array[Color] = [Color("#241f29"), Color("#302a35"), Color("#37313e"), Color("#49414f"),
	Color("#413947"), Color("#2c2632"), Color("#26222c")]
const PLUMAGE: Array[Color] = [Color("#222238"), Color("#35425b"), Color("#465573"), Color("#687a99"),
	Color("#5c6d8c"), Color("#39445c"), Color("#2b3046")]
const INK := Color("#16151f")

@onready var shoulder: Node2D = $"../body"
@onready var skull: Node2D = $"../head"

func _ready() -> void:
	process_priority = 5

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(shoulder) or not is_instance_valid(skull):
		return
	var start := to_local(shoulder.to_global(BASE_SOCKET))
	var tip := to_local(skull.to_global(SKULL_SOCKET))
	var spine := tip - start
	var reach := spine.length()
	var across := Vector2(-spine.y, spine.x) / maxf(reach, 1.0)
	var first := start + spine * 0.28 + across * minf(reach * 0.48, 62.0)
	var second := start + spine * 0.71 - across * (10.0 + skull.rotation * 26.0)
	var bands: Array[PackedVector2Array] = []
	var colors: Array[PackedColorArray] = []
	for edge: int in STEP.size():
		bands.append(PackedVector2Array())
		colors.append(PackedColorArray())
	for index: int in range(SECTIONS + 1):
		var progress := float(index) / SECTIONS
		var center := start.bezier_interpolate(first, second, tip, progress)
		var half_width := lerpf(46.0, 27.0, smoothstep(0.06, 0.89, progress))
		for edge: int in STEP.size():
			var point := center + across * half_width * STEP[edge]
			bands[edge].append(point)
			colors[edge].append(FUR[edge].lerp(PLUMAGE[edge], smoothstep(0.08, 0.94, progress)))
	for edge: int in range(STEP.size() - 1):
		for index: int in SECTIONS:
			draw_polygon(PackedVector2Array([bands[edge][index], bands[edge][index + 1],
				bands[edge + 1][index + 1], bands[edge + 1][index]]),
				PackedColorArray([colors[edge][index], colors[edge][index + 1],
				colors[edge + 1][index + 1], colors[edge + 1][index]]))
	draw_polyline(bands[0], INK, 5.1, true)
	draw_polyline(bands[-1], INK, 5.1, true)
	_draw_feathers(bands)

func _draw_feathers(bands: Array[PackedVector2Array]) -> void:
	for index in [8, 11, 14]:
		draw_colored_polygon(PackedVector2Array([bands[1][index], bands[3][index + 1],
			bands[1][index + 3]]), Color("#363d568a"))

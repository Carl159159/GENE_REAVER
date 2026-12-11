extends Node2D

const INK := Color("#101d2b")
const SHADE := Color("#24394b")
const STEEL := Color("#416579")
const EDGE := Color("#7496a2")
const LENS := Color("#64b8ad")

@export var show_deck_feed := false

func _draw() -> void:
	if show_deck_feed:
		_draw_conduit(Vector2(262, 24), Vector2(262, 48), Vector2(212, 37), Vector2(212, 80), 15.0)
		_joint(Rect2(249, 18, 26, 12))
		_joint(Rect2(200, 73, 24, 15))

	# The switch cable drops to its own gland, clear of the two support legs.
	_draw_conduit(Vector2(134, 36), Vector2(160, 35), Vector2(153, 72), Vector2(153, 98), 11.0)
	_joint(Rect2(132, 27, 12, 19))
	_joint(Rect2(143, 90, 20, 13))

	for leg in [PackedVector2Array([Vector2(41, 57), Vector2(60, 57), Vector2(52, 96), Vector2(27, 96)]),
			PackedVector2Array([Vector2(82, 57), Vector2(101, 57), Vector2(115, 96), Vector2(89, 96)])]:
		_plate(leg, SHADE)
	draw_line(Vector2(39, 86), Vector2(49, 63), STEEL, 3.0, true)
	draw_line(Vector2(98, 63), Vector2(107, 86), STEEL, 3.0, true)
	_joint(Rect2(23, 93, 96, 11))
	for x in [31.0, 111.0]:
		_bolt(Vector2(x, 98.0), 3.8)

	_plate(_bevel(Rect2(3, 3, 135, 58), 14), STEEL)
	_plate(_bevel(Rect2(19, 11, 102, 43), 11), SHADE)
	_plate(_bevel(Rect2(23, 14, 94, 37), 10), LENS)
	draw_line(Vector2(39, 17), Vector2(102, 17), Color("#91d1c7"), 2.2, true)
	draw_line(Vector2(37, 5.5), Vector2(110, 5.5), EDGE, 2.0, true)
	draw_line(Vector2(38, 49), Vector2(102, 49), Color("#3d877f"), 2.0, true)
	_bolt(Vector2(13, 33), 4.0)
	_bolt(Vector2(128, 33), 4.0)

func _draw_conduit(start: Vector2, handle_in: Vector2, handle_out: Vector2, end: Vector2, width: float) -> void:
	var line := PackedVector2Array()
	for step in 21:
		line.append(start.bezier_interpolate(handle_in, handle_out, end, step / 20.0))
	draw_polyline(line, INK, width + 4.0, true)
	draw_polyline(line, SHADE, width, true)
	for step in range(2, 20, 3):
		var normal := (line[step + 1] - line[step - 1]).normalized().orthogonal()
		draw_line(line[step] - normal * width * 0.38, line[step] + normal * width * 0.38, EDGE.darkened(0.24), 1.8, true)

func _joint(rect: Rect2) -> void:
	_plate(_bevel(rect, 3), STEEL)
	draw_line(rect.position + Vector2(4, 2), Vector2(rect.end.x - 4, rect.position.y + 2), EDGE, 1.4, true)

func _bolt(center: Vector2, radius: float) -> void:
	draw_circle(center, radius, INK, true, -1.0, true)
	draw_circle(center, radius - 1.4, EDGE, true, -1.0, true)
	draw_line(center - Vector2(1, 1), center + Vector2(1, 1), SHADE, 1.0, true)

func _plate(points: PackedVector2Array, color: Color) -> void:
	draw_colored_polygon(points, color)
	points.append(points[0])
	draw_polyline(points, INK, 3.0, true)

func _bevel(rect: Rect2, chamfer: float) -> PackedVector2Array:
	var left := rect.position.x
	var top := rect.position.y
	var right := rect.end.x
	var bottom := rect.end.y
	return PackedVector2Array([
		Vector2(left + chamfer, top), Vector2(right - chamfer, top),
		Vector2(right, top + chamfer), Vector2(right, bottom - chamfer),
		Vector2(right - chamfer, bottom), Vector2(left + chamfer, bottom),
		Vector2(left, bottom - chamfer), Vector2(left, top + chamfer),
	])

extends Node2D

const INK := Color("#18323b")
const CEL := Color("#a6d5ca")
const SHAPES := {
	"head": [[2, 8], [5, 5], [5, 1], [9, 4], [12, 2], [13, 7], [19, 9], [19, 13], [15, 15], [11, 14], [8, 19], [3, 16]],
	"fore": [[7, 2], [14, 2], [13, 9], [11, 14], [15, 16], [15, 19], [5, 19], [4, 16], [7, 11], [6, 7]],
	"coat": [[2, 3], [7, 5], [10, 2], [13, 5], [19, 3], [17, 10], [19, 16], [13, 15], [10, 19], [7, 15], [2, 16], [4, 10]],
	"hind": [[4, 2], [12, 2], [17, 6], [17, 10], [12, 13], [12, 16], [17, 17], [17, 19], [8, 19], [7, 15], [10, 10], [5, 8]],
	"tail": [[2, 17], [2, 14], [8, 12], [12, 8], [12, 4], [10, 1], [15, 2], [18, 6], [17, 11], [13, 15], [7, 18]],
	"shell": [[1, 14], [2, 9], [5, 5], [10, 3], [15, 5], [18, 9], [19, 14], [14, 17], [6, 17]],
	"torso": [[1, 8], [5, 4], [9, 5], [16, 4], [19, 7], [19, 13], [15, 16], [11, 14], [7, 16], [3, 14]],
}

var kind := ""

func _draw() -> void:
	if kind.is_empty():
		for origin: Vector2 in [Vector2(2, 2), Vector2(11, 2), Vector2(2, 11), Vector2(11, 11)]:
			draw_rect(Rect2(origin, Vector2(7, 7)), INK)
			draw_rect(Rect2(origin + Vector2.ONE, Vector2(5, 5)), CEL)
		return
	var outline := PackedVector2Array()
	for point: Array in SHAPES[kind]:
		outline.append(Vector2(point[0], point[1]))
	draw_colored_polygon(outline, CEL)
	outline.append(outline[0])
	draw_polyline(outline, INK, 1.6, true)
	match kind:
		"head":
			draw_circle(Vector2(11, 8), 1.25, INK, true, -1, true)
		"coat":
			for x in [6, 10, 14]:
				draw_line(Vector2(x, 7), Vector2(x - 2, 12), INK, 1.4, true)
		"shell":
			for x in [5, 10, 15]:
				draw_line(Vector2(10, 15), Vector2(x, 8), INK, 1.2, true)
		"torso":
			draw_line(Vector2(5, 9), Vector2(15, 9), INK, 1.4, true)
			for x in [7, 10, 13]:
				draw_line(Vector2(x, 7), Vector2(x, 12), INK, 1.2, true)

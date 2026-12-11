extends Node2D

var kind := "forest"
const INK := Color("#172d38")
const CEL := Color("#2a7c69")

func _draw() -> void:
	var steel := PackedVector2Array([Vector2(1, 0), Vector2(10, 0), Vector2(13, 3),
		Vector2(13, 10), Vector2(10, 13), Vector2(1, 13), Vector2(-1, 11), Vector2(-1, 2)])
	draw_colored_polygon(steel, INK)
	draw_rect(Rect2(1, 2, 10, 8), Color("#9dcfbd"))
	draw_line(Vector2(1, 1), Vector2(10, 1), Color("#d4fff0"))
	draw_set_transform(Vector2(2, 2), 0, Vector2(0.68, 0.68))
	match kind:
		"forest":
			draw_colored_polygon(PackedVector2Array([Vector2(6, 0), Vector2(12, 10), Vector2(8, 10),
				Vector2(8, 13), Vector2(4, 13), Vector2(4, 10), Vector2(0, 10)]), CEL)
		"wetland":
			for y in [3, 8]:
				draw_polyline(PackedVector2Array([Vector2(0, y), Vector2(3, y + 2), Vector2(6, y),
					Vector2(9, y + 2), Vector2(12, y)]), INK, 1.4, true)
		"desert":
			draw_circle(Vector2(9, 3), 2.0, INK)
			draw_polyline(PackedVector2Array([Vector2(0, 11), Vector2(5, 5), Vector2(12, 11)]), INK, 1.4, true)
		"cold":
			for angle in range(3):
				var arm := Vector2.from_angle(angle * PI / 3.0) * 5.0
				draw_line(Vector2(6, 6) - arm, Vector2(6, 6) + arm, INK, 1.4, true)
		"grassland":
			draw_line(Vector2(6, 12), Vector2(6, 1), INK, 1.3, true)
			draw_polyline(PackedVector2Array([Vector2(1, 3), Vector2(6, 10), Vector2(11, 4)]), INK, 1.4, true)

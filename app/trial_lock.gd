extends Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0c182964"))
	var center := size * Vector2(0.5, 0.52)
	draw_circle(center, 30, Color("#10283de9"))
	draw_arc(center, 30, 0, TAU, 36, Color("#7296a5"), 2.0, true)
	draw_arc(center + Vector2(0, -7), 9, PI, TAU, 16, Color("#c1dbdb"), 4.0, true)
	draw_rect(Rect2(center + Vector2(-12, -7), Vector2(24, 21)), Color("#b0c9cd"))
	draw_circle(center + Vector2(0, 1), 3.2, Color("#15283b"))
	draw_line(center + Vector2(0, 1), center + Vector2(0, 7), Color("#15283b"), 2.5, true)

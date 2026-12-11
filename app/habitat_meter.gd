extends Range

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	value_changed.connect(func(_points: float) -> void: queue_redraw())
	resized.connect(queue_redraw)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#142536"))
	draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color("#5a8793"))
	var width := (size.x - 8) / max_value
	for index in int(max_value):
		var lit := index < value
		var socket := Rect2(4 + index * width, 2, width - 2, size.y - 4)
		draw_rect(socket, Color("#1d7b72") if lit else Color("#253d4c"))
		draw_rect(Rect2(socket.position, Vector2(socket.size.x, 2)), Color("#86ebcf") if lit else Color("#42616f"))

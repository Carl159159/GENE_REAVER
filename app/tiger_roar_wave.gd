extends Node2D

var age := 0.0

func _draw() -> void:
	var gust := smoothstep(0.01, 0.07, age) * (1.0 - smoothstep(0.24, 0.43, age))
	if gust > 0.0:
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(56, -33), Vector2(92, -30),
			Vector2(63, 26), Vector2(36, 20)]), Color(0.48, 0.83, 1.0, gust * 0.14))
	for index in 3:
		var elapsed := age - index * 0.115
		if elapsed < 0.0 or elapsed >= 0.69:
			continue
		var progress := elapsed / 0.69
		var radius := Vector2(9.0, 22.0).lerp(Vector2(33.0, 88.0), progress)
		var center := Vector2(3.0 + 111.0 * progress, -12.0 * progress)
		var opacity := smoothstep(0.0, 0.035, elapsed) * (1.0 - progress)
		var rim_points := PackedVector2Array()
		for segment in 33:
			var angle := lerpf(-1.32, 1.32, segment / 32.0)
			rim_points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
		draw_polyline(rim_points, Color(0.25, 0.78, 0.96, opacity * 0.34), 14.0 - 6.0 * progress, true)
		draw_polyline(rim_points, Color(0.62, 0.92, 1.0, opacity * 0.66), 7.0 - 3.7 * progress, true)
		draw_polyline(rim_points, Color(0.91, 1.0, 1.0, opacity), 3.8 - 2.1 * progress, true)
	for index in 13:
		var progress := age / (0.61 + (index % 4) * 0.07)
		if progress >= 1.0:
			continue
		var push := smoothstep(0.0, 1.0, progress)
		var side := (float(index) - 6.0) / 6.0
		var point := Vector2(17.0 + (90.0 + (index % 5) * 14.0) * push, side * (7.0 + 66.0 * push))
		draw_line(point, point + Vector2(9.0, side * 5.0), Color(0.73, 0.94, 0.99, (1.0 - progress) * 0.55), 1.6, true)

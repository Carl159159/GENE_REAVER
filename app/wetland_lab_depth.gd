extends Node2D

enum Detail { DISTANT_LIGHT, CONTACT_SHADOW, WEAR }
@export var detail := Detail.DISTANT_LIGHT

func _draw() -> void:
	match detail:
		Detail.DISTANT_LIGHT:
			draw_polyline(PackedVector2Array([
				Vector2(418, 247), Vector2(431, 249), Vector2(438, 248), Vector2(454, 251),
			]), Color("#83a5b151"), 2.0, true)
			draw_line(Vector2(459, 252), Vector2(469, 253), Color("#7698a344"), 1.0, true)
		Detail.CONTACT_SHADOW:
			draw_set_transform(Vector2(621, 502), 0.0, Vector2(1.0, 0.049))
			draw_circle(Vector2.ZERO, 225, Color("#08132124"), true, -1.0, true)
			draw_circle(Vector2.ZERO, 199, Color("#08132135"), true, -1.0, true)
			draw_circle(Vector2.ZERO, 171, Color("#0813212a"), true, -1.0, true)
		Detail.WEAR:
			var worn := Color("#a9c4cb9c")
			var seal := Color("#7e6670")
			draw_polyline(PackedVector2Array([Vector2(31, 247), Vector2(35, 251), Vector2(34, 255)]), worn, 2, true)
			draw_line(Vector2(43, 246), Vector2(47, 250), worn, 1.25, true)
			draw_line(Vector2(970, 227), Vector2(977, 221), worn, 1.6, true)
			draw_line(Vector2(974, 232), Vector2(981, 227), worn, 1.2, true)
			draw_polyline(PackedVector2Array([Vector2(387, 548), Vector2(393, 547), Vector2(404, 548)]), worn, 1.6, true)
			draw_line(Vector2(410, 548), Vector2(415, 548), worn, 1.1, true)
			draw_line(Vector2(1035, 418), Vector2(1051, 418), seal, 2.1, true)

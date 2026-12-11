extends Control

var habitat := "forest"
var loadout: Dictionary = {}
var show_player := true
var show_opponent := false
var player_alive := true
var enemy_alive := true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	if size.x < 1.0 or size.y < 1.0:
		return
	if habitat == "lab":
		_station()
		return
	var snowy := habitat == "snow"
	var sky := Color("#829ca7") if snowy else Color("#778a72")
	var soil := Color("#c1d4d8") if snowy else Color("#77634a")
	draw_set_transform(Vector2.ZERO, 0.0, size / Vector2(1000, 400))
	draw_rect(Rect2(0, 0, 1000, 400), sky)
	draw_circle(Vector2(790, 90), 46.0, Color("#d5ddd0") if snowy else Color("#deb77d"), true, -1.0, true)
	_poly([0, 219, 96, 141, 165, 173, 247, 125, 348, 189, 503, 102, 646, 198,
		735, 150, 810, 189, 910, 109, 1000, 174, 1000, 328, 0, 328],
		Color("#637d8b") if snowy else Color("#5d745f"))
	_poly([0, 258, 106, 218, 214, 245, 350, 187, 465, 245, 571, 208,
		696, 263, 849, 200, 1000, 237, 1000, 345, 0, 345],
		Color("#68838b") if snowy else Color("#425e50"))
	var random := RandomNumberGenerator.new()
	random.seed = 7041
	for index in range(24):
		var x := index * 44.0 + random.randf_range(-17.0, 17.0)
		var base := random.randf_range(272.0, 300.0)
		var height := random.randf_range(51.0, 135.0)
		var w := height * 0.25
		_poly([x - 3, base - height * 0.9, x + 3, base - height * 0.9,
			x + 4, base + 4, x - 4, base + 4], Color("#334539"))
		_poly([x, base - height, x - w, base - 14, x + w, base - 14],
			Color("#476369") if snowy else Color("#324d41"))
		if snowy:
			_poly([x, base - height, x - w * 0.72, base - 31, x - 2, base - 41,
				x + w * 0.82, base - 27], Color("#a3bdc1"))
	_oval(Vector2(520, 530), Vector2(679, 274), soil)
	_oval(Vector2(520, 540), Vector2(677, 238), Color("#d4e2df") if snowy else Color("#8c7353"))
	for index in range(75):
		var pos := Vector2(random.randf_range(9, 991), random.randf_range(302, 392))
		var radius := Vector2(random.randf_range(2, 11), random.randf_range(1, 3))
		_oval(pos, radius, Color("#abcbcd") if snowy else Color("#a78a5e"))
	_poly([0, 289, 35, 254, 102, 243, 141, 256, 154, 292, 186, 310, 0, 330],
		Color("#7b949a") if snowy else Color("#586456"))
	_poly([0, 283, 43, 251, 101, 242, 140, 257, 111, 268, 68, 265, 25, 289],
		Color("#d9e8e6") if snowy else Color("#83947a"))

	var dog_center := Vector2(270, 322) if show_opponent else Vector2(490, 321)
	var dog_tint := Color.WHITE if player_alive else Color("#8a8a8a")
	draw_set_transform(dog_center * size / Vector2(1000, 400), 0.0,
		size / Vector2(1000, 400) * (1.35 if not show_opponent else 1.12))
	if show_player:
		_dog(dog_tint)
	if show_opponent:
		draw_set_transform(Vector2(731, 322) * size / Vector2(1000, 400), 0.0, size / Vector2(1000, 400) * 1.1)
		_opponent(snowy, Color.WHITE if enemy_alive else Color("#737a73"))
	draw_set_transform(Vector2.ZERO)

func _station() -> void:
	var scale_factor := size / Vector2(1000, 400)
	draw_set_transform(Vector2.ZERO, 0.0, scale_factor)
	draw_rect(Rect2(0, 0, 1000, 400), Color("#30483e"))
	draw_rect(Rect2(0, 0, 1000, 25), Color("#20352d"))
	draw_rect(Rect2(73, 35, 854, 202), Color("#859482"))
	_poly([74, 197, 180, 114, 315, 173, 525, 104, 692, 163, 791, 106, 927, 177, 927, 235, 74, 235],
		Color("#567568"))
	for x in [73, 350, 650, 917]:
		draw_rect(Rect2(x, 35, 12, 205), Color("#344f44"))
	draw_rect(Rect2(0, 233, 1000, 20), Color("#263c31"))
	_oval(Vector2(509, 331), Vector2(336, 43), Color("#21372e"))
	_oval(Vector2(506, 318), Vector2(318, 42), Color("#879784"))
	_oval(Vector2(506, 311), Vector2(299, 30), Color("#abb39a"))
	draw_set_transform(Vector2(503, 311) * scale_factor, 0.0, scale_factor * 1.51)
	_dog(Color.WHITE)
	draw_set_transform(Vector2.ZERO)

func _dog(tint: Color) -> void:
	var dark := Color("#382b27") * tint
	var rust := Color("#b86743") * tint
	var cream := Color("#e9cba4") * tint
	var teal := Color("#367467") * tint
	var coat: String = loadout.get("coat", "")
	var hind: String = loadout.get("hind", "")
	_oval(Vector2(0, 7), Vector2(118, 15), Color(0.12, 0.18, 0.15, 0.29))
	_poly([-51, -67, -93, -92, -106, -116, -96, -123, -83, -101, -48, -94], dark)
	_poly([-53, -72, -91, -95, -101, -114, -96, -115, -85, -98, -48, -88], rust)
	_poly([-65, -65, -39, -57, -44, -18, -61, -7, -78, -7, -80, -18, -70, -26], dark)
	_poly([31, -71, 55, -70, 57, -23, 62, -9, 41, -6, 37, -17], dark)
	_oval(Vector2(-13, -74), Vector2(74, 40), dark)
	_oval(Vector2(-14, -75), Vector2(69, 36), cream if coat == "winter" else rust)
	_oval(Vector2(24, -67), Vector2(30, 26), cream)
	_poly([-66, -71, -39, -64, -46, -33, -59, -22, -57, -7, -74, 0,
		-96, -1, -98, -12, -81, -24, -76, -42], dark)
	_poly([-64, -66, -44, -64, -50, -34, -66, -19, -61, -7, -91, -6, -94, -11, -77, -24], rust)
	_poly([23, -67, 49, -68, 45, -31, 47, -14, 57, -9, 53, 2, 26, 2, 22, -10, 23, -34], dark)
	_poly([29, -61, 44, -62, 40, -35, 42, -12, 50, -8, 50, -3, 29, -3, 27, -12], cream)
	if hind == "grip" or hind == "snowfoot":
		var paw_color := Color("#73a39a") if hind == "grip" else Color("#dbe6db")
		_oval(Vector2(-80, -4), Vector2(23, 10), dark)
		for digit in range(4):
			_oval(Vector2(-93 + digit * 8, -3), Vector2(5, 7), paw_color)
	match coat:
		"shell":
			_oval(Vector2(-30, -89), Vector2(62, 38), dark)
			_oval(Vector2(-31, -90), Vector2(57, 33), Color("#526d52") * tint)
			_poly([-70, -91, -52, -110, -25, -109, -14, -93, -28, -73, -54, -76], Color("#758260") * tint)
			_poly([-15, -111, 11, -110, 25, -97, 17, -76, -5, -70, -21, -90], Color("#8b8e5e") * tint)
		"leaf":
			for index in range(6):
				var x := -78 + index * 20
				_poly([x, -70, x - 11, -103, x + 11, -121, x + 18, -95, x + 8, -75],
					Color("#637949").lerp(Color("#af8258"), index / 6.0) * tint)
		"winter":
			for index in range(5):
				_oval(Vector2(-64 + index * 22, -85), Vector2(22, 24), Color("#eef0df") * tint)
	if loadout.get("fore") == "grasp":
		_poly([30, -51, 48, -41, 78, -58, 94, -62, 84, -41,
			56, -17, 37, -20, 25, -36], dark)
		_poly([32, -44, 50, -35, 80, -54, 87, -55, 78, -42,
			53, -22, 39, -25, 30, -36], Color("#8ca684") * tint)
		_poly([48, -35, 50, -43, 56, -39], cream)
		_poly([57, -39, 60, -48, 65, -43], cream)
		_poly([66, -43, 69, -53, 74, -48], cream)
	_oval(Vector2(47, -99), Vector2(33, 39), dark)
	_oval(Vector2(47, -100), Vector2(28, 34), cream)
	_poly([19, -91, 68, -86, 64, -77, 23, -81], teal)
	_oval(Vector2(58, -79), Vector2(5, 6), Color("#e6b76b") * tint)
	_oval(Vector2(74, -120), Vector2(35, 28), dark)
	_oval(Vector2(74, -122), Vector2(31, 23), rust)
	_oval(Vector2(98, -112), Vector2(29, 16), dark)
	_oval(Vector2(98, -112), Vector2(24, 12), cream)
	_oval(Vector2(117, -118), Vector2(10, 7), dark)
	_poly([55, -137, 73, -140, 71, -113, 56, -97, 44, -107, 44, -127], dark)
	_poly([55, -134, 68, -137, 66, -114, 55, -105, 49, -112, 49, -127], Color("#814a39") * tint)
	_oval(Vector2(87, -127), Vector2(5, 5.6), dark)
	_oval(Vector2(88, -129), Vector2(1.8, 1.8), Color("#f7efd4"))

func _opponent(snowy: bool, tint: Color) -> void:
	var edge := Color("#2f433b") * tint
	_oval(Vector2(0, 7), Vector2(115, 15), Color(0.12, 0.18, 0.15, 0.29))
	if snowy:
		var fluff := Color("#d9e1d7") * tint
		var shade := Color("#8aadae") * tint
		_oval(Vector2(61, -73), Vector2(37, 37), shade)
		_oval(Vector2(12, -67), Vector2(84, 55), edge)
		_oval(Vector2(12, -70), Vector2(79, 49), fluff)
		_oval(Vector2(36, -31), Vector2(39, 29), shade)
		_oval(Vector2(24, -6), Vector2(43, 13), edge)
		_oval(Vector2(20, -8), Vector2(41, 9), fluff)
		_oval(Vector2(-54, -92), Vector2(36, 34), edge)
		_oval(Vector2(-54, -94), Vector2(32, 30), fluff)
		_poly([-66, -109, -81, -158, -77, -185, -66, -186, -47, -132, -47, -106], edge)
		_poly([-66, -116, -76, -159, -74, -178, -68, -181, -52, -134, -51, -111], shade)
		_poly([-50, -110, -46, -174, -37, -190, -27, -181, -32, -131, -37, -105], edge)
		_poly([-45, -118, -40, -172, -36, -183, -32, -179, -36, -133, -40, -113], fluff)
		_oval(Vector2(-71, -96), Vector2(5, 6), edge)
	else:
		var leaf := Color("#9b975c") * tint
		var green := Color("#617956") * tint
		for index in range(3):
			var x := -49 + index * 43
			_poly([x, -69, x + 18, -70, x + 27, -38, x + 45, -12, x + 35, 1,
				x + 19, -6, x + 9, -36, x - 11, -54], edge)
			_poly([x + 3, -65, x + 14, -65, x + 22, -36, x + 36, -9, x + 31, -5,
				x + 23, -9, x + 13, -38], green)
		_oval(Vector2(6, -73), Vector2(86, 40), edge)
		_oval(Vector2(9, -76), Vector2(79, 34), green)
		_poly([-51, -82, -28, -114, 32, -119, 85, -88, 77, -68, 8, -60], leaf)
		_poly([-31, -91, 26, -105, 73, -86, 14, -73], Color("#b1a879") * tint)
		_oval(Vector2(-71, -73), Vector2(38, 27), edge)
		_oval(Vector2(-72, -74), Vector2(32, 22), green)
		_poly([-74, -88, -85, -116, -108, -126, -98, -111, -83, -85], edge)
		_oval(Vector2(-88, -79), Vector2(5, 5), Color("#eedc9d") * tint)

func _oval(center: Vector2, radii: Vector2, color: Color) -> void:
	var vertices := PackedVector2Array()
	for index in range(30):
		var angle := TAU * float(index) / 30.0
		vertices.append(center + Vector2(cos(angle), sin(angle)) * radii)
	draw_colored_polygon(vertices, color)

func _poly(coordinates: Array, color: Color) -> void:
	var vertices := PackedVector2Array()
	for index in range(0, coordinates.size(), 2):
		vertices.append(Vector2(coordinates[index], coordinates[index + 1]))
	draw_colored_polygon(vertices, color)

extends Node2D

const PUFF := preload("res://assets/environments/lab/isolation_well/mutation/steam_2.png")
const AIR := preload("res://assets/environments/lab/isolation_well/mutation/valve_hiss.wav")
const JOINTS: Array[Vector2] = [Vector2(288, 484), Vector2(1243, 477)]
const DRIFT: Array[Vector2] = [Vector2(0.52, -0.94), Vector2(-0.91, -0.66)]
const RACK_LAMPS := [Vector2(81, 179), Vector2(98, 179), Vector2(115, 179)]
const PUFF_LIFETIME := 0.90
const BURST_LENGTH := 1.16

var remaining := 0.0
var age := BURST_LENGTH
var elapsed := 0.0
var joint := 1
var puffs: Array[Sprite2D] = []
var hiss: AudioStreamPlayer2D

func _ready() -> void:
	for index in 3:
		var puff := Sprite2D.new()
		puff.texture = PUFF
		puff.hide()
		add_child(puff)
		puffs.append(puff)
	hiss = AudioStreamPlayer2D.new()
	hiss.bus = &"Effects"
	hiss.stream = AIR
	hiss.volume_db = -22.0
	hiss.max_distance = 1900
	add_child(hiss)
	set_process(false)

func set_enabled(enabled: bool) -> void:
	if enabled == is_processing():
		return
	remaining = 1.05
	age = BURST_LENGTH
	for puff in puffs:
		puff.hide()
	hiss.stop()
	set_process(enabled)
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	remaining -= delta
	age += delta
	if remaining <= 0.0:
		remaining = randf_range(4.2, 5.8)
		joint = (joint + 1) % JOINTS.size()
		age = 0.0
		hiss.position = JOINTS[joint]
		hiss.pitch_scale = 0.95 if joint == 0 else 1.05
		hiss.play()
	for index in puffs.size():
		var puff := puffs[index]
		var life := (age - index * 0.12) / PUFF_LIFETIME
		puff.visible = life >= 0.0 and life < 1.0
		if not puff.visible:
			continue
		var travel := DRIFT[joint] * (11.0 + 45.0 * life)
		var spread := Vector2(-DRIFT[joint].y, DRIFT[joint].x) * (index - 1) * (3.0 + life * 9.0)
		puff.position = JOINTS[joint] + travel + spread
		puff.scale = Vector2.ONE * (24.0 + life * 42.0) / PUFF.get_width()
		puff.rotation = (index - 1) * 0.31
		puff.modulate = Color(0.82, 0.93, 0.99, sin(life * PI) * 0.69)
	queue_redraw()

func _draw() -> void:
	var valve_turn := smoothstep(0.0, 0.23, age) * (1.0 - smoothstep(0.57, BURST_LENGTH, age))
	for index in JOINTS.size():
		var socket: Vector2 = JOINTS[index]
		var turn := valve_turn if joint == index else 0.0
		draw_circle(socket, 7.6, Color("#11243a"), true, -1.0, true)
		draw_arc(socket, 5.7, 0.0, TAU, 20, Color("#6e99af"), 1.4, true)
		for spoke in 3:
			var radial := Vector2.from_angle(turn * 1.07 + spoke * TAU / 3)
			draw_line(socket, socket + radial * 4.5, Color("#8fb8c5"), 1.3, true)
		if turn > 0.0:
			draw_arc(socket, 8.3, 0.0, TAU, 20, Color("#a3e7dfaa") * Color(1, 1, 1, turn), 1, true)
	for index in RACK_LAMPS.size():
		var phase := fmod(elapsed / 2.9 + 1.0 - index * 0.11, 1.0)
		var light := pow(0.5 + 0.5 * cos(phase * TAU), 3.0) if is_processing() else 0.0
		draw_circle(RACK_LAMPS[index], 4.3, Color(0.76, 1.0, 0.90, light * 0.74), true, -1.0, true)

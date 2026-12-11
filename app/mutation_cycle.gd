extends Node2D

signal transformed
signal phase_changed(phase: int)
signal specimen_visibility_changed(show_specimen: bool)
signal finished

enum Phase { READY, LOWERING, SEALED, FITTING, VENTING, RAISING, OPEN }

const Canine = preload("res://assets/creatures/dog/base/frame_0/rigged_canine.gd")
const HOOD := preload("res://assets/environments/lab/isolation_well/mutation/chamber_hood_cel.png")
const HOOD_SHADER := preload("res://assets/environments/lab/isolation_well/mutation/chamber_hood.gdshader")
const STEAM := preload("res://assets/environments/lab/isolation_well/mutation/steam_2.png")
const LOWER_SOUND := preload("res://assets/environments/lab/isolation_well/mutation/hood_lower_mechanical.wav")
const SEAT_SOUND := preload("res://assets/environments/lab/isolation_well/mutation/hood_seat_metal.wav")
const RETRACT_SOUND := preload("res://assets/environments/lab/isolation_well/mutation/hood_retract_quiet.wav")
const LOCK_SOUND := preload("res://assets/environments/lab/isolation_well/mutation/chamber_lock.wav")
const CHAMBER_SOUND := preload("res://assets/environments/lab/isolation_well/mutation/chamber_pressure_fit.wav")
const VENT_SOUND := preload("res://assets/environments/lab/isolation_well/mutation/valve_hiss.wav")

const HOOD_SIZE := Vector2(686, 345)
const HOOD_X := 279.0
const HOOD_LAYER := 6
const PARKED_Y := -138.0
const SEATED_Y := 177.0
const LOWER := 0.39
const SEAL := 1.65
const CHARGE := 1.86
const TRANSFORM := 2.40
const VENT := 2.99
const PRESSURE_PULSE_AT := CHARGE + 0.12
const FIT_PULSE_AT := TRANSFORM - 0.04
const RELEASE_PULSE_AT := CHARGE + 0.83
const LIFT := 3.61
const OPEN := 4.71
const END := 4.96
const INK := Color("#0f2138")
const STEEL := Color("#426987")
const EDGE := Color("#a3bac7")
const MINT := Color("#a8f1d9")

@onready var _lab_view: Control = get_parent()

var show_readouts := false
var clock := 0.0
var stage := Phase.READY
var rig: Canine
var guides: Node2D
var hood: Sprite2D
var lamps: Node2D
var readouts: Node2D
var steam: Array[Sprite2D] = []
var drive_speaker: AudioStreamPlayer
var event_speaker: AudioStreamPlayer
var swap_done := false
var _view_origin := Vector2.ZERO
var _view_scale := Vector2.ONE
var _hood_surface: ShaderMaterial

func _ready() -> void:
	set_process(false)
	guides = Node2D.new()
	guides.name = "HoodLift"
	guides.z_index = 1
	add_child(guides)
	guides.draw.connect(_draw_guides)

	hood = Sprite2D.new()
	hood.name = "ChamberHood"
	hood.centered = false
	hood.texture = HOOD
	_hood_surface = ShaderMaterial.new()
	_hood_surface.shader = HOOD_SHADER
	hood.material = _hood_surface
	hood.scale = HOOD_SIZE / HOOD.get_size()
	hood.position = Vector2(HOOD_X, PARKED_Y)
	hood.z_index = HOOD_LAYER
	add_child(hood)

	lamps = Node2D.new()
	lamps.z_index = HOOD_LAYER
	add_child(lamps)
	lamps.draw.connect(_draw_hood_lamps)

	readouts = Node2D.new()
	readouts.z_index = 7
	add_child(readouts)
	readouts.draw.connect(_draw_readouts)

	for index in 6:
		var puff := Sprite2D.new()
		puff.texture = STEAM
		puff.z_index = HOOD_LAYER
		puff.hide()
		add_child(puff)
		steam.append(puff)

	drive_speaker = AudioStreamPlayer.new()
	drive_speaker.bus = &"Effects"
	drive_speaker.name = "MachineDrive"
	add_child(drive_speaker)
	event_speaker = AudioStreamPlayer.new()
	event_speaker.bus = &"Effects"
	event_speaker.name = "ChamberCues"
	add_child(event_speaker)

func play(specimen: Canine) -> void:
	rig = specimen
	rig.set_idle_enabled(false)
	_view_origin = _lab_view.position
	_view_scale = _lab_view.scale
	clock = 0.0
	stage = Phase.READY
	swap_done = false
	_pose()
	phase_changed.emit(stage)
	set_process(true)

func _process(delta: float) -> void:
	var previous := clock
	clock = minf(clock + delta, END)
	_pose()
	if previous < LOWER and clock >= LOWER:
		_sound(drive_speaker, LOWER_SOUND, -8.0, 1.0)
	if previous < SEAL and clock >= SEAL:
		_sound(event_speaker, SEAT_SOUND, -7.0, 1.0)
	if previous < CHARGE and clock >= CHARGE:
		_sound(drive_speaker, CHAMBER_SOUND, -10.0, 1.0)
	if not swap_done and clock >= TRANSFORM:
		swap_done = true
		transformed.emit()
	if previous < VENT and clock >= VENT:
		_sound(event_speaker, VENT_SOUND, -13.0, 0.86)
	if previous < LIFT and clock >= LIFT:
		_sound(drive_speaker, RETRACT_SOUND, -17.0, 1.0)
	if previous < OPEN and clock >= OPEN:
		_sound(event_speaker, LOCK_SOUND, -20.0, 1.13)
	if clock >= END:
		set_process(false)
		drive_speaker.stop()
		event_speaker.stop()
		_lab_view.position = _view_origin
		_lab_view.scale = _view_scale
		rig.set_idle_enabled(true)
		finished.emit()

func _sound(speaker: AudioStreamPlayer, stream: AudioStream, volume: float, pitch: float) -> void:
	speaker.stop()
	speaker.stream = stream
	speaker.volume_db = volume
	speaker.pitch_scale = pitch
	speaker.play()

func _shake_view() -> void:
	var descent := smoothstep(LOWER, LOWER + 0.18, clock) * (1.0 - smoothstep(SEAL - 0.17, SEAL, clock))
	var ascent := smoothstep(LIFT, LIFT + 0.20, clock) * (1.0 - smoothstep(OPEN - 0.18, OPEN, clock))
	var engine := smoothstep(CHARGE, CHARGE + 0.15, clock) * (1.0 - smoothstep(VENT - 0.20, VENT, clock))
	var bump := _impact(SEAL) + _impact(TRANSFORM) * 0.58 + _impact(OPEN) * 0.40
	var vibration := (descent + ascent) * 0.87 + engine * 1.17
	var shift := Vector2(
		vibration * (sin(clock * 57.0) * 0.72 + sin(clock * 99.0 + 0.84) * 0.28) + bump * sin(clock * 90.0) * 1.1,
		vibration * (sin(clock * 74.0) * 0.93 + sin(clock * 121.0) * 0.15) + bump * cos(clock * 94.0) * 2.7)
	var zoom := 1.0 + vibration * 0.0039 + bump * 0.008
	var center := _lab_view.size * 0.5 - _lab_view.pivot_offset
	_lab_view.scale = _view_scale * zoom
	_lab_view.position = _view_origin + shift - center * _view_scale * (zoom - 1.0)

func _impact(at: float) -> float:
	var age := clock - at
	return exp(-age * 19.0) * smoothstep(0.0, 0.022, age) if age >= 0.0 else 0.0

func _hood_y(time: float) -> float:
	var release := sin(PI * clampf(time / LOWER, 0, 1)) if time < LOWER else 0.0
	var travel := smoothstep(LOWER, SEAL, time) - smoothstep(LIFT, OPEN, time)
	var seated_for := maxf(0.0, time - SEAL)
	var settle := sin(seated_for * 38) * exp(-seated_for * 18.0) * 4.2
	return lerpf(PARKED_Y, SEATED_Y, travel) - release * 3.0 + settle

func _pose() -> void:
	_shake_view()
	hood.position.y = _hood_y(clock)
	_update_hood_surface()
	var crouch := smoothstep(0.10, SEAL, clock) * (1.0 - smoothstep(LIFT, OPEN, clock))
	rig.shift = Vector2(-1.5, 6.0) * crouch
	rig.tilt = 2.0 * crouch
	rig.apply_pose()
	rig.visible = clock < SEAL or clock >= LIFT
	specimen_visibility_changed.emit(rig.visible)
	for index in steam.size():
		var puff := steam[index]
		var delay := floori(index / 2.0) * 0.09
		var age := (clock - VENT - delay) / 0.75
		puff.visible = age > 0.0 and age < 1.0
		if not puff.visible:
			continue
		var side := -1.0 if index % 2 == 0 else 1.0
		puff.position = Vector2(HOOD_X + HOOD_SIZE.x * 0.5 + side * (HOOD_SIZE.x * 0.462 + 54 * age),
			_hood_y(VENT + delay) + HOOD_SIZE.y * 0.73 - 39 * age)
		puff.scale = Vector2.ONE * (29 + 55 * age) / STEAM.get_width()
		puff.rotation = side * (-0.24 + age * 0.41)
		puff.modulate = Color(0.85, 0.94, 0.98, sin(PI * age) * 0.61)
	guides.queue_redraw()
	lamps.queue_redraw()
	if show_readouts:
		readouts.queue_redraw()
	var next := Phase.READY
	if clock >= OPEN:
		next = Phase.OPEN
	elif clock >= LIFT:
		next = Phase.RAISING
	elif clock >= VENT:
		next = Phase.VENTING
	elif clock >= CHARGE:
		next = Phase.FITTING
	elif clock >= SEAL:
		next = Phase.SEALED
	elif clock >= LOWER:
		next = Phase.LOWERING
	if next != stage:
		stage = next
		phase_changed.emit(stage)

func _update_hood_surface() -> void:
	var power := smoothstep(CHARGE - 0.07, CHARGE + 0.20, clock) * (1.0 - smoothstep(VENT - 0.13, VENT + 0.12, clock))
	var pressure := _window_pulse(PRESSURE_PULSE_AT, 0.24)
	var fit := _window_pulse(FIT_PULSE_AT, 0.27)
	var release := _window_pulse(RELEASE_PULSE_AT, 0.23)
	var flash := Vector2(pressure * 0.88 + fit + release * 0.28,
		pressure * 0.35 + fit * 0.94 + release * 0.87)
	_hood_surface.set_shader_parameter("chamber_power", power)
	_hood_surface.set_shader_parameter("window_flash", flash)
	_hood_surface.set_shader_parameter("light_progress", clampf(inverse_lerp(CHARGE, VENT, clock), 0.0, 1.0))

func _window_pulse(at: float, duration: float) -> float:
	var age := clock - at
	return smoothstep(0.0, 0.045, age) * (1.0 - smoothstep(0.045, duration, age))

func _draw_guides() -> void:
	var center := HOOD_X + HOOD_SIZE.x * 0.5
	var piston_end := maxf(103.0, hood.position.y + 12.0)
	var cylinder_end := lerpf(101.0, piston_end, 0.46)
	guides.draw_line(Vector2(center, 84), Vector2(center, piston_end), INK, 77, true)
	guides.draw_line(Vector2(center, 84), Vector2(center, piston_end), STEEL.darkened(0.15), 68, true)
	guides.draw_line(Vector2(center - 17, 84), Vector2(center - 17, piston_end), EDGE.darkened(0.29), 8, true)
	guides.draw_rect(Rect2(center - 50, 77, 100, cylinder_end - 77), INK)
	guides.draw_rect(Rect2(center - 45, 79, 90, cylinder_end - 84), Color("#2d4c6a"))
	guides.draw_rect(Rect2(center - 41, cylinder_end - 10, 82, 6), STEEL)
	for side: float in [-1.0, 1.0]:
		var x := center + side * 321.0
		var carriage := Vector2(x, hood.position.y + HOOD_SIZE.y * 0.787)
		var inlet := Vector2(x + side * 32, 125)
		var connector := carriage + Vector2(side * 8, 19)
		var hose := PackedVector2Array()
		for index in 19:
			hose.append(inlet.bezier_interpolate(inlet + Vector2(side * 32, 68),
				connector + Vector2(side * 60, 75), connector, index / 18.0))
		guides.draw_polyline(hose, INK, 18, true)
		guides.draw_polyline(hose, Color("#354760"), 11, true)
		for index in range(2, 18, 3):
			var normal := (hose[index + 1] - hose[index - 1]).normalized().orthogonal() * 4
			guides.draw_line(hose[index] - normal, hose[index] + normal, Color("#7390a1"), 1.8, true)
		var base := Vector2(x, 106)
		guides.draw_line(base, Vector2(x, 511), INK, 17, true)
		guides.draw_line(base, Vector2(x, 511), Color("#2b435e"), 10, true)
		guides.draw_line(base - Vector2(2, 0), Vector2(x - 2, 511), Color("#658095"), 2, true)
		guides.draw_line(base, carriage, INK, 11, true)
		guides.draw_line(base, carriage, EDGE.darkened(0.34), 6, true)
		guides.draw_line(carriage, carriage - Vector2(side * 31, 0), INK, 17, true)
		guides.draw_line(carriage, carriage - Vector2(side * 31, 0), STEEL, 10, true)
		for y in [97.0, 502.0, carriage.y - 10]:
			var bracket := Rect2(x - 12, y, 24, 18)
			guides.draw_rect(bracket, INK)
			guides.draw_rect(bracket.grow(-3), STEEL)
			guides.draw_circle(bracket.get_center(), 2.5, EDGE, true, -1.0, true)

func _draw_hood_lamps() -> void:
	if clock < LOWER or clock >= OPEN:
		return
	var power := smoothstep(CHARGE, TRANSFORM, clock) * (1.0 - smoothstep(VENT, LIFT, clock))
	var origin := hood.position
	var pilot := origin + HOOD_SIZE * Vector2(0.138, 0.281)
	lamps.draw_circle(pilot, 6.8, Color(0.67, 0.96, 0.64, 0.14 + 0.51 * power), true, -1.0, true)
	var seal := smoothstep(SEAL, SEAL + 0.14, clock) * (1.0 - smoothstep(VENT, LIFT, clock))
	var seal_y := HOOD_SIZE.y * 0.935
	lamps.draw_line(origin + Vector2(25, seal_y), origin + Vector2(HOOD_SIZE.x - 25, seal_y),
		Color(MINT, seal * (0.19 + 0.31 * power)), 2.7, true)

func _draw_readouts() -> void:
	if not show_readouts:
		return
	var progress := clampf(clock / OPEN, 0, 1)
	var bar := Rect2(1004, 373, 177, 8)
	readouts.draw_rect(bar, INK)
	readouts.draw_rect(Rect2(bar.position + Vector2.ONE, Vector2(175 * progress, 6)), STEEL)

extends Control

const MutationCycle = preload("res://app/mutation_cycle.gd")
const UiSounds = preload("res://app/ui_audio.gd")
const Type := preload("res://app/ui_typography.gd")
const Canine = preload("res://assets/creatures/dog/base/frame_0/rigged_canine.gd")
const DARK := Color("#271c12")
const LIGHT := Color("#f9edce")
const MINT := Color("#baefcf")
const AMBER := Color("#ffc575")

@onready var rig: Canine = $Specimen
@onready var overlay: Control = $Interface

var cycle: MutationCycle
var title: Label
var detail: Label
var mode: Label
var interlock: Label
var replay: Button
func _ready() -> void:
	$BackConsole.hide()
	$CodexKey.hide()
	$Terminal.z_index = 4
	$Rack.z_index = 4
	$Front.z_index = 3
	overlay.z_index = 7
	_build_display()
	cycle = MutationCycle.new()
	cycle.name = "MutationCycle"
	cycle.show_readouts = true
	add_child(cycle)
	cycle.transformed.connect(func() -> void: rig.set("foreleg_frame", 1))
	cycle.phase_changed.connect(_show_phase)
	cycle.finished.connect(replay.show)
	replay.pressed.connect(_play)
	_play()

func _build_display() -> void:
	_readout("ISOLATION LAB   /   MUTATION RUN", Rect2(468, 44, 312, 31), 20, LIGHT, true, true)
	_readout("SPECIMEN  /  01", Rect2(71, 197, 169, 33), 24, MINT, true, true)
	_readout("CANINE", Rect2(71, 243, 169, 30), 24, LIGHT, true, true)
	_readout("FORELIMB   /   A01", Rect2(70, 275, 171, 25), 12, AMBER, false, true)
	_readout("INTERLOCK", Rect2(70, 325, 171, 26), 17, LIGHT, true, true)
	interlock = _readout("", Rect2(70, 375, 171, 33), 19, MINT, true, true)
	_readout("MUTATION CYCLE   /   01", Rect2(1004, 254, 180, 18), 11, DARK)
	title = _readout("", Rect2(1004, 271, 180, 35), 24, DARK, true)
	detail = _readout("", Rect2(1004, 314, 180, 54), 13, DARK)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mode = _readout("", Rect2(1030, 446, 125, 29), 13, DARK, true, true)
	_readout("A01    /    WET WEBBED PAW", Rect2(513, 664, 259, 26), 16, LIGHT, true, true)

	replay = Button.new()
	replay.text = "REPLAY"
	replay.position = Vector2(566, 595)
	replay.size = Vector2(148, 42)
	replay.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	replay.add_theme_font_override("font", Type.ENGLISH)
	replay.add_theme_font_size_override("font_size", 23)
	replay.add_theme_color_override("font_color", LIGHT)
	replay.add_theme_color_override("font_hover_color", Color.WHITE)
	replay.add_theme_stylebox_override("normal", _button_style(Color("#142e33"), Color("#659f9c")))
	replay.add_theme_stylebox_override("hover", _button_style(Color("#245257"), Color("#9bdad6")))
	replay.add_theme_stylebox_override("pressed", _button_style(Color("#1a3435"), AMBER))
	overlay.add_child(replay)
	UiSounds.bind_key(replay, true)

func _button_style(face: Color, edge: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = face
	box.border_color = edge
	box.set_border_width_all(2)
	box.set_corner_radius_all(9)
	return box

func _readout(caption: String, bounds: Rect2, font_size: int, color: Color,
		display := false, centered := false) -> Label:
	var text := Label.new()
	text.text = caption
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_theme_font_override("font", Type.ENGLISH if display else Type.BODY)
	text.add_theme_font_size_override("font_size", font_size)
	text.add_theme_color_override("font_color", color)
	if centered:
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	overlay.add_child(text)
	text.position = bounds.position
	text.size = bounds.size
	return text

func _play() -> void:
	replay.hide()
	rig.set("foreleg_frame", 0)
	cycle.play(rig)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and not cycle.is_processing():
		_play()
		get_viewport().set_input_as_handled()

func _show_phase(phase: int) -> void:
	$LabInstruments.set_working(phase == MutationCycle.Phase.SEALED or phase == MutationCycle.Phase.FITTING)
	match phase:
		MutationCycle.Phase.READY: _status("CANINE BASE", "Original forepaws. Chamber ready.", "STANDBY", "OPEN")
		MutationCycle.Phase.LOWERING: _status("LOWERING HOOD", "Side guides bring the hood down to the deck.", "CLOSING", "MOVING")
		MutationCycle.Phase.SEALED: _status("CHAMBER SEALED", "Hood seated. Interlock engaged.", "LATCHED", "LOCKED")
		MutationCycle.Phase.FITTING: _status("FITTING", "Fitting wetland webbing to the forepaws.", "FITTING", "LOCKED")
		MutationCycle.Phase.VENTING: _status("VENTING", "Side valves release chamber pressure.", "PURGE", "RELEASING")
		MutationCycle.Phase.RAISING: _status("RAISING HOOD", "The guides return the hood to its dock.", "OPENING", "MOVING")
		MutationCycle.Phase.OPEN: _status("A01 ACTIVE", "Webbed forepaws fitted. Cycle complete.", "COMPLETE", "OPEN")

func _status(heading: String, body: String, lamp_text: String, lock_text: String) -> void:
	title.text = heading
	detail.text = body
	mode.text = lamp_text
	interlock.text = lock_text


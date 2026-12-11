extends Node

const SFX := "res://assets/audio/battle/mfc2/"
const ARM: Array[AudioStream] = [
	preload(SFX + "arm1_sfx.mp3"),
	preload(SFX + "arm2_sfx.mp3"),
	preload(SFX + "arm3_sfx.mp3"),
	preload(SFX + "arm4_sfx.mp3"),
	preload(SFX + "arm5_sfx.mp3"),
	preload(SFX + "arm6_sfx.mp3"),
]
const LEG: Array[AudioStream] = [
	preload(SFX + "leg1_sfx.mp3"),
	preload(SFX + "leg2_sfx.mp3"),
	preload(SFX + "leg3_sfx.mp3"),
	preload(SFX + "leg4_sfx.mp3"),
	preload(SFX + "leg5_sfx.mp3"),
	preload(SFX + "leg6_sfx.mp3"),
	preload(SFX + "leg7_sfx.mp3"),
	preload(SFX + "leg8_sfx.mp3"),
	preload(SFX + "leg9_sfx.mp3"),
]
const GUARD_CUE := preload("res://assets/audio/battle/wet_impact.wav")
const FOLLOW_UP_DELAY := 0.2

var _strike: AudioStreamPlayer
var _follow_up: AudioStreamPlayer
var _pending_follow_up: Tween

func _ready() -> void:
	_strike = _new_player()
	_follow_up = _new_player()

func _exit_tree() -> void:
	clear()

func clear() -> void:
	if _pending_follow_up != null:
		_pending_follow_up.kill()
		_pending_follow_up = null
	for player in [_strike, _follow_up]:
		player.stop()
		player.stream = null

func play_impact(move: StringName) -> void:
	match move:
		&"bite", &"A07", &"peck", &"heavy_thrust":
			_play_pair(ARM, LEG)
		&"scratch", &"A01", &"A09":
			_play_pair(ARM, ARM)
		&"kick", &"A05", &"A10":
			_play_pair(LEG, LEG)
		&"guard":
			_play_sample(_strike, GUARD_CUE, 0.86)
		_:
			_play_sample(_strike, ARM.pick_random())

func _play_pair(first: Array[AudioStream], second: Array[AudioStream]) -> void:
	_play_sample(_strike, first.pick_random())
	if _pending_follow_up != null:
		_pending_follow_up.kill()
	_pending_follow_up = create_tween()
	_pending_follow_up.tween_interval(FOLLOW_UP_DELAY)
	_pending_follow_up.tween_callback(_play_sample.bind(_follow_up, second.pick_random(), 1.0))

func _play_sample(player: AudioStreamPlayer, stream: AudioStream, pitch := 1.0) -> void:
	player.stream = stream
	player.pitch_scale = pitch
	player.play()

func _new_player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = &"Effects"
	player.volume_db = -8.0
	add_child(player)
	return player

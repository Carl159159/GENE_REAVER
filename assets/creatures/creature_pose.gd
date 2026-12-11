@tool
extends Node2D

const REST_CLIP := &"rest"
const IDLE_CLIP := &"idle"
const FIT_LIBRARY := "fit/"

var _next_gesture_in := 0.0
var _last_gesture: StringName
var _gestures: Array[StringName] = []
var _remaining: Array[StringName] = []
var _pose_player: AnimationPlayer
var _fit_voice: AudioStreamPlayer

func _ready() -> void:
	_pose_player = get_node_or_null(^"IdlePose") as AnimationPlayer
	_fit_voice = get_node_or_null(^"FitVoice") as AudioStreamPlayer
	if _pose_player != null:
		_refresh_idle_gestures()
		_pose_player.animation_finished.connect(_resume_idle)
	set_process(false)

func _refresh_idle_gestures() -> void:
	if _pose_player == null:
		return
	_gestures.clear()
	_remaining.clear()
	for clip in _pose_player.get_animation_list():
		if clip != REST_CLIP and clip != IDLE_CLIP and not clip.begins_with(FIT_LIBRARY) and _allows_idle_gesture(clip):
			_gestures.append(clip)
	if is_processing() and _pose_player.is_playing() and not _allows_idle_gesture(_pose_player.current_animation):
		_resume_idle(&"")

func _allows_idle_gesture(_clip: StringName) -> bool:
	return true

func _reset_module_idle() -> void:
	pass

func play_fit_reaction(reaction: String, voice: AudioStream) -> void:
	var clip := StringName(FIT_LIBRARY + reaction)
	if reaction.is_empty() or _pose_player == null or not _pose_player.has_animation(clip):
		return
	set_idle_enabled(false)
	if voice != null and _fit_voice != null:
		_fit_voice.stream = voice
		_fit_voice.play()
	_pose_player.play(clip, 0.03)
	await _pose_player.animation_finished
	set_idle_enabled(true)

# The library targets the common rig pivots. Parts can change texture or scale
# without acquiring an animation controller or changing the clips.
func set_idle_enabled(enabled: bool) -> void:
	if enabled == is_processing():
		return
	if enabled:
		set_process(true)
		_resume_idle(&"")
		_next_gesture_in = randf_range(0.55, 1.30)
	else:
		set_process(false)
		_reset_module_idle()
		if _pose_player != null and _pose_player.has_animation(REST_CLIP):
			_pose_player.play(REST_CLIP, 0.14)

func _resume_idle(_finished: StringName) -> void:
	if not is_processing():
		return
	_reset_module_idle()
	if _pose_player != null and _pose_player.has_animation(IDLE_CLIP):
		_pose_player.play(IDLE_CLIP, 0.18)
	_next_gesture_in = randf_range(1.15, 3.05)

func _process(delta: float) -> void:
	if _gestures.is_empty() or (_pose_player.is_playing() and _pose_player.current_animation != IDLE_CLIP):
		return
	_next_gesture_in -= delta
	if _next_gesture_in > 0.0:
		return
	if _remaining.is_empty():
		_remaining.assign(_gestures)
		_remaining.shuffle()
		if _remaining.size() > 1 and _remaining.back() == _last_gesture:
			_remaining.push_front(_remaining.pop_back())
	_last_gesture = _remaining.pop_back()
	_pose_player.play(_last_gesture, 0.12)

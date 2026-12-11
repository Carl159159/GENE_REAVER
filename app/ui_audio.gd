extends Node

const KEY := preload("res://assets/audio/ui/key_press.wav")
const CONFIRM := preload("res://assets/audio/ui/key_confirm.wav")
const LATCH := preload("res://assets/audio/ui/steel_latch.wav")
const THEME_PATH := "res://assets/audio/music/mfc2/menu_steel_mix.wav"
const BATTLE_THEME_PATH := "res://assets/audio/music/reed_shoal_battle.ogg"
const SETTINGS_PATH := "user://audio_settings.cfg"
const DEFAULT_LEVELS := {"Master": 100.0, "Music": 50.0, "Effects": 85.0}
const MUSIC_LEVEL := -5.0
const BATTLE_LEVEL := -8.0
const SILENT := -60.0
const CROSSFADE := 0.45

var _key_player: AudioStreamPlayer
var _confirm_player: AudioStreamPlayer
var _latch: AudioStreamPlayer
var _music: AudioStreamPlayer
var _battle_music: AudioStreamPlayer
var _active_music: AudioStreamPlayer
var _music_fade: Tween
var levels := DEFAULT_LEVELS.duplicate()
var settings_path := SETTINGS_PATH

func _ready() -> void:
	_ensure_bus(&"Music")
	_ensure_bus(&"Effects")
	var stored := ConfigFile.new()
	stored.load(settings_path)
	for label: String in levels:
		var value: Variant = stored.get_value("audio", label, DEFAULT_LEVELS[label])
		set_level(label, value if value is float or value is int else DEFAULT_LEVELS[label])
	_key_player = _voice(KEY)
	_confirm_player = _voice(CONFIRM)
	_latch = _voice(LATCH)
	_latch.volume_db = -9.5
	var loop := load(THEME_PATH) as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
	_music = _music_voice(loop)
	var battle_loop := load(BATTLE_THEME_PATH) as AudioStreamOggVorbis
	battle_loop.loop = true
	_battle_music = _music_voice(battle_loop)

func _ensure_bus(label: StringName) -> void:
	if AudioServer.get_bus_index(label) >= 0:
		return
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, label)

func set_level(label: String, percent: float) -> void:
	var amount := clampf(percent, 0.0, 100.0)
	levels[label] = amount
	var bus := AudioServer.get_bus_index(label)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(0.001, amount / 100.0)))
	AudioServer.set_bus_mute(bus, is_zero_approx(amount))

func save_settings() -> bool:
	var stored := ConfigFile.new()
	for label: String in levels:
		stored.set_value("audio", label, levels[label])
	return stored.save(settings_path) == OK

func start_music() -> void:
	_switch_music(_music, _battle_music, MUSIC_LEVEL)

func start_battle_music() -> void:
	_switch_music(_battle_music, _music, BATTLE_LEVEL)

func stop_music() -> void:
	_cancel_fade()
	_music.stop()
	_battle_music.stop()
	_active_music = null

func _switch_music(next: AudioStreamPlayer, previous: AudioStreamPlayer, level: float) -> void:
	if _active_music == next:
		return
	_cancel_fade()
	_active_music = next
	if not next.playing:
		next.volume_db = SILENT
		next.play()
	_music_fade = create_tween()
	_music_fade.tween_method(_music_gain.bind(next), db_to_linear(next.volume_db), db_to_linear(level), CROSSFADE)
	if previous.playing:
		_music_fade.parallel().tween_method(_music_gain.bind(previous), db_to_linear(previous.volume_db), db_to_linear(SILENT), CROSSFADE)
		_music_fade.tween_callback(previous.stop)

func _music_gain(gain: float, player: AudioStreamPlayer) -> void:
	player.volume_db = linear_to_db(gain)

func _cancel_fade() -> void:
	if _music_fade != null and _music_fade.is_valid():
		_music_fade.kill()

func _exit_tree() -> void:
	_cancel_fade()
	for player in [_music, _battle_music, _key_player, _confirm_player, _latch]:
		if is_instance_valid(player):
			player.stop()

func play_latch() -> void:
	_latch.play()

static func bind_key(button: BaseButton, confirm := false) -> void:
	button.pressed.connect(_play_from.bind(button, confirm))

static func _play_from(button: BaseButton, confirm: bool) -> void:
	var audio := button.get_node_or_null(^"/root/UiAudio")
	if audio != null:
		audio._play_key(confirm)

func _voice(clip: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = clip
	player.bus = &"Effects"
	player.volume_db = -14.0
	player.max_polyphony = 3
	add_child(player)
	return player

func _music_voice(clip: AudioStream) -> AudioStreamPlayer:
	var player := _voice(clip)
	player.bus = &"Music"
	player.max_polyphony = 1
	return player

func _play_key(confirm: bool) -> void:
	var player := _confirm_player if confirm else _key_player
	player.play()

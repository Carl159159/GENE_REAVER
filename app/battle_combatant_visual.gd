extends Node2D

const REACTION_TIME := 0.21
const GUARDED := Color("#e1f3ef")
const HURT_FLASH := Color(1.25, 0.77, 0.72)
const BLOCK_FLASH := Color(0.76, 1.13, 1.25)

var _guarded := false
var _reaction: Tween

func show_guard(active: bool) -> void:
	_guarded = active
	if _reaction == null:
		modulate = _rest_color()

func react(damage: int, blocked: int, direction: float) -> void:
	_clear_reaction()
	var blocked_entirely := damage == 0 and blocked > 0
	var strength := 0.65 if damage > 0 and blocked > 0 else 1.0
	_sample_reaction(0.0, direction, blocked_entirely, strength)
	_reaction = create_tween()
	_reaction.tween_method(_sample_reaction.bind(direction, blocked_entirely, strength), 0.0, 1.0, REACTION_TIME)
	_reaction.tween_callback(_finish_reaction)

func reset() -> void:
	_guarded = false
	_clear_reaction()

func _sample_reaction(progress: float, direction: float, blocked: bool, strength: float) -> void:
	var bend := (1.0 - absf(2.0 * smoothstep(0.0, 1.0, pow(progress, 0.56)) - 1.0)) * strength
	var shake := sin(progress * TAU * 2.0) * (1.0 - progress)
	if blocked:
		position = Vector2(direction * (3.0 * bend + 1.8 * shake), 4.0 * bend)
		scale = Vector2(1.0 - 0.025 * bend, 1.0 - 0.04 * bend)
		rotation = 0.0
	else:
		position = Vector2(direction * (11.0 * bend + 2.0 * shake), -4.0 * bend)
		scale = Vector2.ONE
		rotation = direction * 0.08 * bend
	modulate = _rest_color().lerp(BLOCK_FLASH if blocked else HURT_FLASH,
		(1.0 - smoothstep(0.12, 0.75, progress)) * strength)

func _rest_color() -> Color:
	return GUARDED if _guarded else Color.WHITE

func _clear_reaction() -> void:
	if _reaction != null:
		_reaction.kill()
	_finish_reaction()

func _finish_reaction() -> void:
	_reaction = null
	transform = Transform2D.IDENTITY
	modulate = _rest_color()

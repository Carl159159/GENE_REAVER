extends Node2D

const POSES := {
	&"windup": {&"Head": Vector3(7, 2, 0.10), &"Wing": Vector3(4, -3, -0.08)},
	&"peck": {&"Head": Vector3(0, 3, -0.27), &"Wing": Vector3(0, -3, -0.05)},
	&"heavy_thrust": {
		&"Head": Vector3(0, 4, -0.48), &"Wing": Vector3(4, -5, -0.12),
		&"Tail": Vector3(4, -4, -0.10), &"Bloom": Vector3(1, -3, -0.06),
	},
	&"wing_guard": {
		&"Head": Vector3(12, 11, 0.06), &"Wing": Vector3(-18, 8, 0.23),
		&"Torso": Vector3(0, 4, 0.02),
	},
	&"collapse": {
		&"Head": Vector3(3, 22, -0.33), &"Wing": Vector3(-3, 15, 0.12),
		&"Torso": Vector3(0, 14, 0.08), &"Tail": Vector3(0, 16, 0.17),
	},
}

var _joints: Dictionary[StringName, Node2D] = {}
var _rest: Dictionary[StringName, Vector2] = {}
var _idle_phase := 0.0

func _ready() -> void:
	for joint: Node2D in get_children():
		_joints[joint.name] = joint
		_rest[joint.name] = joint.position

func _process(delta: float) -> void:
	_idle_phase += delta
	var breath := sin(_idle_phase * 2.7)
	var alert := sin(_idle_phase * 1.1)
	_joints[&"Torso"].position.y = _rest[&"Torso"].y + 1.6 * breath
	_joints[&"Head"].position.y = _rest[&"Head"].y + 1.6 * breath
	_joints[&"Head"].rotation = 0.032 * alert
	_joints[&"Wing"].rotation = 0.035 * breath
	_joints[&"Tail"].rotation = 0.028 * alert
	_joints[&"Bloom"].rotation = 0.018 * breath

func queue_pose(tween: Tween, pose_id: StringName, duration: float) -> void:
	set_process(false)
	var pose: Dictionary = POSES.get(pose_id, {})
	for key in _joints:
		var joint := _joints[key]
		var offsets: Vector3 = pose.get(key, Vector3.ZERO)
		tween.parallel().tween_property(joint, "position", _rest[key] + Vector2(offsets.x, offsets.y), duration)
		tween.parallel().tween_property(joint, "rotation", offsets.z, duration)

func reset_pose() -> void:
	for key in _joints:
		var joint := _joints[key]
		joint.position = _rest[key]
		joint.rotation = 0.0
	position = Vector2.ZERO
	set_process(true)

func strike_marker() -> Vector2:
	return $Head/Sprite/BeakContact.global_position

func posed_strike_marker(move: StringName) -> Vector2:
	var head_pose: Vector3 = POSES[move][&"Head"]
	var tip: Marker2D = $Head/Sprite/BeakContact
	var tip_in_head := (tip.get_parent() as Sprite2D).transform * tip.position
	return to_global(_rest[&"Head"] + Vector2(head_pose.x, head_pose.y) + tip_in_head.rotated(head_pose.z))

extends RefCounted

const CreaturePose := preload("res://assets/creatures/creature_pose.gd")
const RIG_JOINTS := [
	^"body", ^"head", ^"head/lower_jaw", ^"arm1", ^"arm2", ^"leg1", ^"leg2", ^"tail",
]
const CROUCH := {
	^"body": Vector3(-17, 21, 0.02), ^"head": Vector3(-25, 27, 0.10),
	^"arm1": Vector3(-10, 15, -0.13), ^"arm2": Vector3(-12, 12, 0.10),
	^"leg1": Vector3(4, 20, 0.22), ^"leg2": Vector3(1, 17, 0.15),
	^"tail": Vector3(-8, 15, 0.17),
}
const AIR := {
	^"body": Vector3(9, -14, -0.06), ^"head": Vector3(21, -24, -0.16),
	^"head/lower_jaw": Vector3(0, 0, 0.38),
	^"arm1": Vector3(20, -12, -0.91), ^"arm2": Vector3(10, 1, -0.68),
	^"leg1": Vector3(0, 0, 0.57), ^"leg2": Vector3(3, -7, 0.36),
	^"tail": Vector3(-12, -7, -0.28),
}
const RAKE_AIR := {
	^"body": Vector3(12, -12, -0.09), ^"head": Vector3(17, -22, -0.16),
	^"arm1": Vector3(19, -14, -1.28), ^"arm2": Vector3(2, -1, -0.36),
	^"leg1": Vector3(3, 1, 0.52), ^"leg2": Vector3(4, -14, 0.31),
	^"tail": Vector3(-12, -8, -0.27),
}
const BITE := {
	^"body": Vector3(16, 11, 0.034), ^"head": Vector3(44, 7, 0.06),
	^"head/lower_jaw": Vector3(0, 0, -0.06),
	^"arm1": Vector3(22, 8, -0.23), ^"arm2": Vector3(12, 10, -0.17),
	^"leg1": Vector3(5, 8, 0.12), ^"leg2": Vector3(3, 10, 0.08),
	^"tail": Vector3(0, 8, 0.10),
}
const RAKE := {
	^"body": Vector3(16, 9, 0.045), ^"head": Vector3(-3, -10, 0.03),
	^"arm1": Vector3(61, -8, -0.69), ^"arm2": Vector3(10, 15, -0.11),
	^"leg1": Vector3(5, 7, 0.16), ^"leg2": Vector3(3, 7, 0.10),
	^"tail": Vector3(-8, 6, 0.14),
}

var _rig: CreaturePose
var _joints: Dictionary[NodePath, Node2D] = {}
var _rest: Dictionary[NodePath, Vector3] = {}
var _swing_scale: Dictionary[NodePath, float] = {}

func _init(rig: CreaturePose) -> void:
	_rig = rig
	for path: NodePath in RIG_JOINTS:
		var joint := rig.get_node(path) as Node2D
		_joints[path] = joint
		_rest[path] = Vector3(joint.position.x, joint.position.y, joint.rotation)
	for path in [^"head/lower_jaw", ^"arm1", ^"arm2"]:
		var part := _joints[path] as Sprite2D
		var width := part.get_rect().size.x * part.scale.x
		_swing_scale[path] = clampf(250.0 / maxf(1.0, width), 0.68, 1.0)

func take_control() -> void:
	_rig.set_idle_enabled(false)
	_rig.get_node(^"IdlePose").stop(true)

func queue_pose(tween: Tween, pose: Dictionary, duration: float) -> void:
	for path in _joints:
		var joint := _joints[path]
		var next := _rest[path] + _joint_offset(path, pose)
		tween.parallel().tween_property(joint, "position", Vector2(next.x, next.y), duration)
		tween.parallel().tween_property(joint, "rotation", next.z, duration)

func airborne(progress: float, rake: bool) -> void:
	var air := RAKE_AIR if rake else AIR
	var impact := RAKE if rake else BITE
	if progress < 0.52:
		_apply_blend(CROUCH, air, smoothstep(0.0, 0.52, progress))
	else:
		_apply_blend(air, impact, smoothstep(0.52, 1.0, progress))

func contact_offset(rake: bool) -> Vector2:
	var path := ^"arm1" if rake else ^"head"
	var joint := _joints[path]
	var part := joint as Sprite2D if rake else _rig.get_node(^"head/upper_jaw") as Sprite2D
	var art := part.get_rect()
	var tip := art.position + art.size * (Vector2(0.60, 0.93) if rake else Vector2(0.94, 0.68))
	tip *= part.scale
	if not rake:
		tip += part.position
	var impact := RAKE if rake else BITE
	var pose := _rest[path] + _joint_offset(path, impact)
	return (Transform2D(pose.z, Vector2(pose.x, pose.y)) * tip) * _rig.scale

func _apply_blend(from: Dictionary, to: Dictionary, amount: float) -> void:
	for path in _joints:
		var start := _joint_offset(path, from)
		var end := _joint_offset(path, to)
		var pose := _rest[path] + start.lerp(end, amount)
		var joint := _joints[path]
		joint.position = Vector2(pose.x, pose.y)
		joint.rotation = pose.z

func _joint_offset(path: NodePath, pose: Dictionary) -> Vector3:
	var offset: Vector3 = pose.get(path, Vector3.ZERO)
	offset.z *= _swing_scale.get(path, 1.0)
	return offset

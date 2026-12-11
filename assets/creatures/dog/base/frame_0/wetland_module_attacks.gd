@tool
extends RefCounted

const RigidClip := preload("res://assets/creatures/dog/base/frame_0/canine_moves.gd")
const CRUSH := &"shell_crush"
const SPRING := &"spring_kick"
const CLAW_RAKE := &"claw_rake"
const WEBBED := &"webbed_surge"
const TAIL := &"tail_sweep"
const HERON := &"heron_thrust"
const GATOR := &"gator_snap"
const FROG := &"frog_bound"
const CONTACT := {
	CRUSH: 0.63, SPRING: 0.58, CLAW_RAKE: 0.49,
	WEBBED: 0.44, TAIL: 0.52, HERON: 0.39, GATOR: 0.52, FROG: 0.46,
}
const LENGTH := {
	CRUSH: 1.27, SPRING: 1.28, CLAW_RAKE: 1.04,
	WEBBED: 0.83, TAIL: 0.95, HERON: 0.77, GATOR: 0.97, FROG: 0.91,
}
const REST := {
	"spring_near_offset": Vector2.ZERO, "spring_far_offset": Vector2.ZERO,
	"spring_foot_pitch": 0.0, "crusher_wrist_pitch": 0.0,
}
const CURVES := {
	CLAW_RAKE: {
		"fore_near_angle": RigidClip.CURVES[&"scratch"]["fore_near_angle"],
		"fore_far_angle": RigidClip.CURVES[&"scratch"]["fore_far_angle"],
		"fore_plant": RigidClip.CURVES[&"scratch"]["fore_plant"],
		"tilt": [[0.31, -8.0], [0.49, 3.0], [0.70, 2.0]],
	},
	WEBBED: {
		"shift": [[0.16, Vector2(-10, 7)], [0.34, Vector2(12, -13)], [0.44, Vector2(18, -5)]],
		"fore_plant": [[0.17, 0.0], [0.44, 0.0], [0.59, 1.0]],
		"fore_near_angle": [[0.24, -36.0], [0.44, -28.0], [0.60, 19.0]],
		"fore_far_angle": [[0.26, -24.0], [0.48, -17.0]],
	},
	TAIL: {
		"shift": [[0.20, Vector2(-8, 5)], [0.39, Vector2(3, -9)], [0.52, Vector2(17, -13)]],
		"tilt": [[0.22, 6.0], [0.49, -8.0], [0.68, 2.0]],
		"tail_tilt": [[0.19, -12.0], [0.35, -32.0], [0.52, 26.0], [0.61, 36.0], [0.76, 8.0]],
	},
	HERON: {
		"head_shift": [[0.20, Vector2(-21, -10)], [0.39, Vector2(33, 3)], [0.50, Vector2(13, 5)]],
		"head_tilt": [[0.19, -8.0], [0.39, 6.0], [0.55, -3.0]],
	},
	GATOR: {
		"head_shift": [[0.25, Vector2(-13, 3)], [0.52, Vector2(20, 6)], [0.70, Vector2(11, 5)]],
		"head_tilt": [[0.29, -9.0], [0.52, 4.0]],
		"jaw_open": [[0.29, 31.0], [0.41, 34.0], [0.52, 0.0]],
	},
	FROG: RigidClip.GESTURES[&"frog_hop"][1],
	CRUSH: {
		"shift": [[0.17, Vector2(-9, 5)], [0.38, Vector2(-11, -5)], [0.55, Vector2(4, -12)],
			[0.63, Vector2(22, -8)], [0.76, Vector2(14, -6)], [1.02, Vector2(1, 2)]],
		"tilt": [[0.18, 4.0], [0.40, -29.0], [0.55, -25.0], [0.63, -15.0],
			[0.73, -19.0], [0.94, -6.0], [1.10, 1.0]],
		"fore_near_angle": [[0.17, 3.0], [0.39, -63.0], [0.49, -66.0], [0.63, -53.0],
			[0.76, -46.0], [1.00, -13.0]],
		"fore_far_angle": [[0.22, 0.0], [0.43, -50.0], [0.54, -58.0], [0.64, -40.0],
			[0.82, -29.0], [1.07, -5.0]],
		"crusher_wrist_pitch": [[0.37, -7.0], [0.54, 14.0], [0.63, 23.0], [0.77, 17.0]],
		"claw_closure": [[0.22, 0.12], [0.39, 0.0], [0.56, 0.0], [0.63, 1.0],
			[0.76, 0.98], [0.89, 0.25]],
		"head_tilt": [[0.35, 8.0], [0.60, 13.0], [0.71, 3.0]],
		"tail_tilt": [[0.40, 11.0], [0.67, -10.0]],
	},
	SPRING: {
		"shift": [[0.21, Vector2(-15, 20)], [0.32, Vector2(-8, 11)], [0.46, Vector2(2, -69)],
			[0.58, Vector2(20, -104)], [0.71, Vector2(17, -94)], [0.89, Vector2(5, -48)],
			[1.00, Vector2(0, 5)], [1.13, Vector2(0, 7)]],
		"tilt": [[0.24, 5.0], [0.42, -23.0], [0.57, -13.0], [0.69, -8.0],
			[0.87, 3.0], [1.02, 3.0]],
		"spring_near_offset": [[0.34, Vector2.ZERO], [0.41, Vector2(25, -27)],
			[0.50, Vector2(180, -117)], [0.58, Vector2(326, -106)], [0.66, Vector2(280, -126)],
			[0.79, Vector2(100, -107)], [0.92, Vector2(17, -47)], [1.01, Vector2.ZERO]],
		"spring_far_offset": [[0.35, Vector2.ZERO], [0.45, Vector2(50, -45)],
			[0.58, Vector2(259, -83)], [0.63, Vector2(274, -99)], [0.77, Vector2(100, -112)],
			[0.93, Vector2(12, -39)], [1.01, Vector2.ZERO]],
		"spring_foot_pitch": [[0.42, -40.0], [0.58, -10.0], [0.73, -31.0], [0.95, -11.0]],
		"fore_plant": [[0.29, 1.0], [0.40, 0.0], [0.93, 0.0], [1.04, 1.0]],
		"fore_near_angle": [[0.34, -4.0], [0.49, -34.0], [0.62, -32.0], [0.83, -12.0]],
		"fore_far_angle": [[0.38, -5.0], [0.52, -32.0], [0.69, -23.0], [0.87, -10.0]],
		"crusher_wrist_pitch": [[0.30, 0.0], [0.46, 55.0], [0.58, 73.0], [0.71, 62.0],
			[0.87, 19.0], [0.98, 0.0]],
		"claw_closure": [[0.35, 0.0], [0.48, 0.72], [0.71, 0.72], [0.86, 0.12]],
		"head_tilt": [[0.42, 16.0], [0.59, 9.0], [0.89, -5.0]],
		"tail_tilt": [[0.34, -21.0], [0.59, -18.0], [0.87, 14.0]],
	},
}

static func library() -> AnimationLibrary:
	var result := AnimationLibrary.new()
	var tracks := RigidClip.REST.duplicate()
	tracks.merge(REST)
	for move: StringName in LENGTH:
		result.add_animation(move, RigidClip.clip(LENGTH[move], CURVES[move], false, tracks))
	return result

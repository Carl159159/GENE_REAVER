extends RefCounted

const ORDER: Array[StringName] = [&"kick", &"scratch", &"bite"]
const NAMES := {&"kick": "蹬腿", &"scratch": "抓挠", &"bite": "撕咬"}
const CONTACT := {&"kick": 0.42, &"scratch": 0.49, &"bite": 0.49}
const LENGTH := {&"kick": 1.12, &"scratch": 1.04, &"bite": 1.04}
const REST := {
	"shift": Vector2.ZERO, "tilt": 0.0, "head_shift": Vector2.ZERO, "head_tilt": 0.0,
	"jaw_open": 0.0, "tail_tilt": 0.0, "fore_near_angle": 0.0,
	"fore_far_angle": 0.0, "hind_near_angle": 0.0, "hind_far_angle": 0.0,
	"fore_plant": 1.0, "hind_plant": 1.0,
	"claw_closure": 0.0,
}

const GESTURES := {
	&"alert": [1.04, {
		"head_tilt": [[0.25, -7.0], [0.53, -15.0], [0.81, 2.0]],
		"head_shift": [[0.24, Vector2(3, -2)], [0.56, Vector2(8, -3)]],

		"tail_tilt": [[0.31, 15.0], [0.63, -9.0]],
	}],
	&"snap": [0.83, {
		"head_tilt": [[0.24, -6.0], [0.39, 8.0]],
		"head_shift": [[0.24, Vector2(2, -3)], [0.38, Vector2(12, 2)]],
		"jaw_open": [[0.25, 25.0], [0.39, 0.0]],
	}],
	&"paw": [1.08, {
		"tilt": [[0.27, -7.0], [0.69, 2.0]],
		"fore_plant": [[0.11, 1.0], [0.22, 0.0], [0.61, 0.0], [0.75, 1.0]],
		"fore_near_angle": [[0.29, -20.0], [0.43, -38.0], [0.69, -4.0]],
		"head_tilt": [[0.23, 5.0], [0.65, -4.0]],
	}],
	&"claw_clack": [0.93, {
		"fore_plant": [[0.12, 1.0], [0.18, 0.0], [0.66, 0.0], [0.78, 1.0]],
		"fore_near_angle": [[0.17, -15.0], [0.32, -19.0], [0.53, -23.0], [0.72, -4.0]],
		"fore_far_angle": [[0.20, -6.0], [0.56, -11.0]],
		"claw_closure": [[0.18, 0.0], [0.24, 1.0], [0.37, 0.0], [0.51, 0.0], [0.55, 1.0], [0.72, 0.0]],
	}],
	&"frog_hop": [0.91, {
		"shift": [[0.18, Vector2(-4, 8)], [0.32, Vector2(3, -20)], [0.46, Vector2(7, -48)], [0.61, Vector2(8, -17)], [0.72, Vector2(3, 8)]],
		"tilt": [[0.19, 3.0], [0.42, -9.0], [0.70, 4.0]],
		"fore_plant": [[0.20, 1.0], [0.26, 0.0], [0.66, 0.0], [0.73, 1.0]],
		"hind_plant": [[0.20, 1.0], [0.27, 0.0], [0.67, 0.0], [0.74, 1.0]],
		"fore_near_angle": [[0.38, -26.0], [0.58, -12.0]],
		"fore_far_angle": [[0.42, -28.0], [0.61, -10.0]],
		"hind_near_angle": [[0.33, 19.0], [0.47, -15.0], [0.65, 3.0]],
		"hind_far_angle": [[0.33, 16.0], [0.49, -13.0], [0.66, 5.0]],
	}],
}

const REACTIONS := {
	&"heron_call": [0.90, {
		"head_shift": [[0.08, Vector2(-6, 4)], [0.17, Vector2(7, -6)], [0.32, Vector2(-3, 4)], [0.50, Vector2(11, -11)], [0.69, Vector2(4, -5)]],
		"head_tilt": [[0.09, 4.0], [0.19, -12.0], [0.34, -3.0], [0.49, -18.0], [0.66, -10.0]],
		"jaw_open": [[0.08, 0.0], [0.17, 19.0], [0.36, 0.0], [0.47, 21.0], [0.68, 0.0]],
	}],
	&"alligator_roar": [1.25, {
		"head_shift": [[0.22, Vector2(-8, 3)], [0.48, Vector2(8, -8)], [0.84, Vector2(6, -7)]],
		"head_tilt": [[0.22, 4.0], [0.48, -9.0], [0.82, -10.0], [1.02, 2.0]],
		"jaw_open": [[0.22, 1.0], [0.49, 32.0], [0.79, 33.0], [1.045, 0.0]],
		"tilt": [[0.23, 2.0], [0.46, -3.5], [0.84, -2.5]],
	}],
}

static func clip(duration: float, curves: Dictionary, looping := false, rest: Dictionary = REST) -> Animation:
	var animation := Animation.new()
	animation.length = duration
	if looping:
		animation.loop_mode = Animation.LOOP_LINEAR
	for channel: String in rest:
		var track := animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(track, NodePath(".:" + channel))
		if channel.ends_with("_plant") or channel == "claw_closure":
			animation.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
		else:
			animation.track_set_interpolation_type(track, Animation.INTERPOLATION_CUBIC)
		animation.track_insert_key(track, 0.0, rest[channel])
		for key: Array in curves.get(channel, []):
			animation.track_insert_key(track, key[0], key[1])
		animation.track_insert_key(track, duration, rest[channel])
	return animation

# The track values drive rigid mounts. Plant weights only translate the mounts during support.
const CURVES := {
	&"kick": {
		"shift": [[0.18, Vector2(-3, 11)], [0.31, Vector2(11, -66)], [0.42, Vector2(22, -110)], [0.55, Vector2(23, -106)], [0.69, Vector2(16, -70)], [0.81, Vector2(4, -17)], [0.88, Vector2(0, 6)], [0.98, Vector2(0, 2)]],
		"tilt": [[0.18, 6.0], [0.32, -25.0], [0.43, -34.0], [0.55, -30.0], [0.71, -13.0], [0.88, 4.0]],
		"fore_near_angle": [[0.16, 4.0], [0.31, -48.0], [0.44, -56.0], [0.60, -47.0], [0.76, -17.0], [0.89, 3.0]],
		"fore_far_angle": [[0.16, 5.0], [0.33, -55.0], [0.47, -64.0], [0.62, -49.0], [0.73, -21.0], [0.89, -2.0]],
		"hind_near_angle": [[0.18, 8.0], [0.33, -19.0], [0.42, -48.0], [0.48, -59.0], [0.59, -35.0], [0.77, -6.0]],
		"hind_far_angle": [[0.18, 4.0], [0.35, -16.0], [0.43, -43.0], [0.49, -51.0], [0.61, -31.0], [0.76, -10.0]],
		"fore_plant": [[0.17, 1.0], [0.25, 0.0], [0.82, 0.0], [0.89, 1.0]],
		"hind_plant": [[0.19, 1.0], [0.25, 0.0], [0.79, 0.0], [0.89, 1.0]],
		"head_tilt": [[0.20, 5.0], [0.39, 16.0], [0.55, 17.0], [0.72, 8.0], [0.89, -3.0]],
		"jaw_open": [[0.23, 3.0], [0.44, 12.0], [0.64, 7.0]],

		"tail_tilt": [[0.20, -7.0], [0.40, -21.0], [0.68, 16.0], [0.90, -4.0]],
	},
	&"scratch": {
		"shift": [[0.20, Vector2(-7, 3)], [0.34, Vector2(-1, -13)], [0.49, Vector2(13, -5)], [0.62, Vector2(12, 7)], [0.83, Vector2(3, 1)]],
		"tilt": [[0.19, 4.0], [0.34, -25.0], [0.40, -23.0], [0.49, -3.0], [0.63, 6.0], [0.85, 0.0]],
		"fore_near_angle": [[0.19, 5.0], [0.34, -52.0], [0.41, -56.0], [0.49, -40.0], [0.59, -17.0], [0.70, 2.0], [0.85, 1.0]],
		"fore_far_angle": [[0.21, 3.0], [0.32, -39.0], [0.45, -48.0], [0.56, -11.0], [0.69, 0.0]],
		"hind_near_angle": [[0.21, 0.0], [0.38, 22.0], [0.54, 5.0], [0.68, -4.0]],
		"hind_far_angle": [[0.18, 3.0], [0.39, 20.0], [0.57, 2.0]],
		"fore_plant": [[0.19, 1.0], [0.25, 0.0], [0.64, 0.0], [0.73, 1.0]],
		"head_tilt": [[0.24, 5.0], [0.39, 12.0], [0.49, -9.0], [0.66, 6.0]],
		"head_shift": [[0.33, Vector2(-7, 0)], [0.49, Vector2(-3, -15)], [0.68, Vector2(4, 4)]],
		"jaw_open": [[0.28, 8.0], [0.44, 12.0], [0.61, 4.0]],
		"tail_tilt": [[0.22, 8.0], [0.42, 15.0], [0.66, -13.0]],

	},
	&"bite": {
		"shift": [[0.19, Vector2(-7, 6)], [0.35, Vector2(14, -8)], [0.49, Vector2(36, 4)], [0.60, Vector2(25, 6)], [0.80, Vector2(7, 0)]],
		"tilt": [[0.21, 4.0], [0.36, -5.0], [0.48, 4.0], [0.65, 5.0]],
		"head_shift": [[0.22, Vector2(-13, 5)], [0.35, Vector2(9, -6)], [0.49, Vector2(27, -8)], [0.56, Vector2(21, 8)], [0.74, Vector2(-3, 3)]],
		"head_tilt": [[0.21, -4.0], [0.40, -12.0], [0.49, 11.0], [0.65, 5.0]],
		"jaw_open": [[0.19, 4.0], [0.33, 28.0], [0.415, 42.0], [0.49, 0.0], [0.59, 0.0], [0.72, 5.0]],
		"fore_near_angle": [[0.20, 5.0], [0.36, -20.0], [0.47, -8.0], [0.58, 6.0]],
		"fore_far_angle": [[0.23, 3.0], [0.41, -16.0], [0.57, 5.0]],
		"hind_near_angle": [[0.25, -4.0], [0.44, 10.0], [0.64, 3.0]],
		"hind_far_angle": [[0.22, -2.0], [0.45, 8.0], [0.63, 2.0]],
		"fore_plant": [[0.24, 1.0], [0.30, 0.0], [0.43, 0.0], [0.49, 0.55], [0.63, 0.70], [0.86, 1.0]],
		"hind_plant": [[0.34, 1.0], [0.43, 0.55], [0.58, 0.70], [0.81, 1.0]],
		"tail_tilt": [[0.21, 9.0], [0.48, -11.0], [0.68, -8.0]],

	},
}




@tool
extends Node2D

const Art := preload("res://assets/creatures/dog/base/frame_0/module_part_art.gd")
const ARM := preload("res://assets/creatures/dog/base/frame_0/redrawn/crusher_arm.png")
const PALM := preload("res://assets/creatures/dog/base/frame_0/redrawn/crusher_palm.png")
const FINGER := preload("res://assets/creatures/dog/base/frame_0/redrawn/crusher_finger.png")
const ARM_LENGTH := 107.0
const REST_SHOULDER := 54.0
const REST_WRIST := -8.0
const FINGER_HINGE := Vector2(32, 25)
const CONTACT := Vector2(172, 14)

var _arm: Node2D
var _wrist: Node2D
var _finger: Node2D

func build(tint: Color) -> void:
	_arm = Art.joint(self, Vector2.ZERO)
	Art.segment(_arm, ARM, Vector2(0.135, 0.47), Vector2(0.94, 0.74), ARM_LENGTH, tint)
	_wrist = Art.joint(_arm, Vector2(ARM_LENGTH, 0))
	_finger = Art.joint(_wrist, FINGER_HINGE)
	Art.segment(_finger, FINGER, Vector2(0.155, 0.43), Vector2(0.985, 0.25), 145.0, tint)
	Art.sprite(_wrist, PALM, Vector2(0.115, 0.56), 199.0 / PALM.get_width(), tint)

func pose(lift: float, wrist_pitch: float, closure: float) -> void:
	_arm.rotation_degrees = REST_SHOULDER + lift
	_wrist.rotation_degrees = REST_WRIST + wrist_pitch - _arm.rotation_degrees
	_finger.rotation_degrees = lerpf(17.0, -10.0, clampf(closure, 0.0, 1.0))

func contact_point() -> Vector2:
	return _wrist.to_global(CONTACT)

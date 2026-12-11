@tool
extends Node2D

const Art := preload("res://assets/creatures/dog/base/frame_0/module_part_art.gd")
const FEMUR := preload("res://assets/creatures/dog/base/frame_0/redrawn/hopper_femur.png")
const TIBIA := preload("res://assets/creatures/dog/base/frame_0/redrawn/hopper_tibia.png")
const FOOT := preload("res://assets/creatures/dog/base/frame_0/redrawn/hopper_foot.png")
const UPPER_LENGTH := 177.0
const LOWER_LENGTH := 270.0
const TOE_POINT := Vector2(69, 8)

var _femur: Node2D
var _tibia: Node2D
var _foot: Node2D

func build(tint: Color) -> void:
	_femur = Art.joint(self, Vector2.ZERO)
	_tibia = Art.joint(_femur, Vector2(UPPER_LENGTH, 0))
	_foot = Art.joint(_tibia, Vector2(LOWER_LENGTH, 0))
	Art.segment(_tibia, TIBIA, Vector2(0.055, 0.46), Vector2(0.99, 0.52), LOWER_LENGTH, tint)
	Art.segment(_femur, FEMUR, Vector2(0.13, 0.49), Vector2(0.93, 0.37), UPPER_LENGTH, tint)
	Art.sprite(_foot, FOOT, Vector2(0.15, 0.27), 83.0 / FOOT.get_width(), tint)

func pose(ankle_in_body: Vector2, floor_pitch: float, body_pitch: float) -> void:
	var reach := (ankle_in_body - position) / scale.x
	var distance := clampf(reach.length(), absf(UPPER_LENGTH - LOWER_LENGTH) + 0.01,
		UPPER_LENGTH + LOWER_LENGTH - 0.01)
	var ankle := Vector2.from_angle(reach.angle()) * distance
	var squared_lengths := UPPER_LENGTH * UPPER_LENGTH + distance * distance - LOWER_LENGTH * LOWER_LENGTH
	var cosine := squared_lengths / (2.0 * UPPER_LENGTH * distance)
	var hip_angle := reach.angle() - acos(clampf(cosine, -1.0, 1.0))
	var knee := Vector2.from_angle(hip_angle) * UPPER_LENGTH
	var tibia_angle := (ankle - knee).angle()
	_femur.rotation = hip_angle
	_tibia.rotation = tibia_angle - hip_angle
	_foot.rotation = floor_pitch - body_pitch - tibia_angle

func contact_point() -> Vector2:
	return _foot.to_global(TOE_POINT)

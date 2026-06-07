extends Node3D

const MOUSE_SENSITIVITY: float = 0.003
const PITCH_MIN: float = -PI / 3.0  # -60 degrees, camera high up
const PITCH_MAX: float = PI / 2.0 - 0.1  # just under +90 degrees, avoids pole
const ZOOM_SPEED: float = 0.5
const ZOOM_MIN: float = 2.0
const ZOOM_MAX: float = 8.0

@export var target: Node3D

var _yaw: float = 0.0
var _pitch: float = 0.0
var _spring_arm: SpringArm3D

func _ready() -> void:
	if not target:
		target = get_parent().get_node_or_null("Character") as Node3D
	_spring_arm = get_node("SpringArm3D") as SpringArm3D
	_pitch = _spring_arm.rotation.x
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event: InputEvent) -> void:
	# When cursor is free, only allow LMB to recapture
	if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		if event is InputEventMouseButton \
				and event.button_index == MOUSE_BUTTON_LEFT \
				and event.pressed:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		return

	if event is InputEventMouseMotion:
		_yaw -= event.relative.x * MOUSE_SENSITIVITY
		_pitch -= event.relative.y * MOUSE_SENSITIVITY
		_pitch = clamp(_pitch, PITCH_MIN, PITCH_MAX)

	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_MIDDLE:
				_snap_behind()
			MOUSE_BUTTON_WHEEL_UP:
				_spring_arm.spring_length = clamp(
					_spring_arm.spring_length - ZOOM_SPEED, ZOOM_MIN, ZOOM_MAX)
			MOUSE_BUTTON_WHEEL_DOWN:
				_spring_arm.spring_length = clamp(
					_spring_arm.spring_length + ZOOM_SPEED, ZOOM_MIN, ZOOM_MAX)

	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_Q:
				_snap_behind()
			KEY_ESCAPE:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _snap_behind() -> void:
	if not target:
		return
	var mesh := target.get_node_or_null("QuaterniusRagdoll") as Node3D
	if mesh:
		_yaw = mesh.rotation.y + PI

func _physics_process(_delta: float) -> void:
	if target:
		global_position = target.global_position + Vector3(0.0, 1.0, 0.0)
	rotation.y = _yaw
	_spring_arm.rotation.x = _pitch

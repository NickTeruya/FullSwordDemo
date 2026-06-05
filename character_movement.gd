extends RigidBody3D

const MOVE_FORCE: float = 20.0
const SPRINT_MULTIPLIER: float = 2.0
const DAMP_COEFF: float = 8.0
const TURN_SPEED: float = 12.0

@export var camera_pivot: Node3D

var _mesh: Node3D
var _facing_angle: float = 0.0

func _ready() -> void:
	if not camera_pivot:
		camera_pivot = get_parent().get_node_or_null("CameraPivot")
	_mesh = get_node_or_null("SuperheroMale")
	if _mesh:
		_facing_angle = _mesh.rotation.y

func _physics_process(delta: float) -> void:
	if not camera_pivot:
		return

	var forward := -camera_pivot.global_transform.basis.z
	var right := camera_pivot.global_transform.basis.x

	var input_dir := Vector3.ZERO
	if Input.is_action_pressed("move_forward"):
		input_dir += forward
	if Input.is_action_pressed("move_back"):
		input_dir -= forward
	if Input.is_action_pressed("move_left"):
		input_dir -= right
	if Input.is_action_pressed("move_right"):
		input_dir += right

	var hvel := Vector3(linear_velocity.x, 0.0, linear_velocity.z)
	apply_central_force(-hvel * DAMP_COEFF)

	if input_dir.length_squared() > 0.01:
		var dir := input_dir.normalized()
		var force := MOVE_FORCE * (SPRINT_MULTIPLIER if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0)
		apply_central_force(dir * force)
		_facing_angle = atan2(dir.x, dir.z)

	if _mesh:
		_mesh.rotation.y = lerp_angle(_mesh.rotation.y, _facing_angle, TURN_SPEED * delta)

extends RigidBody3D

const MOVE_FORCE: float = 20.0
const DAMP_COEFF: float = 8.0

@export var camera_pivot: Node3D

func _ready() -> void:
	if not camera_pivot:
		camera_pivot = get_parent().get_node_or_null("CameraPivot")

func _physics_process(_delta: float) -> void:
	print("physics running")
	if not camera_pivot:
		return

	# CameraPivot has no pitch — its basis is already horizontal, no flattening needed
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
		apply_central_force(input_dir.normalized() * MOVE_FORCE)

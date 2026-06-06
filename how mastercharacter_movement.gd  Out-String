extends RigidBody3D

signal jumped
signal landed
signal crouched(is_crouching: bool)

const MOVE_FORCE: float = 20.0
const SPRINT_MULTIPLIER: float = 2.0
const CROUCH_MULTIPLIER: float = 0.6
const DAMP_COEFF: float = 8.0
const TURN_SPEED: float = 12.0
const JUMP_IMPULSE: float = 20.0
const GROUND_RAY_LENGTH: float = 1.05

@export var camera_pivot: Node3D

var _mesh: Node3D
var _facing_angle: float = 0.0
var _grounded: bool = false
var _crouching: bool = false
var _test_hit_fired: bool = false # TEMP: ragdoll test — remove before shipping

func _ready() -> void:
	if not camera_pivot:
		camera_pivot = get_parent().get_node_or_null("CameraPivot")
	_mesh = get_node_or_null("SuperheroMale")
	if _mesh:
		_facing_angle = _mesh.rotation.y

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		print("[Input] key pressed -- keycode:", event.keycode,
			" physical:", event.physical_keycode, " echo:", event.echo)
	if event.is_action_pressed("crouch"):
		print("[Input] CROUCH action fired -- grounded:", _grounded, " crouching:", _crouching)
		if _grounded:
			_crouching = not _crouching
			crouched.emit(_crouching)

func _physics_process(delta: float) -> void:
	if not camera_pivot:
		return

	# Ground detection
	var was_grounded := _grounded
	_grounded = _check_grounded()
	if not was_grounded and _grounded:
		landed.emit()

	# Jump — blocked while crouching
	if Input.is_action_just_pressed("jump") and _grounded and not _crouching:
		apply_central_impulse(Vector3.UP * JUMP_IMPULSE)
		_grounded = false
		jumped.emit()

	# Horizontal movement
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
		var sprint := Input.is_physical_key_pressed(KEY_SHIFT) and not _crouching
		var force_mult := CROUCH_MULTIPLIER if _crouching else (SPRINT_MULTIPLIER if sprint else 1.0)
		apply_central_force(dir * MOVE_FORCE * force_mult)
		_facing_angle = atan2(dir.x, dir.z)

	if _mesh:
		_mesh.rotation.y = lerp_angle(_mesh.rotation.y, _facing_angle, TURN_SPEED * delta)

	# TEMP: ragdoll test — remove before shipping
	if Input.is_physical_key_pressed(KEY_T):
		if not _test_hit_fired:
			_test_hit_fired = true
			print("[Test] T pressed")
			var superhero: Node3D = get_node_or_null("SuperheroMale") as Node3D
			if superhero == null:
				print("[Test] SuperheroMale node not found")
			elif not superhero.has_method("apply_hit"):
				print("[Test] apply_hit method missing -- script attached: ", superhero.get_script())
			else:
				superhero.apply_hit_gravity_only()
				print("[Test] apply_hit_gravity_only called")
	else:
		_test_hit_fired = false

func _check_grounded() -> bool:
	var space := get_world_3d().direct_space_state
	var params := PhysicsRayQueryParameters3D.create(
		global_position,
		global_position + Vector3.DOWN * GROUND_RAY_LENGTH
	)
	params.exclude = [get_rid()]
	return not space.intersect_ray(params).is_empty()

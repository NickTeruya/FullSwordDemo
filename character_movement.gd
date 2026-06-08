extends RigidBody3D

signal jumped
signal landed

const MOVE_SPEED: float = 5.0
const SPRINT_MULT: float = 2.0
const CROUCH_MULT: float = 0.6
@export var turn_speed: float = 6.0
@export var max_turn_degrees: float = 15.0
@export var movement_acceleration: float = 12.0
const JUMP_VELOCITY: float = 8.0
const GROUND_RAY_LENGTH: float = 1.05

@export var camera_pivot: Node3D

var _mesh: Node3D
var _facing_angle: float = 0.0
var _grounded: bool = false
var _crouching: bool = false
var _anim_player: AnimationPlayer = null
var _weapon_controller: WeaponController = null


func _ready() -> void:
	if not camera_pivot:
		camera_pivot = get_parent().get_node_or_null("CameraPivot")
	_weapon_controller = get_node_or_null("WeaponController") as WeaponController
	_mesh = get_node_or_null("QuaterniusRagdoll")
	if _mesh:
		_facing_angle = _mesh.rotation.y
	_anim_player = find_child("AnimationPlayer", true, false) as AnimationPlayer
	if not _anim_player:
		push_warning("character_movement.gd: AnimationPlayer not found")


func _physics_process(delta: float) -> void:
	if not camera_pivot:
		return

	# Ground detection
	var was_grounded := _grounded
	_grounded = _check_grounded()
	if not was_grounded and _grounded:
		landed.emit()

	# Camera-relative movement direction (flattened to XZ)
	var forward := -camera_pivot.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := camera_pivot.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()

	var input_dir := Vector3.ZERO
	if Input.is_action_pressed("move_forward"):
		input_dir += forward
	if Input.is_action_pressed("move_back"):
		input_dir -= forward
	if Input.is_action_pressed("move_left"):
		input_dir -= right
	if Input.is_action_pressed("move_right"):
		input_dir += right

	_crouching = Input.is_physical_key_pressed(KEY_C)

	# Compute target horizontal velocity
	var target_horizontal := Vector3.ZERO
	if input_dir.length_squared() > 0.01:
		var dir := input_dir.normalized()
		var sprint := Input.is_physical_key_pressed(KEY_SHIFT) and not _crouching
		var speed_mult := CROUCH_MULT if _crouching else (SPRINT_MULT if sprint else 1.0)
		target_horizontal = dir * MOVE_SPEED * speed_mult
		_facing_angle = atan2(dir.x, dir.z)

	# Set velocity directly: override XZ, preserve Y (gravity/jump)
	var new_velocity := Vector3(target_horizontal.x, linear_velocity.y, target_horizontal.z)

	# Jump
	if Input.is_action_just_pressed("jump") and _grounded and not _crouching:
		new_velocity.y = JUMP_VELOCITY
		_grounded = false
		jumped.emit()

	var new_horizontal := Vector2(new_velocity.x, new_velocity.z)
	var cur_horizontal := Vector2(linear_velocity.x, linear_velocity.z)
	if _mesh and input_dir.length_squared() > 0.01:
		var delta_angle: float = abs(angle_difference(_mesh.rotation.y, _facing_angle))
		if delta_angle > deg_to_rad(90.0):
			cur_horizontal = Vector2.ZERO
	var lerped := cur_horizontal.lerp(new_horizontal, movement_acceleration * delta)
	linear_velocity = Vector3(lerped.x, new_velocity.y, lerped.y)

	# Rotate mesh to face movement direction
	if _mesh:
		var angle_diff := angle_difference(_mesh.rotation.y, _facing_angle)
		var max_turn_rad := deg_to_rad(max_turn_degrees)
		var clamped_diff := clampf(angle_diff, -max_turn_rad, max_turn_rad)
		var effective_turn_speed: float = turn_speed
		_mesh.rotation.y = _mesh.rotation.y + clamped_diff * effective_turn_speed * delta

	_update_animation()


func _check_grounded() -> bool:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3.UP * 0.1
	var to := global_position + Vector3.DOWN * 0.3
	var params := PhysicsRayQueryParameters3D.create(from, to)
	params.exclude = [get_rid()]
	return not space.intersect_ray(params).is_empty()


func _update_animation() -> void:
	if not _anim_player:
		return
	if _weapon_controller and _weapon_controller.is_attacking:
		return
	var horizontal_velocity: Vector2 = Vector2(linear_velocity.x, linear_velocity.z)
	var is_moving: bool = horizontal_velocity.length() > 0.2
	var is_sprinting: bool = Input.is_physical_key_pressed(KEY_SHIFT) and not _crouching
	var new_anim: String
	if not _grounded:
		new_anim = "Jump"
	elif _crouching and is_moving:
		new_anim = "Crouch_Fwd"
	elif _crouching:
		new_anim = "Crouch_Idle"
	elif is_sprinting:
		new_anim = "Sprint"
	elif is_moving:
		new_anim = "Walk"
	else:
		new_anim = "Idle"
	if _anim_player.current_animation != new_anim:
		_anim_player.play(new_anim)

class_name WeaponController
extends Node

## Manages the held weapon: spawning, swinging, hit detection feedback.
## Attached to the Character. Owns one weapon at a time.

## The weapon definition to spawn at startup. Drag a .tres here.
@export var weapon_resource: WeaponResource

## The scene to instantiate for the weapon (the generic weapon.tscn).
@export var weapon_scene: PackedScene

## Node3D positioned where the weapon should appear (right hand area).
@export var weapon_holder: Node3D

## NodePath to the active camera. Used to orient the swing arc to the
## camera's look direction (yaw + pitch) so swings aim where you look.
@export var camera_path: NodePath
@onready var _camera: Node3D = get_node(camera_path) as Node3D

var _weapon: RigidBody3D
var _hit_area: HitArea3D
var _is_swinging: bool = false
var _swing_time_remaining: float = 0.0
var _cooldown_remaining: float = 0.0
var _holder_original_basis: Basis


func _ready() -> void:
	if not weapon_resource:
		push_error("[WeaponController] No weapon_resource assigned")
		return
	if not weapon_scene:
		push_error("[WeaponController] No weapon_scene assigned")
		return
	if not weapon_holder:
		push_error("[WeaponController] No weapon_holder assigned")
		return
	if not _camera:
		push_warning("[WeaponController] No camera found at camera_path — swing will fall back to character-relative orientation")
	_spawn_weapon()


func _spawn_weapon() -> void:
	_weapon = weapon_scene.instantiate() as RigidBody3D
	weapon_holder.add_child(_weapon)
	_weapon.position = Vector3(0, 0, 1.0)

	# Apply resource stats to the weapon instance
	_weapon.mass = weapon_resource.mass
	_weapon.freeze = true  # held state: kinematic, controlled by us

	# Find the HitArea3D and configure it from the resource
	_hit_area = _find_hit_area(_weapon)
	if _hit_area:
		_hit_area.damage = weapon_resource.damage
		_hit_area.impulse_strength = weapon_resource.impulse_strength
		# Hitbox disabled by default — only active during swing window
		_set_hitbox_active(false)
	else:
		push_error("[WeaponController] Weapon has no HitArea3D")

	print("[WeaponController] Spawned weapon: ", weapon_resource.weapon_name)


func _find_hit_area(node: Node) -> HitArea3D:
	if node is HitArea3D:
		return node as HitArea3D
	for child in node.get_children():
		var found := _find_hit_area(child)
		if found:
			return found
	return null


func _physics_process(delta: float) -> void:
	if _cooldown_remaining > 0.0:
		_cooldown_remaining -= delta

	if _is_swinging:
		_update_swing(delta)
	else:
		# Idle: rest position, weapon pointing forward
		if _weapon:
			_weapon.rotation = Vector3.ZERO

	# Input: left-click triggers swing
	if Input.is_action_just_pressed("attack") and not _is_swinging and _cooldown_remaining <= 0.0:
		_start_swing()


func _start_swing() -> void:
	# Save current basis so we can restore on swing end
	_holder_original_basis = weapon_holder.basis

	if _camera != null:
		# Align WeaponHolder forward with camera forward (yaw + pitch).
		# We construct a basis from the camera's forward and a stabilized
		# up vector, deliberately discarding camera roll (which there
		# shouldn't be any of in this game, but defensive).
		var cam_forward: Vector3 = -_camera.global_basis.z
		var world_up: Vector3 = Vector3.UP

		# Build the target basis. If cam_forward is nearly parallel to
		# world_up (looking straight up/down), the cross product
		# degenerates — fall back to the existing basis to avoid NaN.
		if absf(cam_forward.dot(world_up)) > 0.999:
			# Looking nearly straight up or down. Keep current basis.
			pass
		else:
			var target_right: Vector3 = world_up.cross(cam_forward).normalized()
			var target_up: Vector3 = cam_forward.cross(target_right).normalized()
			# Basis columns are x, y, z (right, up, -forward)
			# Godot convention: -Z is forward, so the z column is -cam_forward
			weapon_holder.global_basis = Basis(target_right, target_up, -cam_forward)

	_is_swinging = true
	_swing_time_remaining = weapon_resource.swing_duration
	_set_hitbox_active(true)
	print("[WeaponController] Swing started")


func _update_swing(delta: float) -> void:
	_swing_time_remaining -= delta
	if _swing_time_remaining <= 0.0:
		_end_swing()
		return

	# Progress: 0.0 at start, 1.0 at end
	var progress := 1.0 - (_swing_time_remaining / weapon_resource.swing_duration)
	# Swing arc goes from -half_arc to +half_arc around the Y axis
	var half_arc_rad: float = deg_to_rad(weapon_resource.swing_arc_degrees) * 0.5
	var current_angle: float = lerpf(-half_arc_rad, half_arc_rad, progress)
	if _weapon:
		_weapon.rotation.y = current_angle


func _end_swing() -> void:
	_is_swinging = false
	_set_hitbox_active(false)
	_cooldown_remaining = weapon_resource.swing_cooldown
	if _weapon:
		_weapon.rotation = Vector3.ZERO
	weapon_holder.basis = _holder_original_basis
	print("[WeaponController] Swing ended")


func _set_hitbox_active(active: bool) -> void:
	if not _hit_area:
		return
	# Disable the CollisionShape3D, not the Area3D itself — the Dre Dyson
	# gotcha. Disabling the Area3D leaves queued signals in flight and causes
	# duplicate hits one frame later.
	for child: Node in _hit_area.get_children():
		if child is CollisionShape3D:
			child.disabled = not active

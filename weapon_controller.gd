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

@export var grip_rotation: Vector3 = Vector3(-100.0, 0.0, 0.0)
@export var grip_position: Vector3 = Vector3(0.0, 0.5, 0.0)

@export var hitbox_start_pct: float = 0.3
@export var hitbox_end_pct: float = 0.7

## NodePath to the active camera. Used to orient the swing arc to the
## camera's look direction (yaw + pitch) so swings aim where you look.
@export var camera_path: NodePath
@export var animation_player_path: NodePath
@onready var _camera: Node3D = get_node(camera_path) as Node3D
@onready var _anim_player: AnimationPlayer = get_node(animation_player_path) as AnimationPlayer

var _weapon: RigidBody3D
var _hit_area: HitArea3D
var _is_swinging: bool = false
var is_attacking: bool = false
var _cooldown_remaining: float = 0.0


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
	if not _anim_player:
		push_warning("[WeaponController] No AnimationPlayer found — swing animation disabled")
	else:
		_anim_player.animation_finished.connect(_on_animation_finished)
	_spawn_weapon()


func _spawn_weapon() -> void:
	_weapon = weapon_scene.instantiate() as RigidBody3D
	weapon_holder.add_child(_weapon)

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

	if _weapon and weapon_holder:
		var grip_offset := Transform3D(Basis.from_euler(grip_rotation * PI / 180.0), grip_position)
		_weapon.global_transform = weapon_holder.global_transform * grip_offset

	if is_attacking and _anim_player:
		var pct := _anim_player.current_animation_position / _anim_player.current_animation_length
		if pct >= hitbox_start_pct and pct < hitbox_end_pct:
			enable_hitbox()
		else:
			disable_hitbox()

	# Input: left-click triggers swing
	if Input.is_action_just_pressed("attack") and not _is_swinging and _cooldown_remaining <= 0.0:
		_start_swing()


func _start_swing() -> void:
	_is_swinging = true
	is_attacking = true
	_cooldown_remaining = weapon_resource.swing_cooldown
	if _anim_player:
		var anim: Animation = _anim_player.get_animation(&"Sword_Attack")
		if anim:
			anim.loop_mode = Animation.LOOP_NONE
		_anim_player.play("Sword_Attack")
	print("[WeaponController] Swing started")


func _on_animation_finished(anim_name: StringName) -> void:
	print("[WeaponController] animation_finished: ", anim_name)
	if anim_name == &"Sword_Attack":
		_end_swing()


func _end_swing() -> void:
	_is_swinging = false
	is_attacking = false
	disable_hitbox()
	if _weapon:
		_weapon.rotation = Vector3.ZERO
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


func enable_hitbox() -> void:
	_set_hitbox_active(true)


func disable_hitbox() -> void:
	_set_hitbox_active(false)

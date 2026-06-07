extends Node3D

@onready var skeleton: Skeleton3D = $UAL1_Standard/Armature/GeneralSkeleton
@onready var simulator: PhysicalBoneSimulator3D = $UAL1_Standard/Armature/GeneralSkeleton/PhysicalBoneSimulator3D

var ragdoll_active: bool = false

func _ready() -> void:
	print("[Ragdoll] ready — press T to toggle ragdoll")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_text_backspace"):
		# Temporary: using T key via built-in action until we set up custom input map
		pass
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		_toggle_ragdoll()

func _toggle_ragdoll() -> void:
	ragdoll_active = !ragdoll_active
	if ragdoll_active:
		print("[Ragdoll] activating simulation")
		simulator.physical_bones_start_simulation()
	else:
		print("[Ragdoll] deactivating simulation")
		simulator.physical_bones_stop_simulation()
	print("[Ragdoll] simulator active: ", simulator.active)


func _find_nearest_bone(hit_position: Vector3) -> PhysicalBone3D:
	var nearest_bone: PhysicalBone3D = null
	var nearest_distance: float = INF
	for child: Node in simulator.get_children():
		if child is PhysicalBone3D:
			var d: float = child.global_position.distance_to(hit_position)
			if d < nearest_distance:
				nearest_distance = d
				nearest_bone = child
	if nearest_bone == null:
		push_error("[Ragdoll] _find_nearest_bone: no PhysicalBone3D found")
	return nearest_bone


func activate_ragdoll(impulse: Vector3, hit_position: Vector3) -> void:
	if ragdoll_active:
		var nearest_bone: PhysicalBone3D = _find_nearest_bone(hit_position)
		if nearest_bone == null:
			return

		var offset: Vector3 = hit_position - nearest_bone.global_position
		nearest_bone.apply_impulse(impulse, offset)
		print("[Ragdoll] re-hit → bone=", nearest_bone.name, " impulse=", impulse, " offset_mag=", offset.length())
		return

	ragdoll_active = true
	var anim_player: AnimationPlayer = find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player:
		anim_player.pause()
	simulator.physical_bones_start_simulation()
	await get_tree().physics_frame

	var nearest_bone: PhysicalBone3D = _find_nearest_bone(hit_position)
	if nearest_bone == null:
		return

	var offset: Vector3 = hit_position - nearest_bone.global_position
	nearest_bone.apply_impulse(impulse, offset)
	print("[Ragdoll] activate → bone=", nearest_bone.name, " impulse=", impulse, " offset_mag=", offset.length(), " distance_to_hit=", nearest_bone.global_position.distance_to(hit_position))

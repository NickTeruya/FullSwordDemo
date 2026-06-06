extends Node3D

signal ragdoll_started
signal ragdoll_stopped

@export var recovery_delay: float = 1.5
@export var recovery_blend_time: float = 0.5

# Target is PhysicalBoneSimulator3D — NOT Skeleton3D.
# physical_bones_start/stop_simulation() moved to this node in Godot 4.3+.
@onready var _simulator: PhysicalBoneSimulator3D = $"Armature/GeneralSkeleton/PhysicalBoneSimulator3D"

var _is_ragdolling: bool = false
# Incremented on each new hit so stale recovery coroutines self-cancel
var _recovery_gen: int = 0

func _ready() -> void:
	_simulator.active = false
	_simulator.physical_bones_stop_simulation()
	_simulator.influence = 0.0
	print("[Ragdoll] simulator disabled at startup -- active:", _simulator.active,
		" influence:", _simulator.influence)

func ragdoll_start() -> void:
	if _is_ragdolling:
		return
	_is_ragdolling = true
	print("[Ragdoll] start -- active before: ", _simulator.active)
	_simulator.active = true
	_simulator.physical_bones_start_simulation()
	_simulator.influence = 1.0
	print("[Ragdoll] start -- active after: ", _simulator.active, " influence: ", _simulator.influence)
	ragdoll_started.emit()
	# Give Jolt one frame to insert bodies into the physics space before returning
	await get_tree().physics_frame

func apply_hit_gravity_only() -> void:
	print("[Ragdoll] apply_hit_gravity_only -- starting simulation, no impulse")
	await ragdoll_start()
	_recovery_gen += 1
	print("[Ragdoll] gravity test active -- watching for slump")
	_run_recovery(_recovery_gen)

func apply_hit(impulse: Vector3, bone_name: String) -> void:
	await ragdoll_start()
	# Wait additional frames — Jolt sometimes needs multiple steps to fully register bodies
	await get_tree().physics_frame
	await get_tree().physics_frame
	_recovery_gen += 1

	var bone: PhysicalBone3D = _find_physical_bone(bone_name)
	if bone == null:
		var child_names: Array[String] = []
		for child: Node in _simulator.get_children():
			child_names.append(child.name)
		print("[Ragdoll] NO MATCH for bone_name: '", bone_name, "', available children: ", child_names)
		_run_recovery(_recovery_gen)
		return

	print("[Ragdoll] matched bone: ", bone.name,
		" in_tree: ", bone.is_inside_tree(),
		" has_world: ", bone.get_world_3d() != null)

	if bone.get_world_3d() == null:
		print("[Ragdoll] bone has no world, skipping impulse")
		_run_recovery(_recovery_gen)
		return

	bone.apply_central_impulse(impulse)
	print("[Ragdoll] impulse ", impulse, " applied to ", bone.name)
	_run_recovery(_recovery_gen)

func _run_recovery(gen: int) -> void:
	await get_tree().create_timer(recovery_delay).timeout
	if gen != _recovery_gen:
		return

	var tw: Tween = create_tween()
	tw.tween_property(_simulator, "influence", 0.0, recovery_blend_time).set_ease(Tween.EASE_OUT)
	await tw.finished
	if gen != _recovery_gen:
		return

	_simulator.physical_bones_stop_simulation()
	_simulator.active = false
	_is_ragdolling = false
	ragdoll_stopped.emit()

# Matches "Spine" against "Physical Bone Spine" via ends_with()
func _find_physical_bone(bone_name: String) -> PhysicalBone3D:
	for child: Node in _simulator.get_children():
		if child is PhysicalBone3D:
			var pb: PhysicalBone3D = child as PhysicalBone3D
			if pb.name == bone_name or pb.name.ends_with(bone_name) or pb.bone_name == bone_name:
				return pb
	return null

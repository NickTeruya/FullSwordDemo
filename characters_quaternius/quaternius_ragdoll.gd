extends Node3D

@onready var skeleton: Skeleton3D = $UAL1_Standard/Armature/GeneralSkeleton
@onready var simulator: PhysicalBoneSimulator3D = $UAL1_Standard/Armature/GeneralSkeleton/PhysicalBoneSimulator3D


func _ready() -> void:
	# Wait 1 second so we can see the character standing first
	await get_tree().create_timer(1.0).timeout
	print("[Ragdoll] starting simulation")
	simulator.physical_bones_start_simulation()
	print("[Ragdoll] simulator active: ", simulator.active)

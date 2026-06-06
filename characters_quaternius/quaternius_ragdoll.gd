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

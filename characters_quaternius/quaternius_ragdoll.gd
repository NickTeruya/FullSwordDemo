extends Node3D

@onready var skeleton: Skeleton3D = $UAL1_Standard/Armature/GeneralSkeleton
@onready var simulator: PhysicalBoneSimulator3D = $UAL1_Standard/Armature/GeneralSkeleton/PhysicalBoneSimulator3D

var ragdoll_active: bool = false

@export var stagger_threshold: float = 3.0
@export var ragdoll_threshold: float = 8.0
@export var death_collapse_duration: float = 1.2
var _stagger_tween: Tween

func _ready() -> void:
	simulator.physical_bones_start_simulation()
	simulator.influence = 0.0
	print("[Ragdoll] simulation running continuously — influence=", simulator.influence)
	print("[Ragdoll] ready — press T to toggle ragdoll")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_text_backspace"):
		# Temporary: using T key via built-in action until we set up custom input map
		pass
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		_toggle_ragdoll()

func _toggle_ragdoll() -> void:
	if ragdoll_active:
		ragdoll_active = false
		simulator.influence = 0.0
		var anim_player: AnimationPlayer = find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim_player:
			anim_player.play()
		print("[Ragdoll] toggle off — influence=", simulator.influence)
	else:
		var impulse: Vector3 = Vector3(0, 0, 5) * ragdoll_threshold
		print("[Ragdoll] toggle on — debug impulse=", impulse)
		activate_ragdoll(impulse, global_position)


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


func _do_stagger(impulse: Vector3, hit_position: Vector3) -> void:
	# Kill any in-progress stagger tween so hits always reset
	if _stagger_tween and _stagger_tween.is_running():
		_stagger_tween.kill()

	# Verify influence property exists before using it
	if not "influence" in simulator:
		push_error("[Ragdoll] PhysicalBoneSimulator3D has no influence property")
		return

	# Apply impulse to nearest bone
	var nearest_bone: PhysicalBone3D = _find_nearest_bone(hit_position)
	if nearest_bone == null:
		return
	var offset: Vector3 = hit_position - nearest_bone.global_position
	simulator.influence = 0.6
	nearest_bone.apply_impulse(impulse, offset)
	print("[RAGDOLL] stagger → bone=", nearest_bone.name, " magnitude=", impulse.length())

	# Tween influence back to 0 — simulation keeps running, animation reasserts automatically
	_stagger_tween = create_tween()
	_stagger_tween.tween_property(simulator, "influence", 0.0, 0.5).set_ease(Tween.EASE_OUT)
	_stagger_tween.tween_callback(_on_stagger_complete)


func _on_stagger_complete() -> void:
	# Simulation runs continuously — influence returning to 0 is the only cleanup needed
	pass


func activate_ragdoll(impulse: Vector3, hit_position: Vector3) -> void:
	if ragdoll_active:
		var nearest_bone: PhysicalBone3D = _find_nearest_bone(hit_position)
		if nearest_bone == null:
			return

		var offset: Vector3 = hit_position - nearest_bone.global_position
		print("[RAGDOLL] impulse=", impulse, " magnitude=", impulse.length(), " bone=", nearest_bone.name, " bone_mass=", nearest_bone.mass, " hit_pos=", hit_position)
		nearest_bone.apply_impulse(impulse, offset)
		print("[Ragdoll] re-hit → bone=", nearest_bone.name, " impulse=", impulse, " offset_mag=", offset.length())
		return
	elif impulse.length() >= ragdoll_threshold:
		print("[DeathTween] entering full-ragdoll branch")
		if _stagger_tween and _stagger_tween.is_running():
			_stagger_tween.kill()
		ragdoll_active = true
		var anim_player: AnimationPlayer = find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim_player:
			anim_player.pause()
		var death_tween := create_tween()
		death_tween.set_ease(Tween.EASE_OUT)
		death_tween.set_trans(Tween.TRANS_SINE)
		death_tween.tween_property(simulator, "influence", 1.0, death_collapse_duration)
		print("[DeathTween] started — duration=", death_collapse_duration)

		var nearest_bone: PhysicalBone3D = _find_nearest_bone(hit_position)
		if nearest_bone == null:
			return

		var offset: Vector3 = hit_position - nearest_bone.global_position
		print("[RAGDOLL] impulse=", impulse, " magnitude=", impulse.length(), " bone=", nearest_bone.name, " bone_mass=", nearest_bone.mass, " hit_pos=", hit_position)
		nearest_bone.apply_impulse(impulse, offset)
		print("[Ragdoll] activate → bone=", nearest_bone.name, " impulse=", impulse, " offset_mag=", offset.length(), " distance_to_hit=", nearest_bone.global_position.distance_to(hit_position))
	elif impulse.length() >= stagger_threshold:
		_do_stagger(impulse, hit_position)
	# else: glancing blow, do nothing

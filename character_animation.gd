extends Node

const WALK_THRESHOLD: float = 0.5
const SPRINT_THRESHOLD: float = 3.0

enum JumpState { GROUND, JUMP_START, AIRBORNE, LANDING }

var _player: AnimationPlayer
var _body: RigidBody3D
var _current: String = ""
var _jump_state: JumpState = JumpState.GROUND
var _crouching: bool = false

func _ready() -> void:
	print("character_animation.gd LOADED")

	_body = get_parent() as RigidBody3D
	if not _body:
		push_error("[Anim] parent is not RigidBody3D")
		return

	if not _body.get_node_or_null("SuperheroMale"):
		push_error("[Anim] SuperheroMale not found")
		return

	_body.jumped.connect(_on_jumped)
	_body.landed.connect(_on_landed)
	_body.crouched.connect(_on_crouched)

	_player = AnimationPlayer.new()
	_setup.call_deferred()

func _setup() -> void:
	_body.add_child(_player)
	_player.root_node = NodePath("../SuperheroMale")

	print("[Anim] AnimationPlayer at: ", _player.get_path())
	print("[Anim] root_node: ", _player.root_node)

	_player.animation_finished.connect(_on_animation_finished)

	# Use unnamed library (&"") so animations are accessed as plain names
	# e.g. "Idle" not "loco/Idle"
	_copy_library("res://Characters/UAL1_Standard.glb", &"", [
		"Idle", "Walk", "Sprint",
		"Jump", "Jump_Start", "Jump_Land",
		"Crouch_Idle", "Crouch_Fwd"
	])

	print("[Anim] --- library list: ", _player.get_animation_library_list())
	print("[Anim] --- animation list: ", _player.get_animation_list())
	_play("Idle")

func _copy_library(source_path: String, lib_name: StringName, anim_names: Array) -> void:
	var packed: PackedScene = load(source_path) as PackedScene
	if not packed:
		push_error("[Anim] cannot load " + source_path)
		return

	var src_root: Node = packed.instantiate()
	var src_player: AnimationPlayer = _find_anim_player(src_root)
	if not src_player:
		push_error("[Anim] no AnimationPlayer in " + source_path)
		src_root.free()
		return

	print("[Anim] UAL source root_node: ", src_player.root_node)

	var one_shots: Array = ["Jump_Start", "Jump_Land"]
	var lib := AnimationLibrary.new()
	for anim_name in anim_names:
		var anim: Animation = _find_anim(src_player, anim_name)
		if anim:
			var copy: Animation = anim.duplicate()
			copy.loop_mode = Animation.LOOP_NONE if anim_name in one_shots else Animation.LOOP_LINEAR
			lib.add_animation(anim_name, copy)
			var first: String = str(copy.track_get_path(0)) if copy.get_track_count() > 0 else "none"
			print("[Anim] copied '", anim_name, "' -- ", copy.get_track_count(), " tracks, first: ", first)
		else:
			push_error("[Anim] '" + anim_name + "' not found in " + source_path.get_file())

	src_root.free()
	_player.add_animation_library(lib_name, lib)

func _physics_process(_delta: float) -> void:
	if not _player or not _body:
		return

	# Jump state machine takes priority
	if _jump_state != JumpState.GROUND:
		return

	var spd: float = Vector2(_body.linear_velocity.x, _body.linear_velocity.z).length()

	if _crouching:
		var crouch_target := "Crouch_Fwd" if spd >= WALK_THRESHOLD else "Crouch_Idle"
		if crouch_target != _current:
			_play(crouch_target)
		return

	var stand_target: String
	if spd < WALK_THRESHOLD:
		stand_target = "Idle"
	elif Input.is_physical_key_pressed(KEY_SHIFT) and spd >= SPRINT_THRESHOLD:
		stand_target = "Sprint"
	else:
		stand_target = "Walk"
	if stand_target != _current:
		_play(stand_target)

func _on_jumped() -> void:
	_jump_state = JumpState.JUMP_START
	_play("Jump_Start")

func _on_landed() -> void:
	_jump_state = JumpState.LANDING
	_play("Jump_Land")

func _on_crouched(is_crouching: bool) -> void:
	_crouching = is_crouching
	if _jump_state != JumpState.GROUND:
		return
	_play("Crouch_Idle" if is_crouching else "Idle")

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Jump_Start" and _jump_state == JumpState.JUMP_START:
		_jump_state = JumpState.AIRBORNE
		_play("Jump")
	elif anim_name == "Jump_Land" and _jump_state == JumpState.LANDING:
		_jump_state = JumpState.GROUND

func _play(anim_name: String) -> void:
	if not _player.has_animation(anim_name):
		print("[Anim] NOT FOUND: '", anim_name, "' -- available: ", _player.get_animation_list())
		return
	print("[Anim] >>> play: ", anim_name)
	_player.play(anim_name, 0.2)
	_current = anim_name

func _find_anim_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found: AnimationPlayer = _find_anim_player(child)
		if found:
			return found
	return null

func _find_anim(player: AnimationPlayer, anim_name: String) -> Animation:
	for lib_name in player.get_animation_library_list():
		var lib: AnimationLibrary = player.get_animation_library(lib_name)
		if lib.has_animation(anim_name):
			return lib.get_animation(anim_name)
	return null

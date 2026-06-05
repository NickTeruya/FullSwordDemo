extends Node

const UAL1_PATH: String = "res://Characters/UAL1_Standard.glb"
const UAL2_PATH: String = "res://Characters/UAL2_Standard.glb"

const WALK_SPEED: float = 1.5
const SPRINT_SPEED: float = 4.5

# UAL1 locomotion (exact names)
const ANIM_IDLE: String = "Idle"
const ANIM_WALK: String = "Walk"
const ANIM_SPRINT: String = "Sprint"
const ANIM_JUMP: String = "Jump"
const ANIM_JUMP_LAND: String = "Jump_Land"

# UAL2 combat (exact names) — wired to AnimationTree when combat system is added
const ANIM_SWORD_A: String = "Sword_Regular_A"
const ANIM_SWORD_B: String = "Sword_Regular_B"
const ANIM_SWORD_C: String = "Sword_Regular_C"
const ANIM_SWORD_BLOCK: String = "Sword_Block"
const ANIM_HIT_KNOCKBACK: String = "Hit_Knockback"

var _anim_tree: AnimationTree
var _body: RigidBody3D

func _ready() -> void:
	_body = get_parent() as RigidBody3D
	if not _body:
		push_error("CharacterAnimation: parent must be RigidBody3D")
		return
	_setup()

func _setup() -> void:
	var mesh_root: Node = _body.get_node_or_null("SuperheroMale")
	if not mesh_root:
		push_error("CharacterAnimation: SuperheroMale not found on Character")
		return

	# Use the GLTF's own AnimationPlayer — it already has the correct root_node
	# for the skeleton hierarchy, so UAL animation tracks need zero path remapping.
	var char_player: AnimationPlayer = _find_type(mesh_root, "AnimationPlayer") as AnimationPlayer
	if not char_player:
		push_error("CharacterAnimation: no AnimationPlayer inside SuperheroMale")
		return

	# Add UAL1 locomotion directly to the character's own AnimationPlayer.
	# Both GLBs share the same Quaternius rig structure, so tracks like
	# "Armature/Skeleton3D:root" resolve correctly without remapping.
	var lib_locomotion: AnimationLibrary = _extract_library(UAL1_PATH, [
		ANIM_IDLE, ANIM_WALK, ANIM_SPRINT, ANIM_JUMP, ANIM_JUMP_LAND
	])
	if not lib_locomotion:
		return
	char_player.add_animation_library(&"locomotion", lib_locomotion)

	# Add UAL2 combat library now so it's ready when combat is wired up.
	var lib_combat: AnimationLibrary = _extract_library(UAL2_PATH, [
		ANIM_SWORD_A, ANIM_SWORD_B, ANIM_SWORD_C, ANIM_SWORD_BLOCK, ANIM_HIT_KNOCKBACK
	])
	if lib_combat:
		char_player.add_animation_library(&"combat", lib_combat)

	# Build BlendSpace1D: 0=Idle → WALK_SPEED=Walk → SPRINT_SPEED=Sprint
	var bs := AnimationNodeBlendSpace1D.new()
	bs.min_space = 0.0
	bs.max_space = SPRINT_SPEED

	var n_idle := AnimationNodeAnimation.new()
	n_idle.animation = &"locomotion/Idle"
	bs.add_blend_point(n_idle, 0.0)

	var n_walk := AnimationNodeAnimation.new()
	n_walk.animation = &"locomotion/Walk"
	bs.add_blend_point(n_walk, WALK_SPEED)

	var n_sprint := AnimationNodeAnimation.new()
	n_sprint.animation = &"locomotion/Sprint"
	bs.add_blend_point(n_sprint, SPRINT_SPEED)

	_anim_tree = AnimationTree.new()
	_anim_tree.tree_root = bs
	_body.add_child(_anim_tree)

	# root_node: AnimationTree (at Character/AnimationTree) needs to resolve tracks
	# from the same root that char_player uses — the SuperheroMale GLTF root.
	# From the AnimationTree, that is one level up then into SuperheroMale.
	_anim_tree.root_node = NodePath("../SuperheroMale")

	# anim_player: _body.get_path_to() works here because char_player has been
	# in the scene tree since load time (not created dynamically in _ready).
	var player_rel: String = str(_body.get_path_to(char_player))
	_anim_tree.anim_player = NodePath("../" + player_rel)
	_anim_tree.active = true

	print("[CharAnim] anim_player='", _anim_tree.anim_player,
		"'  root_node='", _anim_tree.root_node, "'  active=", _anim_tree.active)

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_anim_tree) or not _body:
		return
	var hspeed: float = Vector2(_body.linear_velocity.x, _body.linear_velocity.z).length()
	_anim_tree.set("parameters/blend_position", hspeed)

# ── helpers ──────────────────────────────────────────────────────────────────

func _extract_library(source_path: String, anim_names: Array) -> AnimationLibrary:
	var packed: PackedScene = load(source_path) as PackedScene
	if not packed:
		push_error("CharacterAnimation: cannot load " + source_path)
		return null

	var root: Node = packed.instantiate()
	var src_player: AnimationPlayer = _find_type(root, "AnimationPlayer") as AnimationPlayer
	if not src_player:
		push_error("CharacterAnimation: no AnimationPlayer in " + source_path)
		root.free()
		return null

	var lib := AnimationLibrary.new()
	for raw_name in anim_names:
		var name: String = raw_name as String
		var anim: Animation = _find_anim_exact(src_player, name)
		if anim:
			var copy: Animation = anim.duplicate()
			copy.loop_mode = Animation.LOOP_LINEAR
			lib.add_animation(name, copy)
		else:
			push_warning("CharacterAnimation: '", name, "' not found in ", source_path.get_file())

	root.free()
	return lib

func _find_type(root: Node, type_name: String) -> Node:
	if root.is_class(type_name):
		return root
	for child: Node in root.get_children():
		var found: Node = _find_type(child, type_name)
		if found:
			return found
	return null

func _find_anim_exact(player: AnimationPlayer, exact_name: String) -> Animation:
	for lib_name: StringName in player.get_animation_library_list():
		var lib: AnimationLibrary = player.get_animation_library(lib_name)
		if lib.has_animation(exact_name):
			return lib.get_animation(exact_name)
	return null

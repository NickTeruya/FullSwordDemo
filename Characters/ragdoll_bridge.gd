extends Node

@export var superhero_male_path: NodePath
@export var collision_shape_path: NodePath
@export var movement_node_path: NodePath
# The AnimationPlayer is created at runtime by character_animation.gd and added
# as a child of Character. Assign this path in the inspector if you know the name
# (default: "../AnimationPlayer" from this node). If left empty, _ensure_anim_player()
# will search the parent's children automatically.
@export var animation_player_path: NodePath

var _superhero: Node3D
var _collision_shape: CollisionShape3D
var _movement_node: Node
var _anim_player: AnimationPlayer

func _ready() -> void:
	# PROCESS_MODE_ALWAYS so this node can re-enable things even if Character is disabled.
	process_mode = Node.PROCESS_MODE_ALWAYS

	_superhero = get_node(superhero_male_path) as Node3D
	_collision_shape = get_node(collision_shape_path) as CollisionShape3D
	_movement_node = get_node(movement_node_path)

	if not _superhero:
		push_error("RagdollBridge: superhero_male_path not found")
		return

	_superhero.ragdoll_started.connect(_on_ragdoll_started)
	_superhero.ragdoll_stopped.connect(_on_ragdoll_stopped)

func _on_ragdoll_started() -> void:
	if _collision_shape:
		_collision_shape.set_deferred("disabled", true)
	if _movement_node:
		_movement_node.process_mode = Node.PROCESS_MODE_DISABLED
	_ensure_anim_player()
	if _anim_player:
		print("[RagdollBridge] pausing AnimationPlayer '", _anim_player.name, "'")
		_anim_player.pause()
	else:
		print("[RagdollBridge] WARNING: no AnimationPlayer found — bones may still be driven by animation")

func _on_ragdoll_stopped() -> void:
	if _collision_shape:
		_collision_shape.set_deferred("disabled", false)
	if _movement_node:
		_movement_node.process_mode = Node.PROCESS_MODE_INHERIT
	if _anim_player:
		print("[RagdollBridge] resuming AnimationPlayer -> Idle")
		if _anim_player.has_animation("Idle"):
			_anim_player.play("Idle")
		else:
			_anim_player.play()

# Resolves the AnimationPlayer lazily so it's found even though it's created
# at runtime by character_animation.gd after the scene is ready.
func _ensure_anim_player() -> void:
	if _anim_player:
		return
	# Try the exported path first
	if animation_player_path and not animation_player_path.is_empty():
		_anim_player = get_node_or_null(animation_player_path) as AnimationPlayer
		if _anim_player:
			print("[RagdollBridge] AnimationPlayer found via exported path: ", animation_player_path)
			return
	# Fallback: search siblings (children of this node's parent)
	var parent: Node = get_parent()
	if parent:
		for child: Node in parent.get_children():
			if child is AnimationPlayer:
				_anim_player = child as AnimationPlayer
				print("[RagdollBridge] AnimationPlayer found by search: ", _anim_player.name)
				return
	print("[RagdollBridge] AnimationPlayer not found by path or search")

extends Node3D

@export var target: Node3D

func _ready() -> void:
	if not target:
		target = get_parent().get_node_or_null("Character") as Node3D

func _physics_process(_delta: float) -> void:
	if target:
		global_position = target.global_position + Vector3(0.0, 1.0, 0.0)

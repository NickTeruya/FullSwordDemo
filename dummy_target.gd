class_name DummyTarget
extends Node3D

## A stationary target used for testing weapon hits and ragdoll responses.
## Owns a QuaterniusRagdoll instance and a HurtArea3D component.
## Implements take_damage() which is called by the HurtArea3D when a
## HitArea3D overlaps.

@export var max_health: float = 100.0

var _health: float
var _ragdoll: Node = null


func _ready() -> void:
	_health = max_health
	# Find the QuaterniusRagdoll child so we can trigger its ragdoll on hit
	_ragdoll = get_node_or_null("QuaterniusRagdoll")
	print("[DummyTarget] ready, health: ", _health)


func take_damage(damage: float, impulse: Vector3, hit_position: Vector3) -> void:
	_health -= damage
	print("[DummyTarget] HIT — damage: ", damage,
		" impulse: ", impulse,
		" pos: ", hit_position,
		" health remaining: ", _health)

	# Trigger ragdoll on first significant hit
	if _ragdoll and _ragdoll.has_method("activate_ragdoll"):
		_ragdoll.activate_ragdoll(impulse, hit_position)

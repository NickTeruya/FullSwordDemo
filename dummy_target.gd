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
	var anim_player := find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player:
		anim_player.play("Idle")


func take_damage(damage: float, impulse: Vector3, hit_position: Vector3) -> void:
	if _health <= 0.0:
		if _ragdoll and _ragdoll.has_method("activate_ragdoll"):
			_ragdoll.activate_ragdoll(impulse, hit_position)
		return

	_health -= damage
	print("[DummyTarget] HIT — damage: ", damage,
		" impulse: ", impulse,
		" pos: ", hit_position,
		" health remaining: ", _health)

	if _health <= 0.0 and _ragdoll and _ragdoll.has_method("activate_ragdoll"):
		_health = 0.0
		var death_impulse: Vector3 = impulse.normalized() * 20.0
		_ragdoll.activate_ragdoll(death_impulse, hit_position)
		print("[DummyTarget] DEAD — death ragdoll triggered")
		return

	# Forward hit to ragdoll threshold router (may stagger or ragdoll)
	if _ragdoll and _ragdoll.has_method("activate_ragdoll"):
		_ragdoll.activate_ragdoll(impulse, hit_position)

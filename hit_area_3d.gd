class_name HitArea3D
extends Area3D

## Hitbox component: deals damage when it overlaps a HurtArea3D.
## Lives on layer 4 (hitboxes). Detects nothing itself (mask 0).
## Hurtboxes are responsible for detecting hitboxes.

## Damage this hit deals. Set per-weapon or per-attack.
@export var damage: float = 10.0

## Force impulse applied to whatever is hit, in the swing direction.
## Used for ragdoll knockback. Direction comes from the hitbox's
## global transform.basis.z (forward) at the moment of contact.
@export var impulse_strength: float = 8.0


func _ready() -> void:
	# Hitbox is on layer 4, detects nothing (mask 0).
	# It's the hurtbox's job to scan for us.
	collision_layer = 0b1000  # bit 4 = layer 4 (hitboxes)
	collision_mask = 0
	# Disabled by default — only active during a swing window.
	monitoring = false
	monitorable = true

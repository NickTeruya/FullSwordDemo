class_name HurtArea3D
extends Area3D

## Hurtbox component: detects when a HitArea3D overlaps and notifies
## its owner. Lives on layer 5 (hurtboxes), masks layer 4 (hitboxes).
##
## Usage: add as child of any node that can take damage. The owner
## should implement take_damage(amount, impulse, hit_position).

signal hit_taken(damage: float, impulse: Vector3, hit_position: Vector3)


func _ready() -> void:
	collision_layer = 0b10000  # bit 5 = layer 5 (hurtboxes)
	collision_mask = 0b1000    # bit 4 = detects layer 4 (hitboxes)
	monitoring = true
	monitorable = false
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area3D) -> void:
	var hit_area := area as HitArea3D
	if hit_area == null:
		return

	# Compute impulse direction from the hitbox's forward vector
	# at the moment of contact. This carries the swing's direction.
	var impulse := -hit_area.global_transform.basis.z * hit_area.impulse_strength
	var hit_pos := hit_area.global_position

	# Emit signal so the owner can react (HUD, sound, ragdoll, etc.)
	hit_taken.emit(hit_area.damage, impulse, hit_pos)

	# Duck-typed: if owner has take_damage(), call it.
	if owner and owner.has_method("take_damage"):
		owner.take_damage(hit_area.damage, impulse, hit_pos)

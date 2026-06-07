class_name WeaponResource
extends Resource

## Data template for a weapon. Create .tres files from this class
## to define specific weapons (sword.tres, spear.tres, etc.) without
## duplicating scenes or code.

## Display name, used for debug and eventually UI.
@export var weapon_name: String = "Unnamed"

## Damage dealt per hit. Combined with the HitArea3D's damage field —
## the weapon's resource is the source of truth, the HitArea3D reads it.
@export var damage: float = 25.0

## Force impulse magnitude applied to the target on hit (for ragdoll
## knockback). Heavier weapons hit harder.
@export var impulse_strength: float = 12.0

## How long a single swing takes, in seconds. Shorter = faster weapon.
@export var swing_duration: float = 0.35

## Total arc swept by the swing, in degrees. A sword might be 120,
## a spear thrust might be 30 (mostly forward, not sweeping).
@export var swing_arc_degrees: float = 120.0

## Cooldown between swings, in seconds. Prevents spam.
@export var swing_cooldown: float = 0.2

## Mass of the weapon when it becomes a free physics object.
## Affects momentum transfer, throwing, lying-on-the-ground feel.
@export var mass: float = 2.5

## Reach from the holding hand to the weapon's tip. Used for
## positioning the hitbox and sizing collisions. Tune per-weapon.
@export var reach: float = 1.0

## Optional: visual mesh override. If null, the weapon scene's
## default mesh is used. Lets you reuse one weapon.tscn with
## different visuals.
@export var mesh_override: PackedScene = null

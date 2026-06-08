# Full Sword Demo

Physics-based melee combat prototype inspired by Half Sword.
Built in Godot 4 with Jolt physics.

## What This Is
A prototype exploring hybrid ragdoll combat — animation-driven movement
with physics-driven hit response. Not a finished game.

## Running the Project
Open in Godot 4.4+. Run ragdoll_physics.tscn (F5).

## Controls
- WASD — move
- Shift — sprint
- Space — jump
- C — crouch
- Left Mouse — swing weapon
- T — ragdoll debug toggle (also triggers nearby dummy — known issue)
- Mouse — camera orbit
- Scroll Wheel — camera zoom

## Project Structure
- character_movement.gd — RigidBody3D locomotion + animation state
- quaternius_ragdoll.gd — ragdoll controller (stagger/death/influence)
- weapon_controller.gd — swing arc, hitbox enable/disable
- characters_quaternius/ — Quaternius Superhero Male rig + ragdoll scene
- characters/ — UAL1.glb, UAL2.glb animation source assets

## Session Notes
See SESSION_NOTES.md for full development history.

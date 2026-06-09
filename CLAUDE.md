# Full Sword Demo - Project Context

## Engine & Language
- Godot 4 (not Godot 3 — reject any Godot 3 patterns or deprecated node names)
- GDScript preferred over C#
- Use strict type hints on all new scripts
- Currently on Godot 4.6.3 stable

## Project Goal
Physics-based melee combat prototype inspired by Half Sword.
Focus: ragdoll/joint-based limb control, force-driven interactions, emergent physics behavior.

## Current Scope (Prototype Phase)
- One playable character with physics-driven body
- Basic limb response to applied forces
- Simple test environment (flat plane, maybe one obstacle)

## Out of Scope Until Further Notice
- UI / menus / HUD
- Multiplayer / networking
- Audio
- Visual polish, particles, shaders
- Enemy AI beyond placeholder

## Conventions
- One scene per major game object (character, environment, props)
- Use signals for inter-node communication — avoid direct node references where possible
- Physics objects use RigidBody3D or PhysicalBone3D — not CharacterBody
- Keep scripts short and single-responsibility

## Verification
- After any change, tell me what to run/test in Godot and what "working" looks like
- Do not claim success — show me what to look for

## When Stuck
- State the constraint clearly before proposing a workaround
- Prefer the simpler Godot-native solution over a clever custom one

## Known Issues
- **PhysicalBoneSimulator3D regression in Godot 4.3+**: Simulator reports 
  `active = true` and `physical_bones_start_simulation()` succeeds without 
  errors, but no physics actually runs. Character stays rigid even with 
  AnimationPlayer paused and influence at 1.0. Investigated thoroughly in 
  Session 2 and ruled out: bone lookup mismatch, animation conflict, Jolt 
  vs Godot Physics engine choice, scale chain in scene tree, Motion Scale 
  on Skeleton3D. References: Godot issues #94831, #96202, #100843, #95679.
- See SESSION_NOTES.md for architecture decisions and what's already built.

## Current Decision Point
Hybrid ragdoll (signal-based architecture) is fully implemented but blocked 
by the engine regression above. Next session validates whether ANY ragdoll 
works in this Godot/rig combination using the simplest possible setup before 
re-attempting the full architecture. If even minimal ragdoll fails, engine 
alternatives (Unreal, Unity) will be evaluated.

## Output Efficiency
- Prefer str_replace surgical edits over full file rewrites. Only rewrite a full file if more than 50% of it is changing.
- Never print full file contents to terminal. Write diagnostic output to tmp/ files instead.

## Formatting
- Never use em dashes in any output. Use a comma, period, or rewrite the sentence instead.
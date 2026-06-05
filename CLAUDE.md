# Full Sword Demo - Project Context

## Engine & Language
- Godot 4 (not Godot 3 — reject any Godot 3 patterns or deprecated node names)
- GDScript preferred over C#
- Use strict type hints on all new scripts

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

## Control Scheme
- WASD — movement (implemented)
- Mouse (always captured during play) — camera look and weapon swing direction
- Left mouse held + mouse drag — wind up swing, weapon follows mouse
- Left mouse released — execute swing, weapon becomes physics object on contact
- Right mouse held — block/parry stance
- Right mouse released after holding — push/shove
- Q or Middle Mouse — snap camera behind character
- Scroll wheel — camera zoom
- Escape — release mouse cursor

## Input Architecture
- Mouse is always captured during gameplay — no visible cursor
- Camera and weapon swing share mouse input but are on different axes
- Never use right mouse button for camera orbit
- Combat input is mouse-driven for skill expression — avoid button-press attacks

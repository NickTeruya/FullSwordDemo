# Full Sword Demo

A physics-based melee combat prototype built in Godot 4, inspired by Half Sword.
Features hybrid ragdoll characters, animation-driven sword combat with hitbox timing,
PBR environments, and emergent physics interactions.

![Full Sword Demo — castle courtyard](docs/screenshot_courtyard.png)

---

## Screenshots

![Courtyard — establishing shot](docs/screenshot_courtyard.png)

![Combat — ragdoll on impact](docs/screenshot_combat.png)

---

## Gameplay

**Hit reaction (stagger system):**

![Hit Reaction](docs/hit_reaction.gif)

**Death collapse:**

![Death Collapse](docs/death_collapse.gif)

---

## What This Is

A playable combat prototype built around a gameplay-first philosophy, and an
examination of open-source game engines, assets, and physics systems. No narrative,
no progression, no UI. Just a sword, two targets, and emergent ragdoll moments that
are either hilarious, brutal, or both.

The design pillars are systems-first: short time to kill, high stakes per exchange,
ragdoll on significant impact, weapon momentum that matters. The goal was one
"oh my god" moment — swing a sword, connect, watch the physics react. That moment
exists.

This is deliberately not an RPG. It's a combat systems prototype.

---

## What This Is Also

An experiment in agentic AI-assisted development.

I'm a staff engineer in healthcare IT with 15 years of experience in system design,
technical leadership, and complex integrations. I don't write code day-to-day. This
project documents what happens when you apply staff engineering principles —
architectural thinking, workflow discipline, systematic debugging, honest scope
management — to game development using AI as the implementation layer.

The workflow:
- **Claude.ai** — architect and thinking partner. Design decisions, diagnosis,
  prompt authoring.
- **Claude Code** — implementation workhorse. File edits, scene authoring,
  diagnostics.
- **Godot MCP server** — programmatic scene access from Claude Code.
- **Me** — designer, orchestrator, tester. F5 and report back.

The commit history and `SESSION_NOTES.md` are intentional artifacts. The workflow
is as much the point as the game.

---

## Technical Highlights

- **Hybrid ragdoll system** using `PhysicalBoneSimulator3D` with continuous
  simulation and influence blending — avoids T-pose snap on stagger recovery
- **Animation-driven sword swing** with hitbox timing via playback percentage
  polling (Method Call Tracks deleted on GLB reimport — documented workaround)
- **RigidBody3D weapon** tracking RightHand bone via `BoneAttachment3D`
- **Stagger system** blending between animation and ragdoll via influence parameter
- **Death collapse** via ease-out sine tween rather than instant ragdoll snap
- **Quaternius Ranger outfit** skinned to GeneralSkeleton via EditorScript —
  Mixamo→Humanoid bone name remap across 65 bind entries per mesh
- **PBR materials** throughout (Poly Haven CC0 assets — cobblestone floor,
  castle wall slates)
- **Castle courtyard environment** built entirely with CSGBox3D primitives,
  segmented walls for correct texture tiling, OmniLight3D torch lighting,
  golden hour procedural sky

---

## Controls

| Input | Action |
|---|---|
| WASD | Move |
| Mouse | Camera |
| Left Click | Swing |
| Space | Jump |
| C | Crouch |
| Shift | Sprint |
| T | Ragdoll debug toggle |

---

## Stack

- **Engine:** Godot 4.6.3, GDScript, Jolt physics
- **Characters:** Quaternius Modular Fantasy (CC0)
- **Animations:** UAL animation library
- **Textures:** Poly Haven PBR sets (CC0)

---

## Project Structure

```
SESSION_NOTES.md     — per-session log of decisions, findings, and deferred work
AGENTIC_FLOW.md      — workflow rules governing the human/AI collaboration
CLAUDE.md            — engine conventions and project constraints for Claude Code
FULLSWORD_DEMO_SPEC.md — design spec and success criteria
docs/                — design documents and EditorScripts from the build process
```

---

## Status

Prototype. The physics moments are there. Everything else is deliberately deferred.

---

## Where This Goes Next

Full Sword Demo v1 is a complete prototype. The combat loop works, the
physics character animates and ragdolls, the environment is presentable,
and the repository ships as a portfolio artifact demonstrating an
agentic AI-assisted development workflow.

The next phase of the project — v2 — starts fresh with an intentional
architecture informed by everything v1 taught. Three planning documents
in `docs/` capture the direction:

- **[docs/REFERENCES.md](docs/REFERENCES.md)** — design north stars for
  v2. Sandfire by Kmitt as the primary architectural reference, with
  Celeste and Warframe as aspirational feel references.
- **[docs/V2_ARCHITECTURE.md](docs/V2_ARCHITECTURE.md)** — the v2
  architecture spec. CharacterBody3D player, animation-driven combat
  with root motion, explicit two-layer state machine, cancel windows
  and input buffering as first-class feel systems, and a minimal
  roguelite run loop.
- **[docs/WORKFLOW_REFLECTION.md](docs/WORKFLOW_REFLECTION.md)** —
  a meta-reflection on the 18-session agentic workflow that produced
  v1. The workflow is the bigger artifact; the game is the proof.

v2 will live in a separate repository. This repository remains as the
v1 prototype: working, playable, and documented.

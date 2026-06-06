# Full Sword Demo — Session Notes

Walkthrough: https://forum.godotengine.org/t/quaternius-humanoid-ragdoll-setup-walkthrough/133301
Working reference repo (humanoid base): https://github.com/BoQsc/godot-demo-projects/tree/quaternius-ragdoll-walkthrough/3d/ragdoll_physics/characters_quaternius
Working reference repo (with Human Base character): https://github.com/BoQsc/godot-demo-projects/tree/quanternius-ragdoll-walkthrough-human-base/3d/ragdoll_physics/characters_quaternius

## Session 1 (complete)
**Outcome**: Working physics character with locomotion.

Built:
- RigidBody3D character with WASD movement and rotation
- Pattern B mouse camera (CameraPivot → SpringArm3D → Camera3D)
- Dirt ground plane environment
- Quaternius Superhero Male rig integrated
- UAL1 retargeting with SkeletonProfileHumanoid for animations
- Animations working: Idle, Walk, Sprint, Jump (Jump_Start/Jump_Land), 
  Crouch (Crouch_Idle/Crouch_Fwd)
- Crouch bound to C key (Left Ctrl had system conflict)
- Git version control established

## Session 2 (architecture complete, blocked by engine bug)
**Outcome**: Hybrid ragdoll architecture fully built; PhysicalBoneSimulator3D 
does not actually simulate when activated.

### Architecture Built
- **Inherited character scene**: `res://Characters/SuperheroMale.tscn` 
  (inherited from Superhero_Male_FullBody.gltf)
- **Physical skeleton generated** via Skeleton3D → Create Physical Skeleton
- **Bone cleanup script**: `res://tools/cleanup_physical_bones.gd`
  - Removes 31 finger/toe/eyebrow bones, leaves ~20 meaningful body bones
  - EditorScript — run via File → Run in script editor
- **Ragdoll controller**: `res://Characters/ragdoll_controller.gd`
  - Attached to root of inherited character scene
  - Signals: `ragdoll_started`, `ragdoll_stopped`
  - Methods: `ragdoll_start()`, `apply_hit(impulse, bone_name)`, 
	`apply_hit_gravity_only()` (debug)
  - Uses physical_bones_start_simulation/stop_simulation on PhysicalBoneSimulator3D
  - Bone lookup matches "Spine" against "Physical Bone Spine" via ends_with
- **Ragdoll bridge**: `res://Characters/ragdoll_bridge.gd`
  - Attached to RagdollBridge child of Character RigidBody3D in test_scene
  - Listens to ragdoll signals, disables CollisionShape3D + pauses 
	AnimationPlayer + disables movement script during ragdoll
  - Exported NodePaths: superhero_male_path, collision_shape_path, 
	movement_node_path, animation_player_path

### Scene Structure
TestScene (test_scene.tscn)
├── WorldEnvironment
├── DirectionalLight3D
├── Ground
├── Character (RigidBody3D, character_movement.gd)
│   ├── CollisionShape3D
│   ├── CharacterAnimation (AnimationPlayer, character_animation.gd)
│   ├── SuperheroMale (instance of SuperheroMale.tscn, ragdoll_controller.gd)
│   └── RagdollBridge (Node, ragdoll_bridge.gd)
└── CameraPivot
└── SpringArm3D
└── Camera3D

### Test Code Currently in character_movement.gd
TEMP block in `_physics_process` that triggers ragdoll on T key press. 
Marked with `# TEMP: ragdoll test — remove before shipping`. 
Currently calls `apply_hit_gravity_only()` for diagnostic purposes.

### What Was Investigated and Ruled Out
1. Ternary operator type mismatch in test code — fixed
2. Bone name lookup mismatch ("Spine" vs "Physical Bone Spine") — fixed with ends_with
3. PhysicalBoneSimulator3D active state — fixed (set true on ragdoll_start, 
   false on stop, false in _ready to prevent launch-throw)
4. Jolt physics frame timing for impulse — added multiple await physics_frame, 
   still errors with "no physics space"
5. AnimationPlayer overpowering physics — confirmed by pausing it; character 
   still doesn't fall under gravity
6. Jolt vs Godot Physics — tested both engines, same null behavior
7. Scale chain in scene tree — all nodes verified at (1, 1, 1)
8. Motion Scale on Skeleton3D — was 0.949, set to 1.0, no change in behavior

### What Was NOT Tried (next session candidates)
1. Official Godot Platformer 3D demo with updated October 2025 ragdoll setup 
   as a reference baseline
2. Manual PhysicalBone3D setup (skip auto-generated, build ~10 bones by hand)
3. Different rig source (Mixamo, Godot example human) to rule out 
   Quaternius/UAL-specific issues
4. CallbackModeProcess matching between AnimationPlayer and Skeleton3D 
   (TokageItLab suggestion from issue #96202)
5. SkeletonModifier3D order — PhysicalBoneSimulator should come after any 
   IK modifiers

## Session 3 Plan
**Timebox: 2 hours.** Goal: Determine if Godot 4 is viable for this project.

Test the simplest possible ragdoll setup outside the current scene complexity:
1. Open Godot's official Platformer 3D demo with the updated ragdoll example
2. Verify their ragdoll works on this machine
3. If yes: diff their setup against ours to find what's different
4. If no: Godot 4 is the wrong engine right now — evaluate alternatives

Decision criteria for engine switch:
- If basic ragdoll still doesn't work after this test, seriously consider 
  Unreal Engine (Half Sword is built in Unreal — gold standard for physics 
  melee)
- Don't switch until we have data, not before

## Session 3 — Engine Viability Validation

**Goal:** Determine if Godot 4 is viable before re-attempting full ragdoll architecture.

**Outcome:** ✅ Godot 4.6.3 ragdoll physics confirmed working on this machine.

**What we did:**
- Installed and ran official `godot-demo-projects/3d/ragdoll_physics/` demo
- Spacebar spawns ragdolls; PhysicalBoneSimulator3D runs as expected
- Settled bodies confirmed gravity, collision, and joint simulation all functional

**Conclusion:** The Session 2 blocker is local to our setup, not an engine-wide
regression. Unreal switch is off the table.

**Hypothesis for next session:**
The Quaternius walkthrough deletes a "Physical Bone root" helper bone that
Godot auto-generates. Our Session 2 cleanup removed 31 finger/toe bones but
may have missed this. Worth testing before full rebuild.

**Next session plan:**
1. Quick test: open Session 2 character, check for "Physical Bone root" 
   under PhysicalBoneSimulator3D. Delete and retest.
2. If that doesn't resolve it, follow Quaternius walkthrough end-to-end on 
   a fresh scene. Build ragdoll-first, graft locomotion after.

**References saved:** [3 URLs from above]

## Session 4 — Ragdoll Working

**Outcome:** ✅ RAGDOLL WORKING. Quaternius mannequin simulates correctly
when PhysicalBoneSimulator3D is activated.

**Strategic approach:** Path B — forked working ragdoll_physics demo as 
new baseline, grafted our assets in following the Quaternius walkthrough.

**Key technical findings:**
- Default PhysicalBone joint type in Godot 4.6.3 is Pin, not Cone. 
  Cone joints couldn't be configured via multi-select Inspector. 
  Pin joints work fine for prototype.
- Jolt Physics requires uniform scaling on collision shapes. Use the 
  CapsuleShape3D's Radius/Height properties, NOT Transform → Scale.
- Capsule height auto-adjusts to >= 2× radius (geometric constraint).
- The "Physical Bone Root" helper bone deletion (Session 3's hypothesis) 
  was correct but insufficient on its own.

**What's deferred:**
- Joint type → Cone (would need per-bone configuration; pin is fine 
  for prototype)
- Bone sizing precision (current shapes are "good enough")
- Full walkthrough steps 14-21 (spawn-script integration)
- Locomotion + camera graft from master branch

**Next session:**
- Bring locomotion/camera from master branch back into ragdoll-rebuild
- Wire ragdoll activation to gameplay (hit detection, key press, etc.)
- Test ragdoll-on-impact scenarios

# Full Sword Demo — Session Notes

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

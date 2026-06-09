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

## Session 5 — Locomotion + Camera Rebuild on ragdoll-rebuild branch

**Outcome:** ✅ Full playable character controller working. WASD movement, jump,
sprint, mouse camera, ragdoll toggle (T) all functional.

### What Was Built
- Cleaned demo scene (ragdoll_physics.tscn) — removed Mannequiny showcase
  ragdolls, CSGCombiner staircase geometry, demo Help label, demo root script
- Restructured Character as RigidBody3D with CapsuleShape3D, QuaterniusRagdoll
  nested inside
- Camera ported from master: CameraPivot → SpringArm3D → Camera3D with mouse
  look, scroll-zoom, snap-behind
- WASD locomotion ported from master and adapted to current scene structure
- Collision layer scheme established: 1=world, 2=character_body, 3=ragdoll_bones

### Key Technical Findings
- **Jolt force application broken in this scene config.** `apply_central_force`
  was being silently absorbed — bodies never moved from forces, but direct
  `linear_velocity =` assignment worked. Spent significant debugging time
  before confirming via Godot forum thread (boats RigidBody3D issue).
- **Workaround: velocity-based movement.** Replaced force/damping math with
  direct velocity assignment each frame, preserving Y for gravity/jump.
  Legitimate pattern used in shipped Godot games, not a hack.
- **Inertia must be set manually** (10,10,10) for force-based control to even
  attempt to work, but ultimately not enough — velocity assignment was the
  real fix.
- **Self-collision between Character capsule and ragdoll bones.** Moved
  PhysicalBones to layer 3, capsule masks only layer 1. No more spinning in
  place.
- **Ground ray check origin matters.** Capsule offset Y=0.9 meant ray from
  global_position fired underground; fixed by raycasting from slightly above
  feet to slightly below.

### Scene Structure at End of Session
RagdollPhysics
├─ WorldEnvironment
├─ DirectionalLight3D
├─ CameraPivot
│   └─ SpringArm3D
│       └─ Camera3D
├─ Ground (CSGBox3D)
└─ Character (RigidBody3D, layer 2 mask 1)
├─ CollisionShape3D (Capsule)
└─ QuaterniusRagdoll (instanced)

### Input Map Added
- move_forward (W), move_back (S), move_left (A), move_right (D)
- jump (Space)
- attack (Left Mouse — added but not yet wired)
- T for ragdoll toggle (still hardcoded in quaternius_ragdoll.gd)

**Tagged:** milestone/locomotion-working

---

## Session 6 — Weapon System + Hit Detection + Agentic Flow

**Outcome:** ✅ Phase 1 success condition from spec achieved. Swing weapon
at target, hit registers, ragdoll activates. Full combat loop working.

### Strategic Decision
After locomotion milestone, chose weapon-first over hit-triggered-ragdoll-first
because a swinging weapon is immediately visceral and sets up the natural
next step. Researched best practices via Godot forum, GDQuest hitbox/hurtbox
pattern article, and Dre Dyson's Area3D pitfall posts before designing.

### Architecture Built (Scalable, Resource-Based)
- **WeaponResource (Resource class)** — data template for any weapon. Fields:
  damage, impulse_strength, swing_duration, swing_arc_degrees, swing_cooldown,
  mass, reach, mesh_override. Swap weapons by editing .tres, not code.
- **sword.tres** — first concrete weapon definition
- **HitArea3D (Area3D subclass)** — reusable hitbox component. Configures
  itself on layer 4, mask 0. Carries damage and impulse_strength.
- **HurtArea3D (Area3D subclass)** — reusable hurtbox component. Layer 5,
  mask 4. Detects hitboxes, calls owner.take_damage() via duck typing.
  Emits hit_taken signal.
- **weapon.tscn** — generic weapon scene. RigidBody3D + CollisionShape3D +
  MeshInstance3D + HitArea3D (with oversized hitbox per Dark Souls precedent).
- **WeaponController (Node)** — attached to Character. Spawns weapon from
  resource, drives kinematic swing arc, toggles hitbox collision during
  swing window.
- **WeaponHolder (Node3D)** — anchor point on Character for held weapon.
  Currently positioned at (0.4, 1.2, 0) — guess, since Quaternius mannequin
  isn't animated. Weapon offset Vector3(0, 0, 1.0) inside the holder so
  grip is at the holder and blade extends forward.
- **DummyTarget (scene)** — second QuaterniusRagdoll with HurtArea3D
  (capsule, generous radius 0.5). Implements take_damage() which prints hit
  info and calls activate_ragdoll() on its child mannequin.

### Collision Layer Scheme Finalized
- 1: world
- 2: character_body
- 3: ragdoll_bones
- 4: hitboxes (weapons deal damage)
- 5: hurtboxes (targets receive damage)
- 6: weapons (the held weapon body itself, separated from character to
  avoid self-collision)

### Key Technical Findings (preserved for future reference)
- **Disable CollisionShape3D, not Area3D.** Per Dre Dyson research,
  disabling the Area3D leaves queued signals in flight causing duplicate
  hits one frame later. The pattern is implemented in weapon_controller.gd
  _set_hitbox_active() with a comment for posterity.
- **Held weapon must be on its own collision layer** or it pushes the
  parent Character RigidBody around. Helicopter-spinning was the symptom.
- **Strict GDScript types caught real bugs.** lerp() returns Variant —
  must use lerpf() with explicit float type. Loop variables need explicit
  type annotation per CLAUDE.md convention.
- **MCP-generated .tscn files work** when the MCP server can't directly
  create scenes — Claude Code can author Godot scenes as text. Some node
  property edits still need GUI.

### Agentic Flow Established
- New workflow: this chat = architect, Claude Code = workhorse, MCP server
  = scene access. Documented in AGENTIC_FLOW.md.
- Loop: discuss in chat → tight prompt to Claude Code → human pastes →
  Claude Code executes → human tests F5 → screenshot back to chat → iterate
- File created: AGENTIC_FLOW.md (committed)

### What's Working
- Full character controller (Session 5 carryover)
- Resource-based weapon definition and spawning
- Click-to-swing with cooldown
- Hitbox toggling during swing window only
- Hit detection on target
- Impulse direction computed from weapon's forward vector at moment of contact
- Ragdoll activation on dummy mannequin from hit
- Damage accumulating (currently goes negative, no death state yet)

### What's Deferred to Future Sessions
- **Per-bone hurtboxes for zone-based damage** (head/chest critical, limbs
  chip per spec). Architecture supports it — just add multiple HurtArea3D
  children with bone attachments.
- **Weapon "free state" on contact** — spec calls for weapon becoming a
  physics object on hit (sword sticking, spear pinning). Currently weapon
  stays kinematic.
- **Death state on the dummy** — currently keeps taking hits past 0 health.
- **Swing arc improvements** — currently a Y-axis horizontal sweep that
  looks weak from default camera angle. Diagonal or vertical chop would
  read better.
- **Hand-positioned weapon attachment** — currently a Node3D guess at
  (0.4, 1.2, 0). Proper BoneAttachment3D when character has rigged animation.
- **Player can be hit too** — dummy is the only target with a hurtbox.
  Adding one to Character closes the symmetry.
- **Crouch handler** — input action exists, animation hooks exist on
  master branch, just needs handler wired back in.

### Next Session Candidates
1. Weapon free-state-on-contact (spec's "weapon becomes a physics object")
2. Per-bone hurtboxes for damage zones
3. Death state and dummy reset/respawn
4. Player hurtbox so self-damage is possible
5. Iterate on swing feel — arc angle, swing duration, animation tweening

**Tagged:** milestone/combat-loop-working

## Session 7 — Planned Priorities

Before any new feature work, address findings from Session 6's
post-session reflection (see AGENTIC_FLOW.md "Lessons from Session 6"
for full context). These are debt items that will compound if left.

### Pre-flight Checks
1. **Verify `activate_ragdoll(impulse, hit_position)` exists on
   `quaternius_ragdoll.gd`** with that exact signature. The
   `dummy_target.gd` hit pipeline calls it behind a `has_method`
   guard — if the method is missing the call silently no-ops and
   you'd burn a debug cycle wondering why the dummy doesn't react.
2. **MCP capability audit.** Enumerate what the Godot MCP server's
   actual tool surface is. Document results in AGENTIC_FLOW.md
   under a new "MCP Capabilities" section.

### Code Cleanup
3. **Damage/impulse single source of truth.** Today the values are
   defined in three places (WeaponResource defaults, HitArea3D
   @export defaults, sword.tres). Decision needed: keep
   WeaponResource as the source of truth and remove HitArea3D
   @exports, OR remove WeaponResource and put everything on
   HitArea3D. Pick one, implement, verify only one place defines
   the numbers.
4. **Remove dead declarations:**
   - `HITBOX_FORWARD_OFFSET` in weapon_controller.gd (declared,
     never used)
   - `reach` on WeaponResource (unused)
   - `mesh_override` on WeaponResource (unused)
   - Hardcoded `mass = 2.5` in weapon.tscn (overwritten at spawn
     time — either remove from scene or commit to scene-as-default)
5. **Run a dead-declaration audit pass.** Grep all .gd files for
   @export/const/var declarations never referenced elsewhere. Catch
   speculative scaffolding before it accumulates further.

### Scene File Verification
6. **dummy_target.tscn structural review.** The file was authored
   as raw text with several unverified guesses (random unique_id
   integers, omitted [gd_scene] uid=, ext_resource id chosen against
   an inconsistent numbering scheme in the parent). Open in editor,
   save once, confirm no console errors/warnings. Same check for
   the DummyTarget instance entry in ragdoll_physics.tscn.

### After Cleanup — Feature Work Candidates
Pick one of these for Session 7's main work (in rough priority):
1. **Weapon free-state-on-contact** — spec's "weapon becomes a
   physics object on hit." Highest impact for prototype feel
   ("oh my god" moments).
2. **Per-bone hurtboxes** — head/chest critical, limbs chip per
   spec. Sets up the zone-based damage model.
3. **Death state** — dummy currently keeps taking hits past 0
   health. Add a death + reset/respawn cycle.
4. **Player hurtbox** — dummy is the only target with a hurtbox.
   Adding one to Character closes the symmetry.
5. **Swing arc improvements** — current Y-axis horizontal sweep
   reads weak from the default camera angle.

### Workflow Goal
Per AGENTIC_FLOW.md's updated conventions: this session should run
with Claude Code as default executor from message 1. GUI work only
when MCP cannot do the task. Web search after 2 failed diagnostic
loops. Diagnostics before tuning.

## Session 7 — Camera-Aimed Swing + Ragdoll Activation + Workflow Tooling

**Outcome:** ✅ Combat loop wired end-to-end. `activate_ragdoll()` implemented
and confirmed working (it was missing — Session 6's "combat loop working"
milestone was silently no-opping), and the swing arc now aims with the camera.

### Workflow Infrastructure
- `start-session.ps1`, `STARTUP.md`, and a PowerShell profile function
  `fullsword` set up to launch sessions consistently
- Execution policy fixed (RemoteSigned) so the script can run
- Bootstrap message auto-copies to clipboard; session number auto-detected
  by reading SESSION_NOTES.md

### `activate_ragdoll(impulse, hit_position)` Implemented on quaternius_ragdoll.gd
- Pre-flight check #1 from the Session 7 plan paid off immediately: the
  method didn't exist. Session 6's "combat loop working" milestone was
  silently no-opping through `dummy_target.gd`'s `has_method` guard — the
  dummy was never actually ragdolling.
- Finds the nearest `PhysicalBone3D` to the hit position and applies a
  positional impulse via
  `apply_impulse(impulse, hit_position - bone.global_position)`
- Awaits one `physics_frame` after starting simulation before applying
  the impulse
- `AnimationPlayer` paused via `find_child` — handles both the dummy
  and the player character without separate code paths
- Nearest-bone search extracted into a `_find_nearest_bone()` helper,
  called from both branches — eliminates GDScript shadowing warnings
  from duplicated `nearest_bone`/`nearest_distance`/`offset` declarations

### Camera-Aimed Swing Arc on weapon_controller.gd
- `WeaponHolder`'s basis is reoriented to match the camera's forward
  vector (yaw + pitch) at swing start, and restored at swing end —
  swings now aim where the camera looks instead of sweeping
  character-relative
- Two bugs hit and fixed:
  - `camera_path` (a `NodePath`-typed `@export`) was incorrectly listed
	in the `node_paths` `PackedStringArray` in `ragdoll_physics.tscn` —
	only `Node3D`-typed exports need that entry. Caused `_camera` to
	silently resolve to `null` at runtime. Fix: removed `camera_path`
	from the array.
  - Camera pitch clamp in `camera_follow.gd` had `PITCH_MAX = PI / 9.0`
	(~20°), so the camera couldn't look above near-horizontal. Raised
    to `PI / 2.0 - 0.1` (~85°, margin to avoid the pole).

### Key Technical Finding
`node_paths=PackedStringArray()` in a `.tscn` is for `Node3D`-typed
`@export` vars needing deferred resolution. Plain `NodePath` `@export`s
do **not** go in `node_paths` — they resolve via direct property
assignment only. Mixing the two causes silent null resolution at
runtime with no error, just a confusing "feature doesn't work" symptom.

**Tagged:** milestone/camera-aimed-swing

### What's Deferred to Session 8
- `dummy_target.tscn` UID warning (pre-existing structural issue)
- Weapon position relative to mannequin — `WeaponHolder` still at a
  guessed position, no `BoneAttachment3D`
- Death state on the dummy
- Impulse tuning pass — directional hits confirmed working, magnitude
  and feel not yet tuned
- Per-bone hurtboxes

## Session 8 — Impulse Tuning + Stagger System + Death State

**Outcome:** ✅ Three milestones committed. Full combat loop now has
stagger, death ragdoll, and post-death body interaction.

**Tagged:** milestone/stagger-system, milestone/death-state

### What Was Built

**Impulse diagnostic pass**
- Added bone_mass to ragdoll diagnostic prints
- Confirmed all bones at mass=1.0 (no per-bone mass set — uniform,
  not a bug)
- Confirmed impulse magnitude consistently ~15.0 at old values;
  tuned sword.tres impulse_strength down to 4.0
- Stale-mass bug (apply_impulse uses outdated mass within 2 physics
  frames) investigated — not the issue here since bones genuinely
  have no per-bone mass assigned
- Added second await physics_frame in activate_ragdoll first-activation
  branch as precaution (kept)

**Stagger system**
- Added @export var stagger_threshold: float = 3.0 and ragdoll_threshold:
  float = 8.0 to quaternius_ragdoll.gd
- activate_ragdoll() converted to threshold router:
  - ragdoll_active → re-hit branch (unchanged)
  - magnitude >= ragdoll_threshold → full ragdoll
  - magnitude >= stagger_threshold → _do_stagger()
  - else → glancing blow, no-op
- _do_stagger(): sets influence=0.6, applies impulse to nearest bone,
  tweens influence back to 0.0 over 0.5s via named callback
  _on_stagger_complete()
- is_simulating() does NOT exist on PhysicalBoneSimulator3D in
  Godot 4.6.3 despite some docs suggesting it does — removed

**Continuous simulation model (key architectural decision)**
- physical_bones_start_simulation() now called once in _ready() with
  influence=0.0
- Simulation runs continuously; influence is the only lever touched
  for stagger and ragdoll — never start/stop during stagger
- Fixes two problems simultaneously:
  - T-pose snap on stagger recovery (physical_bones_stop_simulation
    always snaps to rest pose — confirmed engine behavior, not a bug)
  - Floating/lifted start on stagger (cold-start displacement when
    simulation initialized from rest pose)
- _on_stagger_complete() is intentionally empty — influence returning
  to 0.0 is sufficient, animation reasserts automatically
- Full ragdoll activation now sets influence=1.0 and pauses
  AnimationPlayer (no longer calls start_simulation)

**Stagger tween conflict fix**
- Full ragdoll activation branch kills _stagger_tween before setting
  influence=1.0 to prevent tween fighting ragdoll activation
- Redundant simulator.influence=0.0 line also present before the
  influence=1.0 set — harmless, flagged for next audit pass

**Death state**
- dummy_target.gd: when _health <= 0, clamp to 0, build
  death_impulse = impulse.normalized() * 20.0, call activate_ragdoll
  with death impulse, return early
- Dead-state guard at top of take_damage(): if _health <= 0, forward
  impulse to ragdoll re-hit branch (body interaction) and return —
  skips all damage/death logic
- Post-death body interaction confirmed working via re-hit branch

**T-key debug toggle**
- Converted from start/stop simulation to influence-based toggle to
  match continuous simulation model
- Toggle-off: ragdoll_active=false, influence=0.0, anim_player.play()
- Toggle-on: synthetic impulse Vector3(0,0,5)*ragdoll_threshold routed
  through activate_ragdoll()
- Known issue: T key also triggers ragdoll on nearby dummy — synthetic
  impulse hit_position=global_position, dummy hurtbox is close.
  Debug tool only, not blocking.

### Key Technical Findings

- **is_simulating() does not exist** on PhysicalBoneSimulator3D in
  Godot 4.6.3. Community docs referenced a mirror that was out of date.
  Always verify against autocomplete or the engine source.
- **physical_bones_stop_simulation() always T-pose snaps** — confirmed
  engine behavior. The fix is never calling stop_simulation during
  stagger; continuous simulation + influence=0.0 is indistinguishable
  from no simulation visually.
- **Tween conflict pattern** — if a tween is writing to a property
  (influence) and another system also sets that property, the tween
  wins frame-by-frame. Always kill active tweens before taking over
  a property.
- **Death impulse scaling** — impulse.normalized() * 20.0 guarantees
  ragdoll threshold crossing regardless of hit direction. Scalar is
  tunable; 20.0 chosen to clear ragdoll_threshold=8.0 by wide margin.
- **README.md** in project root is the original Godot ragdoll demo
  README — describes stock demo controls, not Full Sword Demo.
  Exclude from Claude Code startup prompts; replace or delete eventually.

### Deferred to Session 9

1. **Death ragdoll feel** — instant collapse on kill (influence 0→1
   instantaneously). Fix: tween influence from 0.0 to 1.0 over ~0.15s
   on death activation. One prompt.
2. **Per-bone mass tuning** — all bones at mass=1.0. Setting heavier
   mass on torso/hips vs lighter on hands/feet would give differentiated
   physical reactions. Architecture already supports it.
3. **Stagger feel tuning** — influence value (0.6), tween duration
   (0.5s), possible upward component. All in quaternius_ragdoll.gd
   exports.
4. **Redundant influence=0.0** in ragdoll activation branch — cleanup
   for next audit pass.
5. **dummy_target.tscn UID warning** — pre-existing, benign, still
   on the list.
6. **Dead ui_text_backspace branch** in _unhandled_input() — no-op
   leftover, remove next audit pass.
7. **Weapon position** — WeaponHolder at guessed (0.4, 1.2, 0), no
   BoneAttachment3D. Defer until rigged character with hand bone.
8. **Per-bone hurtboxes** — head/chest critical, limbs chip per spec.

## Session 9 — Death Collapse Tween + Animation Audit Setup

**Outcome:** ✅ Death ragdoll feel improved. One milestone committed.

### What Was Built
- **Death collapse tween** — replaced instant `simulator.influence = 1.0`
  assignment in the full-ragdoll branch with an ease-out sine tween over
  `death_collapse_duration`. Body now buckles into ragdoll rather than
  snapping instantly.
- **`death_collapse_duration` export** added to `quaternius_ragdoll.gd`
  (default 1.2s after tuning). Kept separate from stagger timing exports
  per design decision — death and stagger are tuned independently.
- **Redundant `simulator.influence = 0.0`** removed from the full-ragdoll
  branch (was immediately overwritten by the tween anyway).
- **Two `await get_tree().physics_frame`** calls removed — were gating on
  the instant set, no longer needed. `apply_impulse` now fires in the same
  frame the tween starts.

### Key Technical Findings
- **Inspector export values not picked up if property wasn't in .tscn at
  save time.** Changing an export default after the node was already saved
  means the .tscn may not store the property, so it falls back to the
  script default every run. Fix: set the correct value as the script
  default, not just in Inspector.
- **TRANS_CUBIC ease-out concentrates most influence gain in the first
  fraction of the duration**, making the tween feel faster than the
  duration suggests. TRANS_SINE spreads the gain more evenly — better
  for a "slow buckle" read.
- **Tween kill before death tween** was already implemented from Session 8
  — `_stagger_tween.kill()` fires before the death tween starts. No
  conflict between stagger recovery and death collapse.

### Milestone Committed
- `milestone/death-collapse-tween` — ease-out sine tween,
  death_collapse_duration=1.2s

### Deferred to Session 10
- **Two-hit death anomaly** — dummy died in 2 hits during one test run
  (expected 4). Cause unknown; not yet investigated.
- **Foot joint spinning** — after death ragdoll settles, foot joint
  continues rotating. Likely a Jolt pin joint angular freedom issue,
  not a damping issue. Separate from collapse feel.
- **Sword positioning + combat animations** — decided these are coupled
  and should be done together, not separately. Animations first, then
  sword repositioning falls out of BoneAttachment3D wiring.

### Session 10 Plan
**First task: UAL2 animation audit.**
UAL2 combat animations (Sword_Regular_A/B/C, Sword_Block, Hit_Knockback)
exist in the project but have never been wired into the combat loop.
Before any animation or sword positioning work, audit current state:
1. Are UAL2 animations imported and visible in the AnimationPlayer on
   the character?
2. What's the retargeting status — same BoneMap as UAL1, or separate?
3. Is there a separate AnimationLibrary or are they mixed with UAL1
   locomotion animations?

Answer these three questions first, then decide the integration path.

## Session 10 — Animation Audit + BoneAttachment3D

**Outcome:** ✅ Sword attached to RightHand bone via BoneAttachment3D. WeaponController no longer writes to the attachment.

### What We Did
- Audited UAL1 and UAL2 animation assets — discovered UAL2_Standard.glb was the free/standard tier, not the full version
- Purchased UAL1 Source ($9.99) and UAL2 Source ($14.99) from quaternius.itch.io
- Dropped UAL1.glb and UAL2.glb (full versions) into res://characters/
- Confirmed UAL2.glb contains full combat set: Sword_Regular_A/B/C, Sword_Heavy_A/B/C/D, Sword_Light_A/B/C/D, Sword_Block, Sword_Aerial_Combo, etc. (visible in Godot Advanced Import Settings — .import file subresources block not yet populated)
- Confirmed UAL1.glb contains expanded locomotion set: 56 clips including Climb, Crawl, Crouch variants, Jog directions, plus Sword_Attack/Sword_Idle (visible in Advanced Import)
- Decided on animation-driven architecture: BoneAttachment3D follows bone (override_pose=OFF), animation drives hand, weapon follows hand, hitbox toggled via AnimationPlayer Method Call Tracks
- Added WeaponAttachment (BoneAttachment3D, bone_name=RightHand, override_pose=OFF) to quaternius_ragdoll.tscn under GeneralSkeleton — done via Godot editor GUI (MCP save_scene corrupted the file; reverted via git checkout)

## Session 12 — Animation-Driven Sword Swing

**Outcome:** ✅ Full animation-driven combat loop. Sword_Attack animation drives the swing, sword tracks the hand bone, hit detection confirmed working.

### What We Did

**UAL1.glb retarget audit**
- Confirmed UAL1_Standard.glb (not UAL1.glb) was the active animation source
- Neither UAL2_Standard nor UAL1_Standard contained Sword* clips — full versions only
- UAL1.glb Advanced Import opened; BoneMap was already configured (false negative on earlier grep). Reimport confirmed green auto-mapping on all body bones; LeftEye/RightEye/Jaw warnings expected and harmless
- Decision: stay on UAL1_Standard as source — AnimationPlayer already had Sword_Attack, Sword_Attack_RM, Sword_Idle accessible at runtime

**Animation-driven swing (weapon_controller.gd)**
- Removed scripted arc (_update_swing, _swing_time_remaining, manual rotation)
- _start_swing() now plays Sword_Attack on AnimationPlayer; sets loop_mode=LOOP_NONE at call time
- animation_finished signal drives _end_swing() via _on_animation_finished()
- is_attacking public flag added; character_movement._update_animation() guards on it to prevent locomotion animations interrupting the swing
- Root cause of hitbox not moving: frozen RigidBody3D doesn't follow parent transform. Fix: sync _weapon.global_transform to weapon_holder.global_transform every physics frame

### Key Technical Findings
- **Frozen RigidBody3D ignores parent transform.** freeze=true makes the body kinematic but it won't track a moving parent. Must manually sync global_transform each frame.
- **AnimationPlayer interrupts itself.** character_movement._update_animation() runs every physics frame and overrides any animation played by WeaponController. Guard with is_attacking flag.
- **loop_mode must be set at runtime.** get_animation(&"name").loop_mode = Animation.LOOP_NONE before play() — animation_finished never emits on a looping animation.
- **PowerShell && separator.** Does not work in PowerShell. Use semicolons or separate commands. Documented in STARTUP.md.

### Design Decision
- Attacking from crouch stands the character up and plays Sword_Attack — intentional. Committing to a swing breaks your stance. Consistent with high-stakes-per-exchange design pillar.

### Deferred to Session 13
1. Sword grip tuning — sword centered on hand, needs local offset/rotation against animated rig
2. Method Call Tracks — hitbox enable/disable synced to specific animation frames
3. Sword_Idle animation for held-weapon stance
4. Swing feel — Sword_Attack_RM as alternative, blending into Sword_Idle on completion
- Updated ragdoll_physics.tscn: deleted WeaponHolder Node3D, updated WeaponController NodePath to point at WeaponAttachment
- Updated weapon_controller.gd: removed all weapon_holder.basis writes, now writes _weapon.global_basis directly. Removed dead _holder_original_basis variable.

### Key Lessons
- **MCP save_scene is destructive on scenes with instanced .glb assets.** It bakes the mesh geometry inline, strips UIDs, bumps format version, balloons file size 183×. Never use MCP save_scene on quaternius_ragdoll.tscn or any scene that instances a .glb. GUI save only.
- **UAL .import subresources don't populate until Advanced Import is opened.** The .import file stub is created on file detection, but the _subresources.animations block only fills after opening Advanced Import Settings in the editor. Running the scene during import prevents the write.
- **BoneAttachment3D override_pose=OFF is correct for held weapons.** override_pose=ON means the script drives the bone. override_pose=OFF means the bone drives the attachment. For a weapon that follows the hand, OFF is correct.
- **UAL2 combat clips confirmed present:** Sword_Regular_A/B/C, Sword_Heavy_A/B/C/D, Sword_Light_A/B/C/D, Sword_Block, Sword_UpperCut_RM, Sword_Dash_RM, Sword_GroundPound_RM, Sword_Heavy_Combo, Sword_Regular_Combo, Sword_Aerial_Combo/Idle

### Current State
- Sword tracks the RightHand bone at runtime ✅
- Weapon local offset/rotation not yet tuned — sword orientation relative to hand needs adjustment
- AnimationPlayer still not wired — locomotion clips (Idle/Walk/Sprint/Jump) not playing
- Animation errors on ragdoll toggle: "Animation not found" — pre-existing, not caused this session

### Session 11 Priorities
1. Tune weapon local offset/rotation so it looks naturally held
2. Wire AnimationPlayer with UAL1 locomotion clips (Idle, Walk, Sprint, Jump) — fixes animation errors
3. Wire Sword_Regular_A as swing animation, replacing the scripted arc
4. Add AnimationPlayer Method Call Tracks for hitbox enable/disable sync

**Committed:** feat: BoneAttachment3D on RightHand, weapon follows hand bone

## Session 11 — Locomotion Animations + BoneAttachment3D Tuning

**Outcome:** ✅ Two milestones committed. Character out of T-pose,
full locomotion animation state machine running.

**Tagged:** e43794f

### What Was Built

**WeaponAttachment position fix**
- Identified that the baked-in world-space origin (-0.739, 1.441, -0.065)
  was placing the sword far from the hand
- Reset to zero origin (Transform3D identity) — bone now drives
  placement entirely
- Rotation tuning deferred — character was in T-pose during tuning,
  making visual feedback unreliable. Revisit in Session 12 against
  the animated rig.

**Scene tab collision protocol (new convention)**
- Discovered that Godot GUI Ctrl+S overwrites any Claude Code
  text-edit made while the scene tab is open (Godot saves in-memory
  state, not disk state)
- Fix: close scene tab in Godot before any Claude Code .tscn edit,
  OR right-click tab → Reload Saved Scene after the edit
- Documented in AGENTIC_FLOW.md under Additional Conventions

**UAL1/UAL2 retarget audit**
- UAL1.glb (56 clips) and UAL1_Standard.glb (19 clips) confirmed
  same raw skeleton — identical 64-bone list
- UAL1_Standard.glb has SkeletonProfileHumanoid BoneMap retargeting
  configured → produces Hips/Spine/RightHand/etc. names our project
  references
- UAL1.glb has NO retarget configured — raw snake_case names
  (pelvis/spine_01/hand_r) — direct swap would break all
  PhysicalBone3D and WeaponAttachment bone references
- Decision: use UAL1_Standard.glb's 19 clips for Session 11.
  Defer UAL1.glb retarget config to when those extra clips are needed.
- UAL2.glb retarget status unknown — same audit needed before wiring
  any combat clips

**Locomotion animation state machine (character_movement.gd)**
- Added _anim_player: AnimationPlayer cached in _ready() via
  find_child("AnimationPlayer", true, false)
- Fixed _crouching — was declared but never set; now updated every
  physics frame via Input.is_physical_key_pressed(KEY_C)
- Added _update_animation() method — derives state from velocity,
  grounded bool, crouch and sprint inputs; calls _anim_player.play()
  only on state change
- Sprint check uses Input.is_physical_key_pressed(KEY_SHIFT) to match
  existing convention (no "sprint" InputMap action exists)
- Clips wired: Idle, Walk, Sprint, Jump, Crouch_Idle, Crouch_Fwd
- All six confirmed working on first F5 test ✅

### Key Technical Findings
- **AnimationPlayer lives inside instanced UAL1_Standard.glb** — not
  visible in quaternius_ragdoll.tscn as text. find_child(recursive=true,
  owned=false) resolves it correctly from the RigidBody3D parent.
- **UAL1.glb retarget gap** — purchasing the Source tier does not
  automatically configure retargeting. Must be done manually in
  Advanced Import Settings, same as Standard tier was.
- **_crouching was dead code** — declared in character_movement.gd
  since Session 1, never set. Fixed this session as part of animation
  wiring.

### Deferred to Session 12
1. **Sword grip tuning** — WeaponAttachment rotation needs adjustment
   against the animated rig. Zero-origin position is correct; rotation
   is approximately right but not tuned.
2. **UAL2.glb retarget audit** — same bone-name check needed before
   any combat clip wiring. Likely has the same retarget gap as UAL1.glb.
3. **Sword_Regular_A swing animation** — replaces scripted arc.
   Blocked on UAL2 retarget audit first.
4. **Method Call Tracks** — hitbox enable/disable synced to animation.
   Depends on Step 3.
5. **Two-hit death anomaly** — carried from Session 9, not investigated.
6. **Foot joint spinning** — carried from Session 9, not investigated.

## Session 13 — Visual Polish + Combat Feel Tuning

**Outcome:** ✅ Five improvements landed. Dummy grounded, grip tuned, hitbox
timing synced to animation playback, turn speed smoothed, Method Call Track
glb ownership problem identified and solved with code-based alternative.

### What Was Built

**Sword grip offset**
- Added grip_rotation: Vector3 and grip_position: Vector3 exports to
  weapon_controller.gd
- Grip offset composed into per-frame global_transform sync:
  var grip_offset := Transform3D(Basis.from_euler(grip_rotation * PI / 180.0), grip_position)
  _weapon.global_transform = weapon_holder.global_transform * grip_offset
- Removed dead spawn-time _weapon.position = Vector3(0, 0, 1.0) line
- Tuned live in Inspector: grip_rotation=(-100, 0, 0), grip_position=(0, 0.5, 0)
- Locked in as script defaults

**Hitbox timing via playback position**
- Added enable_hitbox() and disable_hitbox() public methods wrapping
  _set_hitbox_active() — preserves Dre Dyson fix
- Added hitbox_start_pct: float = 0.2 and hitbox_end_pct: float = 0.7 exports
- _physics_process polls animation playback percentage each frame when
  is_attacking is true; enables/disables hitbox based on thresholds
- Replaces previous toggle-at-swing-start/end approach
- Tuned live: hitbox_start_pct=0.2 confirmed, end_pct=0.7 kept

**Method Call Track decision**
- Attempted GUI approach; Godot blocked editing UAL1_Standard.glb AnimationPlayer
- Researched: confirmed glb-owned AnimationPlayers delete custom tracks on
  save/reimport — known Godot 4 issue
- Decision: code-based playback percentage approach keeps the glb reimport
  door open; Method Call Tracks deferred indefinitely

**Turn speed smoothing**
- Added MAX_TURN_PER_FRAME clamp to prevent 180-degree snap on W->S reversal
- Converted TURN_SPEED and MAX_TURN_PER_FRAME to @export vars for live tuning
- Tuned: turn_speed=6.0, max_turn_degrees=15.0
- Locked in as script defaults

**Dummy target grounded**
- DummyTarget Y position tuned from 1.0 -> 0.5 in ragdoll_physics.tscn
- Iterative nudge process; 0.5 confirmed visually correct

### Key Technical Findings
- **Grip offset must be composed into the sync line.**
  _weapon.global_transform = weapon_holder.global_transform * grip_offset
  Setting position/rotation before or after the sync is overwritten.
- **glb AnimationPlayer ownership blocks Method Call Tracks.** Custom tracks
  added to a glb-inherited AnimationPlayer are deleted on save. Fix is either
  "Make Local" (loses reimport) or code-based timing (our choice).
- **Hitbox timing via playback pct is cleaner than Method Call Tracks** for
  our architecture — no GUI track editing, no glb ownership issues, fully
  tunable via exports.
- **Division-by-zero guard noted:** current_animation_length could be 0.0 on
  first physics frame after _start_swing(). Not triggered in current flow but
  worth watching if inf/nan warnings appear.

### Strategic Decisions
- Quaternius Modular Character Outfits - Fantasy identified as next visual
  step — same rig, same UAL animations, free CC0, mesh swap only
- Near-term goal clarified: publish to public GitHub as portfolio/resume piece
  demonstrating agentic workflow with non-coder staff engineer background
- Long-term goal: eventually start fresh with cleaner architecture and defined
  asset pipeline, using this prototype as the knowledge base
- Session 14 plan: outfit swap + environment improvement to get prototype
  to presentable state, then README + repo cleanup + publish

### Commits This Session
- feat: grip offset exports, sword rotation tuned to hand
- feat: hitbox timing, turn speed feel
- fix: dummy target grounded at Y=0.5

**Tagged:** ready for visual polish pass
## Session 14 — Movement Feel + Outfit Swap Attempt

### Completed
**Movement architecture fixes:**
- Added lerp-based horizontal acceleration (`movement_acceleration` export, default 20.0) replacing instant velocity snap
- Added velocity zero-out on large direction reversals: if angle between mesh facing and input direction > 90°, `cur_horizontal` resets to Vector2.ZERO before lerp — eliminates ground-covering arc on reversal
- Tuned exports: `turn_speed = 20.0`, `max_turn_degrees = 65.0`, `movement_acceleration = 20.0`
- Diagnosed orbit root cause: PhysicalBone3D nodes are simulated in world space and do not follow parent node rotation — this is a known Godot engine limitation (open since Godot 3, unresolved in 4.6). No clean fix without abandoning continuous simulation model. Accepted as known artifact.
- Reverted two failed architecture attempts: (1) move-in-mesh-forward-direction, (2) rotate RigidBody3D transform.basis directly. Both made orbit worse or introduced new bugs.

**Outfit swap — partial:**
- Downloaded Quaternius Modular Character Outfits Fantasy (Standard, free tier)
- Moved extracted zip outside project root to prevent Godot bulk-importing FBX files
- Copied glTF outfits + companion .bin + textures to `res://assets/fantasy_outfits/`
- All 4 outfits imported cleanly (Male/Female Peasant/Ranger)
- Identified blocker: each Ranger gltf ships with its own Skeleton3D — cannot be drag-dropped onto GeneralSkeleton across instanced scene boundaries

### Known Issues / Carried Forward
- Orbit artifact on direction change is permanent under current architecture
- Outfit swap blocked — needs inherited scene approach

### Session 15 Plan
1. Outfit swap — right-click Male_Ranger_Body.gltf → New Inherited Scene, delete internal Armature/Skeleton3D, re-parent MeshInstance3D nodes (Male_Ranger_Body, Belt_1, Belt_2) directly under GeneralSkeleton, set Skeleton property to GeneralSkeleton. Repeat for Arms, Legs, Feet, Head, Pauldron.
2. Environment — castle courtyard CSG pass (stone floor, low walls, directional light tweak)
3. README draft
4. Repo cleanup

### File State
- `character_movement.gd` — movement_acceleration, velocity zero on reversal, turn speed tuned
- `res://assets/fantasy_outfits/` — 4 gltf outfits + textures imported, not yet wired to rig
- `quaternius_ragdoll.tscn` — Mannequin visible, no Ranger nodes attached (cleaned up end of session)

### Tags
ready-for-outfit-swap, ready-for-environment-pass

## Session 15 — Quaternius Ranger Outfit via Runtime Skin Bind Remap

**Outcome:** ✅ Outfit working. Resolved Mixamo→Humanoid bone-name mismatch between Quaternius outfit gltfs and GeneralSkeleton without Blender, using an EditorScript that renames Skin bind names and Skeleton NodePath overrides on live scene tree.

**Tagged:** TBD

### The Problem
Quaternius Modular Character Outfits Fantasy (Male_Ranger) gltfs ship with Mixamo bone names (pelvis, spine_01, upperarm_l, etc., 65 binds including 28 finger bones). Our GeneralSkeleton (from UAL1_Standard.glb) uses Humanoid retargeted names (Hips, Spine, LeftUpperArm, etc.). Mesh Skin binds reference bones by name; mismatch silently snaps unresolved binds to skeleton bone 0 ("Root") — visually appears as T-pose despite mesh being instanced correctly. User has no Blender available, ruling out the obvious fix.

### Engine Source Findings (skeleton_3d.cpp, skin.cpp)
- `ARRAY_BONES` in mesh vertex data are positional indices into the Skin bind array, not into the skeleton bone array. Reordering or dropping binds desyncs every vertex's skinning weights.
- The correct intervention is `Skin.set_bind_name()` per bind, preserving count and order.
- `Skin.set_bind_name()` fires `Skin.changed` → `SkinReference._skin_changed()` → auto-resolves on next update. No manual reassignment needed.
- BoneMap + SkeletonProfileHumanoid + Rename Bones=On in Advanced Import Settings renames Skeleton3D bones but does NOT rewrite Skin resource bone references — the binds stay as the original Mixamo names. This is the source of the entire problem.

### Architecture
- **Design doc:** `tmp/skin_remap_design.md` — engine-source-cited, before any code.
- **Diagnostic pass:** `tmp/skin_diagnostic.gd` — read-only EditorScript writing to `tmp/skin_diagnostic.txt`. Verified all 8 Male_Ranger_* MeshInstance3D nodes have identical 65-bind tables with Mixamo names. All 20 Humanoid target bones found on GeneralSkeleton. Zero unknown names. This gated the remap.
- **Remap pass:** `tmp/apply_skin_remap.gd` — DRY_RUN-gated EditorScript with hand-maintained 65-entry BIND_REMAP dictionary, `EditorInterface.get_edited_scene_root()` live-tree edit pattern, refuses to run on wrong scene.
- **Live-tree edit pattern:** `load().instantiate()` + `ResourceSaver.save()` would flatten heavily-instanced scenes (UAL1_Standard.glb + 6 outfit gltfs). Editing the live scene root in-place lets the editor's normal Ctrl+S write minimal overrides instead.

### BIND_REMAP Dictionary (65 entries)
Highlights: `root→Root`, `pelvis→Hips`, `spine_01→Spine`, `spine_02→Chest`, `spine_03→UpperChest`, `clavicle_l→LeftShoulder`, `upperarm_l→LeftUpperArm`, `lowerarm_l→LeftLowerArm`, `hand_l→LeftHand`, finger bones map by joint (`index_01_l→LeftIndexProximal`, etc.), `thigh_l→LeftUpperLeg`, `calf_l→LeftLowerLeg`, `foot_l→LeftFoot`, `ball_l→LeftToes`. Note Godot uses "Little" not "Pinky" for the pinky finger chain. Leaf/ball bones map identity (Godot keeps `index_04_leaf_l`, `ball_leaf_l` unchanged). Net: 52 actual renames per mesh, 13 mapped-but-unchanged.

### Two Independent Fixes Required Per Mesh
Took most of the session to realize these are separate concerns. Both must succeed for skinning to work end-to-end:
1. **Skin bind names** must be Humanoid (`Hips`, `Spine`, etc.) — fixed by BIND_REMAP via `set_bind_name()`.
2. **MeshInstance3D.skeleton NodePath** must resolve to GeneralSkeleton, not the gltf's internal Skeleton3D — fixed by `_fix_skeleton_path()` using `node.get_path_to(general_skeleton)` (avoids manual `../` counting; depth varies per mesh because some wrappers have an Armature intermediate node and some don't).

### Scene Layout (characters_quaternius/quaternius_ragdoll.tscn)
8 Male_Ranger_* MeshInstance3D nodes dragged in as children of GeneralSkeleton via wrappers (Acc_Pauldron2, Arms2, Body2, Feet_Boots2, Head_Hood2, Legs2). Body2 wrapper contains 3 meshes (Body, Body_Belt_1, Body_Belt_2) for the 8 total. Male_Ranger_Arms_Bracer mesh is MISSING from the outfit assembly — known artifact causes yellow mannequin show-through where bracer would cover the upper arm/shoulder. Deferred.

### Diagnostic Loop
- Initial test after live remap: only Arms animated, others T-posed. False conclusion that bind remap was incomplete.
- Inspector check on Male_Ranger_Arms revealed bind 0 was correctly named "Root" — bind remap worked.
- Scrolled up in Inspector to find Skeleton property — pointing at internal `Skeleton3D` (gltf-owned, has Mixamo bone names), not GeneralSkeleton. This was the second fix.
- Manual Skeleton override on Arms → arms animated.
- Extended `apply_skin_remap.gd` to also fix skeleton NodePath. Ran dry-run — script reported "1 skeleton path fixed."
- F5 test still showed 832 bone-lookup warnings. Spent significant cycles trying to understand why script claimed paths were correct.
- Resolution: warnings were stale runtime state from a prior F5 session. Restarting the editor cleared them. F5 in fresh editor: zero warnings, full outfit animating.

### Key Technical Findings
- **ARRAY_BONES are positional indices into Skin binds, not skeleton bones.** Reordering or dropping binds would silently corrupt every vertex's skinning. Always rename in place via `Skin.set_bind_name()`.
- **Unresolved Skin bind names snap to skeleton bone 0.** Looks like T-pose because everything binds to root. No error, no warning at load time — only runtime `_notification` warnings, which Godot routes to the editor Output panel.
- **MCP save_scene flattens .glb-instancing scenes.** Confirmed prior knowledge. EditorInterface live-tree edit is the correct path; Ctrl+S writes minimal scene overrides.
- **Two-fix coupling.** Renaming binds without fixing the skeleton NodePath is insufficient. The Skin will have correct names but be looking them up in the wrong skeleton.
- **DRY_RUN gates prevented at least three near-misses.** First diagnostic pass showed all binds were Mixamo. Confirmed live remap worked. Confirmed skeleton paths needed fixing. Each pass produced data that informed the next.
- **Stale runtime warnings persist between editor sessions if F5 was last run before a fix.** Always restart editor before declaring a feature broken.
- **Inspector skeleton property is not visible at the top of the property panel — it lives in the "Skeleton" section above "Skin" and is easy to miss when scrolling.**

### Portfolio Value
This session produced:
- A design doc with engine source citations.
- Two DRY_RUN-gated EditorScripts encoding a non-obvious approach.
- A 65-entry mapping table documenting Mixamo↔Humanoid bone correspondence (including Godot's "Little" naming and the leaf bone identity carve-outs).
- A documented two-fix coupling specific to instanced gltfs with retargeted skeletons.
- A clean diff: scene changes are minimal overrides, no flattening, no destruction of upstream gltf assets.

Most valuable session-as-portfolio-artifact yet. The commit history (single feat commit with a multi-paragraph message) demonstrates the engineering process from a non-coder using agentic orchestration.

### What's Deferred to Session 16
1. Add `Male_Ranger_Arms_Bracer` mesh to scene to cover the chest/shoulder gap.
2. Same remap procedure for the DummyTarget instance (currently T-posed — separate QuaterniusRagdoll instance, not Player).
3. Environment castle courtyard CSG pass (carried from Session 14 plan).
4. README draft.
5. Repo cleanup (delete `tmp/` artifacts or move to a dedicated `docs/` location — `apply_skin_remap.gd` plus design doc may be worth keeping as portfolio artifacts).
6. GitHub publish.

### Files Touched
- `characters_quaternius/quaternius_ragdoll.tscn` — Skin bind names + skeleton NodePath overrides on all 8 Male_Ranger_* MeshInstance3D nodes (live-tree edit, persisted via Ctrl+S).
- `tmp/skin_remap_design.md` — new.
- `tmp/skin_diagnostic.gd` — new.
- `tmp/skin_diagnostic.txt` — new (script output).
- `tmp/apply_skin_remap.gd` — new.
- `res://assets/fantasy_outfits/` — outfit gltfs imported with textures (from Session 14 carryover).

## Session 16 -- Cobblestone PBR Floor Texture

**Outcome:** Cobblestone PBR floor texture working. Grey checker plane replaced
with Poly Haven CC0 cobblestone (cobblestone_floor_001, 2K PNG set).

**Tagged:** feat: cobblestone PBR floor texture (Poly Haven CC0)

### What Was Built

**Cobblestone PBR material on Ground CSGBox3D**
- Source: polyhaven.com/a/cobblestone_floor_001 -- CC0, no attribution required
- Maps used: diffuse (jpg), normal (png), roughness (jpg)
- Displacement map skipped -- CSGBox3D has no tessellation geometry
- uv1_scale = Vector3(4, 4, 1) -- 4x tiling across 16-unit floor
- StandardMaterial3D inline sub-resource replaced in ragdoll_physics.tscn

### Key Technical Findings

- **EXR normal maps do not import cleanly in Godot 4.6.3.** Poly Haven
  ships EXR as the default normal map format. Godot's EXR importer
  failed silently -- reimport returned an X. Fix: download PNG variant
  from Poly Haven instead. PNG normal maps import cleanly every time.
- **Invented UIDs in ext_resource entries cause load failures.** Claude
  Code invented UID values when writing new ExtResource entries. Godot
  resolves by UID first; a UID that does not exist in the registry causes
  a missing dependency error even when the path is correct. Fix: omit
  uid attribute entirely on new ExtResource entries -- Godot will resolve
  by path and write the correct UID on next save.
- **Scene Tab Collision Protocol is critical for texture swap work.**
  Godot rewrote the .tscn from in-memory state multiple times during
  this session, restoring stale EXR references. Always close the scene
  tab before any Claude Code .tscn edit.
- **Godot resource cache persists stale paths across editor sessions.**
  Even after correcting the .tscn on disk, Godot loaded the EXR path
  from its internal UID registry. Fix: delete the stale file from the
  project entirely to force cache invalidation.

### Arms_Bracer Decision
- Male_Ranger_Arms_Bracer mesh is not present in the free tier of
  Quaternius Modular Character Outfits Fantasy. Confirmed absent from
  downloaded assets. Documented as known omission -- yellow mannequin
  shows through chest/shoulder area. Will note in README.

### Deferred to Session 17
1. Environment -- castle courtyard CSG pass (low walls, directional
   light tweak). Floor is done; walls would complete the courtyard read.
2. README draft for GitHub publish.
3. Repo cleanup -- tmp/ artifacts decision (skin_remap_design.md and
   apply_skin_remap.gd are portfolio-quality, consider moving to docs/).
4. GitHub publish.

## Session 16 Addendum -- Pauldron Fix + Scene Rename

### Pauldron Skeleton Fix
- Male_Ranger_Acc_Pauldron MeshInstance3D was missing skeleton NodePath override
- No skeleton property set meant Godot defaulted to NodePath("..") -- the
  Pauldron's own internal gltf Skeleton3D, which never moves during ragdoll
- Symptom: Pauldron stayed frozen in world space when ragdoll activated,
  visually detaching from the body and sitting on the floor
- Fix: added skeleton = NodePath("../../../..") to Male_Ranger_Acc_Pauldron
  in quaternius_ragdoll.tscn -- same depth as Male_Ranger_Arms (both have
  an intermediate Armature node in their gltf hierarchy)
- Debugger warnings dropped from 105 to 3 (1 UID warning + 2 pre-existing
  animation-not-found from T-key debug toggle)

### Scene Rename
- ragdoll_physics.tscn renamed to combat_test.tscn
- project.godot stores main scene as UID -- no update needed there
- README.md line 11 updated to reference combat_test.tscn
- SESSION_NOTES.md historical references left as-is (historical record)

### Committed
- fix: pauldron skeleton NodePath, rename ragdoll_physics to combat_test

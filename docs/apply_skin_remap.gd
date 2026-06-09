@tool
extends EditorScript

## Applies the Mixamo -> Humanoid bind-name remap to the Male_Ranger_* skins
## that live under GeneralSkeleton in quaternius_ragdoll.tscn.
##
## *** Operates on the LIVE EDITED SCENE, not a detached load()+instantiate()
## copy. *** This is required: load(SCENE_PATH).instantiate() produces a
## flattened, detached tree with no memory of the instanced Male_Ranger_*.gltf
## sub-scenes. Re-saving that copy with ResourceSaver.save() would flatten the
## whole 460+ line hand-tuned file (every instance=ExtResource(...), every
## [editable path=...], every override block we've added would be replaced
## with raw embedded node data). Operating on EditorInterface.get_edited_scene_root()
## and saving through the editor's own machinery is the only safe path — it's
## the same mechanism that wrote our clean `skeleton = NodePath(...)` overrides.
##
## HOW TO RUN:
##   1. In the Godot editor, open res://characters_quaternius/quaternius_ragdoll.tscn
##      and make sure its tab is the ACTIVE/SELECTED scene (this script refuses
##      to run against any other scene — see the path check below).
##   2. Open this script (tmp/apply_skin_remap.gd) in the Script editor.
##   3. File > Run, or Ctrl+Shift+X. (NOT F5/F6 — that runs the project.)
##   4. Read the report in the Output panel.
##
## DRY_RUN = true (default): walks the live tree, PRINTS every rename that
## would happen, and modifies NOTHING — not the skins, not the scene, nothing
## to undo, nothing to save. Safe to run repeatedly.
##
## DRY_RUN = false: duplicates each mesh's Skin resource, applies the renames
## to the duplicate, and assigns it back onto the live MeshInstance3D.skin —
## i.e. it DOES modify the open scene in memory. The script does NOT call
## save_scene() or ResourceSaver.save() itself. YOU press Ctrl+S afterward to
## persist through the editor's normal save path, after inspecting the result
## in the Scene dock / Inspector. If anything looks wrong, close the scene
## without saving and nothing on disk has changed.

const DRY_RUN := true

const SCENE_PATH := "res://characters_quaternius/quaternius_ragdoll.tscn"
const GENERAL_SKELETON_PATH := "UAL1_Standard/Armature/GeneralSkeleton"
const RANGER_PREFIX := "Male_Ranger_"

const BIND_REMAP: Dictionary = {
	"root": "Root",
	"pelvis": "Hips",
	"spine_01": "Spine",
	"spine_02": "Chest",
	"spine_03": "UpperChest",
	"neck_01": "Neck",
	"Head": "Head",
	"clavicle_l": "LeftShoulder",
	"upperarm_l": "LeftUpperArm",
	"lowerarm_l": "LeftLowerArm",
	"hand_l": "LeftHand",
	"index_01_l": "LeftIndexProximal",
	"index_02_l": "LeftIndexIntermediate",
	"index_03_l": "LeftIndexDistal",
	"index_04_leaf_l": "index_04_leaf_l",
	"middle_01_l": "LeftMiddleProximal",
	"middle_02_l": "LeftMiddleIntermediate",
	"middle_03_l": "LeftMiddleDistal",
	"middle_04_leaf_l": "middle_04_leaf_l",
	"pinky_01_l": "LeftLittleProximal",
	"pinky_02_l": "LeftLittleIntermediate",
	"pinky_03_l": "LeftLittleDistal",
	"pinky_04_leaf_l": "pinky_04_leaf_l",
	"ring_01_l": "LeftRingProximal",
	"ring_02_l": "LeftRingIntermediate",
	"ring_03_l": "LeftRingDistal",
	"ring_04_leaf_l": "ring_04_leaf_l",
	"thumb_01_l": "LeftThumbMetacarpal",
	"thumb_02_l": "LeftThumbProximal",
	"thumb_03_l": "LeftThumbDistal",
	"thumb_04_leaf_l": "thumb_04_leaf_l",
	"clavicle_r": "RightShoulder",
	"upperarm_r": "RightUpperArm",
	"lowerarm_r": "RightLowerArm",
	"hand_r": "RightHand",
	"index_01_r": "RightIndexProximal",
	"index_02_r": "RightIndexIntermediate",
	"index_03_r": "RightIndexDistal",
	"index_04_leaf_r": "index_04_leaf_r",
	"middle_01_r": "RightMiddleProximal",
	"middle_02_r": "RightMiddleIntermediate",
	"middle_03_r": "RightMiddleDistal",
	"middle_04_leaf_r": "middle_04_leaf_r",
	"pinky_01_r": "RightLittleProximal",
	"pinky_02_r": "RightLittleIntermediate",
	"pinky_03_r": "RightLittleDistal",
	"pinky_04_leaf_r": "pinky_04_leaf_r",
	"ring_01_r": "RightRingProximal",
	"ring_02_r": "RightRingIntermediate",
	"ring_03_r": "RightRingDistal",
	"ring_04_leaf_r": "ring_04_leaf_r",
	"thumb_01_r": "RightThumbMetacarpal",
	"thumb_02_r": "RightThumbProximal",
	"thumb_03_r": "RightThumbDistal",
	"thumb_04_leaf_r": "thumb_04_leaf_r",
	"thigh_l": "LeftUpperLeg",
	"calf_l": "LeftLowerLeg",
	"foot_l": "LeftFoot",
	"ball_l": "LeftToes",
	"ball_leaf_l": "ball_leaf_l",
	"thigh_r": "RightUpperLeg",
	"calf_r": "RightLowerLeg",
	"foot_r": "RightFoot",
	"ball_r": "RightToes",
	"ball_leaf_r": "ball_leaf_r",
}

var total_meshes_processed := 0
var total_binds_renamed := 0
var total_binds_unchanged := 0
var total_unknown_names := 0
var unknown_name_set: Dictionary = {}
var total_skeleton_paths_fixed := 0


func _run() -> void:
	print("=== apply_skin_remap ===")
	print("DRY_RUN = %s" % str(DRY_RUN))
	if DRY_RUN:
		print("Dry run: no nodes will be modified, nothing to save. Safe to run repeatedly.")
	else:
		print("LIVE EDIT: live MeshInstance3D.skin properties on the OPEN scene WILL be replaced.")
		print("The script will NOT save — you press Ctrl+S afterward.")
	print("")

	var edited_root: Node = EditorInterface.get_edited_scene_root()
	if edited_root == null:
		push_error("FATAL: no scene is currently open/edited. Open %s, select its tab, then run again." % SCENE_PATH)
		return

	var edited_path: String = edited_root.scene_file_path
	if edited_path != SCENE_PATH:
		push_error("FATAL: the active edited scene is '%s', expected '%s'. Open the correct scene, make its tab active, then run again." % [edited_path, SCENE_PATH])
		return

	print("Operating on LIVE edited scene root: %s (%s)" % [edited_root.name, edited_path])

	var general_skeleton: Skeleton3D = edited_root.get_node_or_null(GENERAL_SKELETON_PATH) as Skeleton3D
	if general_skeleton == null:
		push_error("FATAL: GeneralSkeleton not found at %s" % GENERAL_SKELETON_PATH)
		return

	var ranger_meshes: Array[MeshInstance3D] = []
	_collect_ranger_meshes(general_skeleton, false, ranger_meshes)
	print("Found %d Male_Ranger_* MeshInstance3D node(s) under %s." % [ranger_meshes.size(), GENERAL_SKELETON_PATH])
	print("")

	if ranger_meshes.is_empty():
		push_error("FATAL: no Male_Ranger_* MeshInstance3D nodes found — aborting.")
		return

	for mesh_instance in ranger_meshes:
		_remap_mesh_skin(mesh_instance)
		_fix_skeleton_path(mesh_instance, general_skeleton)

	print("=== SUMMARY ===")
	print("Meshes processed:           %d" % total_meshes_processed)
	print("Binds renamed:              %d" % total_binds_renamed)
	print("Binds mapped but unchanged: %d  (target name == source name, e.g. *_leaf_* bones)" % total_binds_unchanged)
	print("Unknown bind names:         %d total occurrences, %d unique" % [total_unknown_names, unknown_name_set.size()])
	if not unknown_name_set.is_empty():
		print("  Unique unknown names: %s" % str(unknown_name_set.keys()))
	print("Skeleton paths fixed:       %d" % total_skeleton_paths_fixed)
	print("")

	if DRY_RUN:
		print("DRY RUN COMPLETE — nothing was modified. If the report above looks correct,")
		print("set DRY_RUN := false at the top of this script and run again.")
	else:
		if total_unknown_names > 0:
			push_warning("%d unknown bind name occurrence(s) were left UNCHANGED — review the list above before saving." % total_unknown_names)
		print("LIVE EDIT COMPLETE — %d mesh(es) processed in the OPEN scene (in memory only;" % total_meshes_processed)
		print("nothing written to disk yet): skin binds remapped, skeleton NodePaths corrected.")
		print("")
		print("NEXT STEPS:")
		print("  1. In the Scene dock, click each Male_Ranger_*2 mesh node and check its")
		print("     Skin resource in the Inspector — confirm the bind names now read 'Hips',")
		print("     'Spine', 'LeftUpperArm', etc. instead of 'pelvis', 'spine_01', 'upperarm_l'.")
		print("  2. If it looks right, press Ctrl+S to save through the editor's normal scene")
		print("     save path (this writes minimal overrides against the instanced sub-scenes —")
		print("     it will NOT flatten or rewrite the whole file).")
		print("  3. If anything looks wrong, close the scene WITHOUT saving — nothing on disk")
		print("     has changed, and reopening the scene discards the in-memory edit.")
	print("")
	print("=== END ===")


# ---------------------------------------------------------------------------
# Collection — identical matching rule to tmp/skin_diagnostic.gd: gather every
# MeshInstance3D that lives anywhere inside a node (or sub-tree) whose name
# starts with "Male_Ranger_". Covers both a MeshInstance3D directly named
# "Male_Ranger_Body2" and a wrapper Node3D named "Male_Ranger_Body2"
# containing a differently-named MeshInstance3D child.
# ---------------------------------------------------------------------------
func _collect_ranger_meshes(node: Node, inside_ranger: bool, results: Array[MeshInstance3D]) -> void:
	var is_ranger_node: bool = node.name.begins_with(RANGER_PREFIX)
	var now_inside: bool = inside_ranger or is_ranger_node

	if now_inside and node is MeshInstance3D:
		results.append(node as MeshInstance3D)

	for child in node.get_children():
		_collect_ranger_meshes(child, now_inside, results)


# ---------------------------------------------------------------------------
# Per-mesh remap. Hard constraint: never touch bind count, bind order, or
# bind pose — ARRAY_BONES vertex data indexes positionally into the bind
# array, so only in-place renaming via set_bind_name() is safe.
# ---------------------------------------------------------------------------
func _remap_mesh_skin(mesh_instance: MeshInstance3D) -> void:
	var path_str: String = str(mesh_instance.get_path())
	var skin: Skin = mesh_instance.skin

	if skin == null:
		print("[%s] skin is null — skipping" % path_str)
		print("")
		return

	var bind_count: int = skin.get_bind_count()
	print("[%s] %d binds" % [path_str, bind_count])

	var new_skin: Skin = null
	if not DRY_RUN:
		new_skin = skin.duplicate()

	var changed_count := 0
	var unchanged_count := 0
	var unknown_count := 0

	for i in range(bind_count):
		var current_name: StringName = skin.get_bind_name(i)
		var current_str: String = String(current_name)

		if BIND_REMAP.has(current_str):
			var new_name: String = BIND_REMAP[current_str]
			if new_name != current_str:
				print("    [%3d] '%s' -> '%s'" % [i, current_str, new_name])
				if not DRY_RUN:
					new_skin.set_bind_name(i, StringName(new_name))
				changed_count += 1
			else:
				unchanged_count += 1
		else:
			push_warning("[%s] bind #%d has unknown name '%s' — left unchanged, not in BIND_REMAP" % [path_str, i, current_str])
			print("    [%3d] '%s' -> *** UNKNOWN — left unchanged ***" % [i, current_str])
			unknown_count += 1
			unknown_name_set[current_str] = true

	print("    renamed: %d | mapped-but-unchanged: %d | unknown: %d" % [changed_count, unchanged_count, unknown_count])
	print("")

	total_meshes_processed += 1
	total_binds_renamed += changed_count
	total_binds_unchanged += unchanged_count
	total_unknown_names += unknown_count

	if not DRY_RUN:
		mesh_instance.skin = new_skin


# ---------------------------------------------------------------------------
# Per-mesh skeleton NodePath fix.
# Computes the correct relative path from the MeshInstance3D to GeneralSkeleton
# using get_path_to() — handles any nesting depth without hardcoding "../" counts.
# ---------------------------------------------------------------------------
func _fix_skeleton_path(mesh_instance: MeshInstance3D, general_skeleton: Skeleton3D) -> void:
	var current_path: NodePath = mesh_instance.skeleton
	var current_target: Node = null
	if not current_path.is_empty():
		current_target = mesh_instance.get_node_or_null(current_path)

	if current_target == general_skeleton:
		print("    skeleton: already correct (%s)" % str(current_path))
		print("")
		return

	var correct_path: NodePath = mesh_instance.get_path_to(general_skeleton)
	print("    skeleton: '%s' -> '%s'" % [str(current_path), str(correct_path)])

	if not DRY_RUN:
		mesh_instance.skeleton = correct_path

	total_skeleton_paths_fixed += 1
	print("")

@tool
extends EditorScript

## Read-only diagnostic for tmp/skin_remap_design.md.
## Run via: open this file in the Script editor, then File > Run (Ctrl+Shift+X).
## Writes its full report to res://tmp/skin_diagnostic.txt — does not modify
## the scene, any resource, or any file other than that output file.

const SCENE_PATH := "res://characters_quaternius/quaternius_ragdoll.tscn"
const IMPORT_PATH := "res://assets/fantasy_outfits/Male_Ranger.gltf.import"
const OUTPUT_PATH := "res://tmp/skin_diagnostic.txt"

const GENERAL_SKELETON_PATH := "UAL1_Standard/Armature/GeneralSkeleton"
const RANGER_PREFIX := "Male_Ranger_"

const HUMANOID_TARGET_NAMES: PackedStringArray = [
	"Hips", "Spine", "Chest", "UpperChest", "Neck", "Head",
	"LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand",
	"RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
	"RightUpperLeg", "RightLowerLeg", "RightFoot",
]

var lines: PackedStringArray = []


func _run() -> void:
	lines.clear()
	_log("=== skin_remap_design.md verification diagnostic ===")
	_log("Generated: %s" % Time.get_datetime_string_from_system())
	_log("Scene under inspection: %s" % SCENE_PATH)
	_log("Read-only: no scene/resource files were modified by this script.")
	_log("")

	var packed_scene: PackedScene = load(SCENE_PATH)
	if packed_scene == null:
		_log("FATAL: failed to load scene at %s — aborting." % SCENE_PATH)
		_flush()
		return

	var root: Node = packed_scene.instantiate()
	if root == null:
		_log("FATAL: PackedScene.instantiate() returned null — aborting.")
		_flush()
		return

	var general_skeleton: Skeleton3D = root.get_node_or_null(GENERAL_SKELETON_PATH) as Skeleton3D

	var ranger_meshes: Array[MeshInstance3D] = []
	if general_skeleton != null:
		_collect_ranger_meshes(general_skeleton, false, ranger_meshes)

	_section_1_mesh_skin_dumps(ranger_meshes)
	_section_2_general_skeleton(general_skeleton)
	_section_3_bonemap_check()

	_log("=== END DIAGNOSTIC ===")
	_flush()

	root.free()
	print("[skin_diagnostic] Report written to ", OUTPUT_PATH)


# ---------------------------------------------------------------------------
# Collection — recursively gather every MeshInstance3D that lives anywhere
# inside a node (or sub-tree) whose name starts with "Male_Ranger_". Covers
# both a MeshInstance3D directly named "Male_Ranger_Body2" and a wrapper
# Node3D named "Male_Ranger_Body2" containing a differently-named
# MeshInstance3D child.
# ---------------------------------------------------------------------------
func _collect_ranger_meshes(node: Node, inside_ranger: bool, results: Array[MeshInstance3D]) -> void:
	var is_ranger_node: bool = node.name.begins_with(RANGER_PREFIX)
	var now_inside: bool = inside_ranger or is_ranger_node

	if now_inside and node is MeshInstance3D:
		results.append(node as MeshInstance3D)

	for child in node.get_children():
		_collect_ranger_meshes(child, now_inside, results)


# ---------------------------------------------------------------------------
# Section 1 — Male_Ranger_* MeshInstance3D / Skin dumps
# ---------------------------------------------------------------------------
func _section_1_mesh_skin_dumps(meshes: Array[MeshInstance3D]) -> void:
	_log("--- SECTION 1: Male_Ranger_* MeshInstance3D / Skin dumps ---")
	_log("Search root: %s" % GENERAL_SKELETON_PATH)
	_log("Match rule: MeshInstance3D where itself or an ancestor (within the search root)")
	_log("            has a name starting with '%s'." % RANGER_PREFIX)
	_log("Found %d matching MeshInstance3D node(s)." % meshes.size())
	_log("")

	if meshes.is_empty():
		_log("ERROR: no Male_Ranger_* MeshInstance3D nodes found under %s." % GENERAL_SKELETON_PATH)
		_log("")
		return

	for mesh_instance in meshes:
		_log("Full scene path: %s" % str(mesh_instance.get_path()))
		_log("skeleton NodePath property: %s" % str(mesh_instance.skeleton))

		var skin: Skin = mesh_instance.skin
		_log("skin non-null: %s" % str(skin != null))
		if skin == null:
			_log("  (skin is null — nothing to dump for this mesh)")
			_log("")
			continue

		var bind_count: int = skin.get_bind_count()
		_log("skin.get_bind_count(): %d" % bind_count)
		_log("")
		_log("idx | bind_name              | bind_bone | bind_pose.origin")
		_log("----+------------------------+-----------+----------------------------")
		for i in range(bind_count):
			var bname: StringName = skin.get_bind_name(i)
			var bbone: int = skin.get_bind_bone(i)
			var origin: Vector3 = skin.get_bind_pose(i).origin
			_log("%3d | %-22s | %9d | %s" % [i, "'%s'" % String(bname), bbone, str(origin)])
		_log("")


# ---------------------------------------------------------------------------
# Section 2 — GeneralSkeleton bone enumeration + Humanoid name presence check
# ---------------------------------------------------------------------------
func _section_2_general_skeleton(general_skeleton: Skeleton3D) -> void:
	_log("--- SECTION 2: GeneralSkeleton (target rig) ---")
	_log("Expected node path (relative to scene root): %s" % GENERAL_SKELETON_PATH)

	if general_skeleton == null:
		_log("ERROR: node not found or is not a Skeleton3D at that path.")
		_log("")
		return

	_log("Resolved node path: %s" % str(general_skeleton.get_path()))
	var bone_count: int = general_skeleton.get_bone_count()
	_log("Total bone count: %d" % bone_count)
	_log("")
	_log("idx | name                   | parent_idx | parent_name")
	_log("----+------------------------+------------+------------------------")
	for i in range(bone_count):
		var bname: String = general_skeleton.get_bone_name(i)
		var pidx: int = general_skeleton.get_bone_parent(i)
		var pname: String = "<none>" if pidx < 0 else general_skeleton.get_bone_name(pidx)
		_log("%3d | %-22s | %10d | %s" % [i, bname, pidx, pname])
	_log("")

	_log("Humanoid target-name presence check (find_bone):")
	var missing: PackedStringArray = []
	for hname in HUMANOID_TARGET_NAMES:
		var idx: int = general_skeleton.find_bone(hname)
		_log("  find_bone(\"%-16s\") = %4d   %s" % [hname, idx, ("FOUND" if idx != -1 else "*** MISSING ***")])
		if idx == -1:
			missing.append(hname)
	_log("")
	if missing.is_empty():
		_log("=> All 20 Humanoid target names exist on GeneralSkeleton.")
	else:
		_log("=> MISSING %d of 20 target names: %s" % [missing.size(), ", ".join(missing)])
	_log("")

	# Also: which bone sits at index 0 — the silent fallback target for unresolved named binds
	# (per design doc §1, the resolver snaps a failed name lookup to skeleton bone index 0).
	if bone_count > 0:
		_log("Bone at index 0: '%s'  <-- unresolved named binds silently snap HERE (design doc §1 finding)" % general_skeleton.get_bone_name(0))
	_log("")

	# Bonus check for design doc open question 4: does GeneralSkeleton actually contain
	# finger/toe bones that a richer mapping could target?
	_log("Open question #4 check — does GeneralSkeleton have finger/toe bones at all?")
	var finger_toe_probe: PackedStringArray = [
		"LeftThumbProximal", "LeftIndexProximal", "LeftToes", "RightToes",
		"thumb_01_l", "index_01_l", "ball_l",
	]
	for probe in finger_toe_probe:
		var idx: int = general_skeleton.find_bone(probe)
		_log("  find_bone(\"%-18s\") = %4d   %s" % [probe, idx, ("FOUND" if idx != -1 else "not present")])
	_log("")


# ---------------------------------------------------------------------------
# Section 3 — BoneMap shortcut check (design doc §5 open question 5)
# ---------------------------------------------------------------------------
func _section_3_bonemap_check() -> void:
	_log("--- SECTION 3: BoneMap reference check in Male_Ranger.gltf.import ---")
	_log("Import file: %s" % IMPORT_PATH)

	if not FileAccess.file_exists(IMPORT_PATH):
		_log("ERROR: import file does not exist at that path.")
		_log("")
		return

	var f: FileAccess = FileAccess.open(IMPORT_PATH, FileAccess.READ)
	if f == null:
		_log("ERROR: failed to open import file (FileAccess error %d)." % FileAccess.get_open_error())
		_log("")
		return

	var text: String = f.get_as_text()
	f.close()
	_log("File length: %d characters" % text.length())
	_log("")

	var keywords: PackedStringArray = ["bonemap", "bone_map", "retarget", "skeletonprofile", "bone_renamer", "rename_bones"]
	var file_lines: PackedStringArray = text.split("\n")
	var hit_count := 0
	_log("Lines matching keywords %s (case-insensitive):" % str(keywords))
	for i in range(file_lines.size()):
		var raw_line: String = file_lines[i]
		var lower: String = raw_line.to_lower()
		for kw in keywords:
			if lower.find(kw) != -1:
				hit_count += 1
				_log("  L%4d: %s" % [i + 1, raw_line.strip_edges()])
				break

	_log("")
	if hit_count == 0:
		_log("=> No BoneMap / retarget / SkeletonProfile references found in the import file text.")
		_log("   The design doc's BoneMap shortcut (open question #5) does NOT appear to be")
		_log("   available for this asset — proceed with the hand-maintained dictionary.")
	else:
		_log("=> Found %d matching line(s) above. Inspect them to determine whether a loadable" % hit_count)
		_log("   BoneMap resource path/UID is referenced (e.g. res://... or uid://... or")
		_log("   SubResource(...)) — if so, the design doc's BoneMap shortcut may be viable")
		_log("   and should be tried before committing to the hand-maintained dictionary.")
	_log("")


# ---------------------------------------------------------------------------
# Output helpers
# ---------------------------------------------------------------------------
func _log(line: String) -> void:
	lines.append(line)
	print(line)


func _flush() -> void:
	DirAccess.make_dir_recursive_absolute("res://tmp")
	var out: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.WRITE)
	if out == null:
		push_error("[skin_diagnostic] Failed to open %s for writing (error %d)" % [OUTPUT_PATH, FileAccess.get_open_error()])
		return
	for line in lines:
		out.store_line(line)
	out.close()

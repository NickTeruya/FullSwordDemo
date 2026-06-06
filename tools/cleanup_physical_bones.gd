@tool
extends EditorScript

const REMOVE_PATTERNS: Array[String] = [
	"index", "middle", "little", "ring", "thumb",
	"proximal", "intermediate", "distal", "leaf", "toes"
]

func _run() -> void:
	var root: Node = get_scene()
	if not root:
		push_error("CleanupPhysicalBones: no scene is currently edited")
		return
	print("CleanupPhysicalBones: scanning '", root.name, "' ...")
	var removed: int = _scan(root)
	print("CleanupPhysicalBones: done — removed ", removed, " node(s)")

func _scan(node: Node) -> int:
	var count: int = 0
	# Iterate a copy because we may free children mid-loop
	for child: Node in node.get_children():
		count += _scan(child)
	if node is PhysicalBone3D and _should_remove(node.name):
		print("  removing: ", node.name)
		node.queue_free()
		count += 1
	return count

func _should_remove(node_name: String) -> bool:
	var lower: String = node_name.to_lower()
	for pattern: String in REMOVE_PATTERNS:
		if lower.contains(pattern):
			return true
	return false

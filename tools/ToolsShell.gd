@tool
extends ShellModule
class_name ToolsShell

var logger: GslLogger = GslLogger.get_logger()


func connect_module() -> void:
	set_module_name(&"tools")
	if can_bake_aabb():
		request_button(ModuleButton.button(&"bake_aabb", "Bake AABB"))


func receive_event(event: ModuleEvent) -> void:
	match event.id:
		&"bake_aabb":
			bake_aabb()


func bake_aabb() -> void:
	var root := get_edited_scene_root()
	if root == null:
		logger.log_warning("Bake AABB: missing edited scene root")
		return
	
	var baked := AabbBake.bake_subtree(root)
	logger.log_success("AABB baked (%d MeshInstance3D)" % baked)


func get_edited_scene_root() -> Node:
	if module_hub == null or module_hub.editor == null:
		return null

	var tree := module_hub.editor.get_tree()
	if tree == null:
		return null

	return tree.get_edited_scene_root()


func can_bake_aabb() -> bool:
	var rel := script_relative_path("AABBBake.gd")
	return not rel.is_empty() and ResourceLoader.exists(rel)


func script_relative_path(rel: String) -> String:
	var scr := get_script()
	if scr == null:
		return ""
	var base := String(scr.resource_path).get_base_dir()
	if base.is_empty():
		return ""
	return base.path_join(rel)

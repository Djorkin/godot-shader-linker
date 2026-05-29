@tool
extends EditorPlugin

var editor: Control = null


func _enter_tree():
	build_ui()


func _exit_tree():
	if editor:
		editor.call("shutdown")
		remove_control_from_bottom_panel(editor)
		editor.queue_free()


func _get_plugin_name():
	return "Shader Linker"


func _get_plugin_icon():
	return get_editor_interface().get_editor_theme().get_icon("Shader", "EditorIcons")


func build_ui():
	create_editor()
	editor.attach(CoreShell.new())
	editor.attach(TransportShell.new())
	editor.attach(ToolsShell.new())


func create_editor() -> void:
	var editor_scene := load_editor_scene()
	if editor_scene == null:
		push_error("GSL Editor not loaded")
		return
	editor = editor_scene.instantiate()
	add_control_to_bottom_panel(editor, "Shader Linker")


func load_editor_scene() -> PackedScene:
	var rel := script_relative_path("main/frontend/editor/GSL_Editor.tscn")
	if not rel.is_empty() and ResourceLoader.exists(rel):
		return ResourceLoader.load(rel)
	push_error("Scene not found: " + rel)
	return null


func script_relative_path(rel: String) -> String:
	var scr := get_script()
	if scr == null:
		return ""
	var base := String(scr.resource_path).get_base_dir()
	if base.is_empty():
		return ""
	return base.path_join(rel)

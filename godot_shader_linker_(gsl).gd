@tool
extends EditorPlugin

var Editor_inst: Control = null


func _enter_tree():
	build_ui()


func _exit_tree():
	if Editor_inst:
		Editor_inst.call("shutdown")
		remove_control_from_bottom_panel(Editor_inst)
		Editor_inst.queue_free()


func _get_plugin_name():
	return "Shader Linker"


func _get_plugin_icon():
	return get_editor_interface().get_editor_theme().get_icon("Shader", "EditorIcons")


func build_ui():
	create_editor()
	
	# Модуль Node, его нужно добавить в дерево, иначе http запросы не будут работать
	var TM_inst = TransportModule.new()
	Editor_inst.add_child(TM_inst)
	# Подключаем UI модуля после того, как Editor_inst и TM_inst попадут в дерево
	
	
	Editor_inst.attach_module(CoreModule.new(), "core")
	Editor_inst.attach_module(ToolsModule.new(), "tools", Editor_inst.Slot.MAIN_VBOX_CONTAINER)
	Editor_inst.attach_module(TM_inst, "transport", Editor_inst.Slot.MAIN_VBOX_CONTAINER)


func create_editor() -> void:
	var editor_scene := load_editor_scene()
	if editor_scene == null:
		push_error("GSL Editor not loaded")
		return
	Editor_inst = editor_scene.instantiate()
	add_control_to_bottom_panel(Editor_inst, "Shader Linker")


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

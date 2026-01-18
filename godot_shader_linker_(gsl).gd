@tool
extends EditorPlugin

var bottom_button = preload("res://addons/godot_shader_linker_(gsl)/CORE/frontend/UI/GSL_Editor.tscn")

func _enter_tree():
	bottom_button = bottom_button.instantiate()
	add_control_to_bottom_panel(bottom_button, "Shader Linker")

func _exit_tree():
	if bottom_button:
		remove_control_from_bottom_panel(bottom_button)
		bottom_button.queue_free()

func _get_plugin_name():
	return "Shader Linker"

func _get_plugin_icon():
	return get_editor_interface().get_editor_theme().get_icon("Shader", "EditorIcons")

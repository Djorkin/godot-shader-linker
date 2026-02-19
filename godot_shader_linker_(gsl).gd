@tool
extends EditorPlugin

var Editor = preload("res://addons/godot_shader_linker_(gsl)/CORE/frontend/UI/GSL_Editor.tscn")
var Editor_inst: Control = null
var TM_inst: TransportModule = null

func _enter_tree():
	build_ui()


func _exit_tree():
	if Editor_inst:
		# Перед выгрузкой UI аккуратно отцепляем модули, чтобы отключить сигналы и освободить UI модулей.
		if Editor_inst.has_method("detach_module"):
			Editor_inst.call("detach_module", "transport")
		remove_control_from_bottom_panel(Editor_inst)
		Editor_inst.queue_free()
	TM_inst = null


func _get_plugin_name():
	return "Shader Linker"


func _get_plugin_icon():
	return get_editor_interface().get_editor_theme().get_icon("Shader", "EditorIcons")


func build_ui():
	Editor_inst = Editor.instantiate()
	TM_inst = TransportModule.new()
	add_control_to_bottom_panel(Editor_inst, "Shader Linker")
	# Модуль Node, его нужно добавить в дерево, иначе http запросы не будут работать
	Editor_inst.add_child(TM_inst)
	# Подключаем UI модуля после того, как Editor_inst и TM_inst попадут в дерево
	Editor_inst.attach_module(TM_inst, "transport", Editor_inst.Slot.MAIN_VBOX_CONTAINER)

@tool
class_name SaverUI
extends Control


var save_path: String = "res://"
var texture_base_dir: String = "res://GSL_Textures"

var file_dialog: EditorFileDialog = null
var current_builder: ShaderBuilder = null

var saver: ShaderSaver = null


func _enter_tree() -> void:
	saver = ShaderSaver.new()
	saver.texture_base_dir = texture_base_dir
	configure_file_dialog()


func _exit_tree() -> void:
	if saver != null:
		saver.unsubscribe_fs_signals()


func set_texture_base_dir(path: String) -> void:
	# Вызывается снаружи (CoreModule/Editor Settings), чтобы синхронизировать путь
	texture_base_dir = path
	if saver != null:
		saver.texture_base_dir = path


func configure_file_dialog() -> void:
	if file_dialog != null and is_instance_valid(file_dialog):
		return
	file_dialog = EditorFileDialog.new()
	file_dialog.file_mode = EditorFileDialog.FILE_MODE_SAVE_FILE
	file_dialog.access = EditorFileDialog.ACCESS_RESOURCES
	file_dialog.file_selected.connect(Callable(self, "on_file_selected"))
	add_child(file_dialog)


func save_shader_dialog(builder: ShaderBuilder) -> void:
	current_builder = builder
	if file_dialog == null:
		return
	file_dialog.title = "Save Shader"
	file_dialog.filters = ["*.gdshader; Godot Shader File"]
	file_dialog.current_dir = save_path
	file_dialog.popup_centered(Vector2i(800, 600))


func save_material_dialog(builder: ShaderBuilder) -> void:
	current_builder = builder
	if file_dialog == null:
		return
	file_dialog.title = "Save Material"
	file_dialog.filters = ["*.tres; Godot Material File"]
	file_dialog.current_dir = save_path
	file_dialog.popup_centered(Vector2i(800, 600))


func on_file_selected(path: String) -> void:
	if saver == null:
		return
	if current_builder == null:
		return

	# Запоминаем последнюю директорию для удобства
	save_path = path.get_base_dir()

	if path.ends_with(".gdshader"):
		saver.save_shader_file(path, current_builder)
	elif path.ends_with(".tres"):
		saver.save_material_file(path, current_builder)

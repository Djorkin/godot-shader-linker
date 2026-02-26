@tool
class_name TextureFileManager
extends RefCounted

# Отвечает только за пути/копирование текстур в проект (res://)

var logger: GslLogger = GslLogger.get_logger()

var texture_base_dir: String = "res://GSL_Textures"
var texture_copy_policy: String = "copy_if_outside" # copy_if_outside | none


func ensure_texture_path(raw_path: String, material_name: String) -> String:
	if raw_path.is_empty():
		return raw_path

	# Если уже ресурс проекта, оставляем как есть
	if raw_path.begins_with("res://"):
		return raw_path

	# Если политика не предполагает копирования, оставляем как есть
	if texture_copy_policy != "copy_if_outside":
		return raw_path

	var base_dir := build_texture_dir(material_name)
	if not ensure_directory_exists(base_dir):
		return raw_path

	var src_abs := resolve_source_absolute(raw_path)
	if src_abs.is_empty():
		return raw_path

	return copy_texture_if_needed(src_abs, raw_path.get_file(), base_dir)


func build_texture_dir(material_name: String) -> String:
	var base_dir := texture_base_dir
	if base_dir.is_empty():
		base_dir = "res://GSL_Textures"
	base_dir = base_dir.rstrip("/")
	if not material_name.is_empty():
		base_dir += "/" + material_name
	return base_dir


func ensure_directory_exists(base_dir: String) -> bool:
	var project_abs := ProjectSettings.globalize_path(base_dir)
	if DirAccess.open(project_abs) != null:
		return true
	var err := DirAccess.make_dir_recursive_absolute(project_abs)
	if err != OK:
		logger.log_warning("Failed to create directory: %s (code %d)" % [base_dir, err])
		return false
	return true


func resolve_source_absolute(raw_path: String) -> String:
	# Абсолютные пути и user:// тоже поддерживаем
	if raw_path.begins_with("user://") or raw_path.begins_with("res://"):
		return ProjectSettings.globalize_path(raw_path)
	if raw_path.is_absolute_path():
		return raw_path
	# Относительный путь непонятно откуда считать -> Оставляем как есть
	return raw_path


func copy_texture_if_needed(src_abs: String, file_name: String, base_dir: String) -> String:
	var dst_project_abs := ProjectSettings.globalize_path(base_dir)
	var dst_abs := dst_project_abs.path_join(file_name)

	if FileAccess.file_exists(dst_abs):
		if files_are_identical_by_size(src_abs, dst_abs):
			return base_dir + "/" + file_name

	var copy_err := DirAccess.copy_absolute(src_abs, dst_abs)
	if copy_err != OK:
		logger.log_warning("Failed to copy texture: %s -> %s (code %d)" % [src_abs, dst_abs, copy_err])
		return src_abs

	return base_dir + "/" + file_name


func files_are_identical_by_size(src_abs: String, dst_abs: String) -> bool:
	var src_f := FileAccess.open(src_abs, FileAccess.READ)
	var dst_f := FileAccess.open(dst_abs, FileAccess.READ)
	if src_f == null or dst_f == null:
		return false
	return src_f.get_length() == dst_f.get_length()

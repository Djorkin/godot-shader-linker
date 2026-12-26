@tool
class_name GSLLogFile
extends RefCounted

const DEFAULT_DIR := "user://gsl_logs"

var dir_path: String = DEFAULT_DIR


func _init(_dir_path: String = DEFAULT_DIR) -> void:
	set_dir(_dir_path)


func set_dir(path: String) -> void:
	dir_path = path.strip_edges().trim_suffix("/")


func get_file_path(file_name: String) -> String:
	return dir_path.path_join(file_name)


func ensure_dir() -> Error:
	var abs_dir := ProjectSettings.globalize_path(dir_path)
	
	if DirAccess.dir_exists_absolute(abs_dir):
		return OK
	
	return DirAccess.make_dir_recursive_absolute(abs_dir)


func write(file_name: String, text: String) -> Error:
	var err := ensure_dir()
	if err != OK:
		return err
	
	var file := FileAccess.open(get_file_path(file_name), FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	
	file.store_string(text)
	file.close()
	
	return OK


func append_line(file_name: String, line: String) -> Error:
	var err := ensure_dir()
	if err != OK:
		return err
	
	var path := get_file_path(file_name)
	var file: FileAccess
	
	if FileAccess.file_exists(path):
		file = FileAccess.open(path, FileAccess.READ_WRITE)
	else:
		file = FileAccess.open(path, FileAccess.WRITE)
	
	if file == null:
		return FileAccess.get_open_error()
	
	file.seek_end()
	file.store_line(line)
	file.close()
	
	return OK

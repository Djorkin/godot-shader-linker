@tool
class_name ImportWatcher
extends RefCounted


var logger: GSLLogger = GSLLogger.get_logger()

var callback: Callable = Callable()


func connect_to_fs(cb: Callable) -> void:
	callback = cb
	var fs := EditorInterface.get_resource_filesystem()
	if fs == null:
		logger.log_warning("ResourceFilesystem is unavailable; watcher is not connected")
		return
	
	if not fs.filesystem_changed.is_connected(on_filesystem_changed):
		fs.filesystem_changed.connect(on_filesystem_changed)
	if not fs.resources_reimported.is_connected(on_resources_reimported):
		fs.resources_reimported.connect(on_resources_reimported)


func disconnect_from_fs() -> void:
	var fs := EditorInterface.get_resource_filesystem()
	if fs != null:
		if fs.filesystem_changed.is_connected(on_filesystem_changed):
			fs.filesystem_changed.disconnect(on_filesystem_changed)
		if fs.resources_reimported.is_connected(on_resources_reimported):
			fs.resources_reimported.disconnect(on_resources_reimported)
	
	callback = Callable()


func request_scan() -> void:
	var fs := EditorInterface.get_resource_filesystem()
	if fs != null:
		fs.scan()


func on_resources_reimported(_paths: PackedStringArray) -> void:
	invoke_callback()


func on_filesystem_changed() -> void:
	invoke_callback()


func invoke_callback() -> void:
	if callback.is_valid():
		callback.call()

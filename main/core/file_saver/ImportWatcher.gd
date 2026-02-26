@tool
class_name ImportWatcher
extends RefCounted

# Отвечает только за подписку на изменения ResourceFilesystem и запуск scan()
# ShaderSaver дает коллбек, который будет вызываться при изменениях

var logger: GslLogger = GslLogger.get_logger()

const SIGNAL_FILESYSTEM_CHANGED: StringName = &"filesystem_changed"
const SIGNAL_RESOURCES_REIMPORTED: StringName = &"resources_reimported"

var callback: Callable = Callable()


func connect_to_fs(cb: Callable) -> void:
	callback = cb
	var fs := EditorInterface.get_resource_filesystem()
	if fs == null:
		logger.log_warning("ResourceFilesystem is unavailable; watcher is not connected")
		return

	# Сигналы ресурсной БД (editor-only)
	SignalUtils.object_signal_connect_safe(fs, SIGNAL_FILESYSTEM_CHANGED, Callable(self, "on_filesystem_changed"))
	if fs.has_signal(SIGNAL_RESOURCES_REIMPORTED):
		SignalUtils.object_signal_connect_safe(fs, SIGNAL_RESOURCES_REIMPORTED, Callable(self, "on_resources_reimported"))


func disconnect_from_fs() -> void:
	var fs := EditorInterface.get_resource_filesystem()
	if fs != null:
		SignalUtils.object_signal_disconnect_safe(fs, SIGNAL_FILESYSTEM_CHANGED, Callable(self, "on_filesystem_changed"))
		if fs.has_signal(SIGNAL_RESOURCES_REIMPORTED):
			SignalUtils.object_signal_disconnect_safe(fs, SIGNAL_RESOURCES_REIMPORTED, Callable(self, "on_resources_reimported"))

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

extends RefCounted
class_name ToolsModule

var editor_port_in: Callable = Callable()
var logger_ui: Control
var logger: GslLogger = GslLogger.get_logger()

const CMD_BAKE_AABB: StringName = &"cmd/tools/bake_aabb"
const SETTING_DEBUG_LOGGING: StringName = &"setting/debug_logging"


func _init() -> void:
	# Держим источник правды в ProjectSettings, а UI генерируется через get_settings
	logger.debug_logging = bool(ProjectSettings.get_setting("gsl/debug_logging", false))

	var scene := load_scene()
	if scene == null:
		logger_ui = Control.new()
		return
	logger_ui = scene.instantiate()


func get_ui() -> Control:
	return logger_ui


func get_settings() -> Dictionary:
	return {
		SETTING_DEBUG_LOGGING: {"type": "toggle", "label": "Debug Logging", "value": logger.debug_logging},
	}

func get_actions() -> Dictionary:
	# Регистрируем кнопку только если инструмент реально присутствует в сборке
	var rel := script_relative_path("AABBBake.gd")
	if rel.is_empty() or not ResourceLoader.exists(rel):
		return {}
	return {
		CMD_BAKE_AABB: {"text": "Bake AABB", "data": null},
	}


func set_editor_port_in(callback: Callable) -> void:
	editor_port_in = callback


func _on_port_out(id: StringName, data: Variant) -> void:
	match id:
		CMD_BAKE_AABB:
			if data is Node:
				var baked := AabbBake.bake_subtree(data)
				logger.log_success("AABB baked (%d MeshInstance3D)" % baked)
			else:
				logger.log_warning("Bake AABB: missing root Node")
		SETTING_DEBUG_LOGGING:
			var enabled := bool(data)
			logger.debug_logging = enabled
			ProjectSettings.set_setting("gsl/debug_logging", enabled)
			ProjectSettings.save()
		_:
			pass


func load_scene() -> PackedScene:
	var rel := script_relative_path("logger/UI/M_Log.tscn")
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

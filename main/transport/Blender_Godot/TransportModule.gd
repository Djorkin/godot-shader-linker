@tool
extends Node
class_name TransportModule

var logger: GslLogger = GslLogger.get_logger()

var SSL_inst: ServerStatusListener = ServerStatusListener.new()
var Importer_inst: Importer = Importer.new()

var status_scene: PackedScene
var status_ui: Control

const SIGNAL_SSL_MATERIAL_DATA_RECEIVED: StringName = &"material_data_received"
const SIGNAL_SSL_SERVER_STATUS_CHANGED: StringName = &"server_status_changed"
const SIGNAL_STATUS_UI_REFRESH_STATUS: StringName = &"refresh_status"

# Порты (входы) модуля
const CMD_REQUEST_MATERIAL_DATA: StringName = &"cmd/request_material_data"
const SETTING_JSON_DIR_PATH: StringName = &"setting/json_dir_path"
const SETTING_JSON_DEBUG_ENABLED: StringName = &"setting/json_debug_enabled"

# Порты (выходы) модуля
const EVT_MATERIAL_DATA_RECEIVED: StringName = &"evt/material_data_received"

enum Status {
	CONNECTED,
	DISCONNECTED,
	CHECKING,
	ERROR,
}

var editor_port_in: Callable = Callable()


func set_editor_port_in(callback: Callable) -> void:
	editor_port_in = callback


func _on_port_out(id: StringName, data: Variant) -> void:
	match id:
		CMD_REQUEST_MATERIAL_DATA:
			request_material_data()
		SETTING_JSON_DIR_PATH:
			set_json_dir_path(str(data))
		SETTING_JSON_DEBUG_ENABLED:
			set_json_debug_enabled(bool(data))
		_:
			pass


func _ready() -> void:
	if Importer_inst != null:
		Importer_inst.set_json_dir_path(str(ProjectSettings.get_setting("gsl/json_dir_path", Importer_inst.json_dir_path)))
		Importer_inst.set_json_debug_enabled(bool(ProjectSettings.get_setting("gsl/json_debug_enabled", Importer_inst.json_debug_enabled)))

	status_scene = load_scene()
	if status_scene != null:
		status_ui = status_scene.instantiate()
	else:
		logger.log_error("TransportModule: status UI scene is missing, module will run without UI")
		status_ui = Control.new()

	connect_signals()
	SSL_inst.check_server()


func _process(_delta: float) -> void:
	if SSL_inst:
		SSL_inst.poll_udp()


func _exit_tree() -> void:
	disconnect_signals()
	if SSL_inst:
		SSL_inst.shutdown()
		SSL_inst = null


func get_ui() -> Control:
	return status_ui


func get_settings() -> Dictionary[StringName, Dictionary]:
	return {
		SETTING_JSON_DEBUG_ENABLED: {"type": "toggle", "label": "JSON Debug", "value": Importer_inst.json_debug_enabled},
		SETTING_JSON_DIR_PATH: {"type": "path", "label": "JSON Dir", "value": Importer_inst.json_dir_path}
	}


func set_json_dir_path(path: String) -> void:
	if Importer_inst != null:
		Importer_inst.set_json_dir_path(path)
		ProjectSettings.set_setting("gsl/json_dir_path", Importer_inst.json_dir_path)
		ProjectSettings.save()


func set_json_debug_enabled(enabled: bool) -> void:
	if Importer_inst != null:
		Importer_inst.set_json_debug_enabled(enabled)
		ProjectSettings.set_setting("gsl/json_debug_enabled", Importer_inst.json_debug_enabled)
		ProjectSettings.save()


func request_material_data() -> void:
	if not current_status_ok():
		return
	SSL_inst.request_material()


func _on_raw_material_data_received(data: Dictionary) -> void:
	var cleaned_data := Importer_inst.data_transfer(data)
	if editor_port_in.is_valid():
		editor_port_in.call(EVT_MATERIAL_DATA_RECEIVED, cleaned_data)


func _on_refresh_status() -> void:
	if not current_status_ok():
		return
	logger.log_info("Refreshing server status")
	SSL_inst.check_server()


func _on_server_status_changed(status: ServerStatusListener.Status) -> void:
	if not is_instance_valid(status_ui):
		return
	if not status_ui.is_inside_tree():
		return
	status_ui.update_status(status)


func current_status_ok() -> bool:
	if not SSL_inst:
		return false
	match SSL_inst.current_status:
		ServerStatusListener.Status.CONNECTED:
			return true
		ServerStatusListener.Status.DISCONNECTED:
			logger.log_warning("Cannot link material: Blender server is disconnected")
		ServerStatusListener.Status.CHECKING_PORT:
			logger.log_warning("Still checking Blender server status, please wait")
		ServerStatusListener.Status.ERROR:
			logger.log_error("Cannot link material: Blender server is in error state")
	return false


func load_scene() -> PackedScene:
	var rel := script_relative_path("UI/M_Status.tscn")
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


func connect_signals() -> void:
	if SSL_inst != null:
		# Транспорт <--- SSL
		SignalUtils.object_signal_connect_safe(
			SSL_inst,
			SIGNAL_SSL_MATERIAL_DATA_RECEIVED,
			Callable(self, "_on_raw_material_data_received")
		)
		SignalUtils.object_signal_connect_safe(
			SSL_inst,
			SIGNAL_SSL_SERVER_STATUS_CHANGED,
			Callable(self, "_on_server_status_changed")
		)

	if status_ui != null and is_instance_valid(status_ui) and status_ui.has_signal(SIGNAL_STATUS_UI_REFRESH_STATUS):
		# Транспорт <--- status_ui
		SignalUtils.object_signal_connect_safe(
			status_ui,
			SIGNAL_STATUS_UI_REFRESH_STATUS,
			Callable(self, "_on_refresh_status")
		)


func disconnect_signals() -> void:
	if SSL_inst != null:
		SignalUtils.object_signal_disconnect_safe(
			SSL_inst,
			SIGNAL_SSL_MATERIAL_DATA_RECEIVED,
			Callable(self, "_on_raw_material_data_received")
		)
		SignalUtils.object_signal_disconnect_safe(
			SSL_inst,
			SIGNAL_SSL_SERVER_STATUS_CHANGED,
			Callable(self, "_on_server_status_changed")
		)

	if status_ui != null and is_instance_valid(status_ui) and status_ui.has_signal(SIGNAL_STATUS_UI_REFRESH_STATUS):
		SignalUtils.object_signal_disconnect_safe(
			status_ui,
			SIGNAL_STATUS_UI_REFRESH_STATUS,
			Callable(self, "_on_refresh_status")
		)

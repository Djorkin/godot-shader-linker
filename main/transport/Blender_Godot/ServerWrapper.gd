@tool
extends Control
class_name ServerWrapper

var logger: GslLogger = GslLogger.get_logger()

var SSL_inst: ServerStatusListener = ServerStatusListener.new()
var status_ui: Control = null

signal raw_material_data_received(data: Dictionary)


func _init() -> void:
	custom_minimum_size = Vector2(0, 30)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN


func _ready() -> void:
	var status_scene = load_scene()
	if status_scene != null:
		status_ui = status_scene.instantiate()
		add_child(status_ui)
	else:
		logger.log_error("TransportModule: status UI scene is missing, module will run without UI")
		status_ui = Control.new()
		add_child(status_ui)
	
	if status_ui != null:
		status_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	connect_signals()
	SSL_inst.check_server()


func request_material_data() -> void:
	if not current_status_ok():
		return
	SSL_inst.request_material()


func _on_raw_material_data_received(data: Dictionary) -> void:
	raw_material_data_received.emit(data)


func _process(_delta: float) -> void:
	if SSL_inst:
		SSL_inst.poll_udp()


func _exit_tree() -> void:
	disconnect_signals()
	if SSL_inst:
		SSL_inst.shutdown()
		SSL_inst = null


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
	# self <--material_data_received-- SSL
	# self <--server_status_changed-- SSL
	if SSL_inst != null:
		SignalUtils.object_signal_connect_safe(SSL_inst, &"material_data_received", Callable(self, "_on_raw_material_data_received"))
		SignalUtils.object_signal_connect_safe(SSL_inst, &"server_status_changed", Callable(self, "_on_server_status_changed"))
	# self <--refresh_status-- status_ui
	if status_ui != null:
		SignalUtils.object_signal_connect_safe(status_ui, &"refresh_status", Callable(self, "_on_refresh_status"))


func disconnect_signals() -> void:
	if SSL_inst:
		SignalUtils.object_signal_disconnect_safe(SSL_inst, &"material_data_received", Callable(self, "_on_raw_material_data_received"))
		SignalUtils.object_signal_disconnect_safe(SSL_inst, &"server_status_changed", Callable(self, "_on_server_status_changed"))
	if status_ui:
		SignalUtils.object_signal_disconnect_safe(status_ui, &"refresh_status", Callable(self, "_on_refresh_status"))

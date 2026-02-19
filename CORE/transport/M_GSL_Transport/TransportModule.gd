@tool
extends Node
class_name TransportModule

var logger: GslLogger = GslLogger.get_logger()

var SSL_inst : ServerStatusListener = ServerStatusListener.new()
var Importer_inst : Importer = Importer.new()

var status_scene: PackedScene
var def_path: String = "res://addons/godot_shader_linker_(gsl)/CORE/transport/M_GSL_Transport/UI/M_Status.tscn"
var status_ui: Control


enum Status {
	CONNECTED,
	DISCONNECTED,
	CHECKING,
	ERROR,
}

# Выходы
signal material_data_received(data: Dictionary)

var connected: bool = false


func _ready() -> void:
	status_scene = load_scene(def_path)
	status_ui = status_scene.instantiate()

	# Сырые данные от сервера -> нормализуем через Importer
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


func _on_raw_material_data_received(data: Dictionary) -> void:
	var cleaned_data = Importer_inst.data_transfer(data)
	material_data_received.emit(cleaned_data)


func request_material_data() -> void:
	if not current_status_ok():
		return
	SSL_inst.request_material()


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


func load_scene(path : String) -> PackedScene:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		return ResourceLoader.load(path)
	if path == def_path:
		var rel := script_relative_path("UI/M_Status.tscn")
		if not rel.is_empty() and ResourceLoader.exists(rel):
			return ResourceLoader.load(rel)
	push_error("Scene not found: " + path)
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
	if connected:
		return
	connected = true

	if SSL_inst != null:
		object_signal_connect_safe(SSL_inst, "material_data_received", Callable(self, "_on_raw_material_data_received"))
		object_signal_connect_safe(SSL_inst, "server_status_changed", Callable(self, "_on_server_status_changed"))

	if status_ui != null and is_instance_valid(status_ui) and status_ui.has_signal("refresh_status"):
		object_signal_connect_safe(status_ui, "refresh_status", Callable(self, "_on_refresh_status"))


func disconnect_signals() -> void:
	if not connected:
		return
	connected = false

	if SSL_inst != null:
		object_signal_disconnect_safe(SSL_inst, "material_data_received", Callable(self, "_on_raw_material_data_received"))
		object_signal_disconnect_safe(SSL_inst, "server_status_changed", Callable(self, "_on_server_status_changed"))

	if status_ui != null and is_instance_valid(status_ui) and status_ui.has_signal("refresh_status"):
		object_signal_disconnect_safe(status_ui, "refresh_status", Callable(self, "_on_refresh_status"))


func object_signal_connect_safe(obj: Object, signal_name: String, cb: Callable) -> void:
	if not obj.is_connected(signal_name, cb):
		obj.connect(signal_name, cb)


func object_signal_disconnect_safe(obj: Object, signal_name: String, cb: Callable) -> void:
	if obj.is_connected(signal_name, cb):
		obj.disconnect(signal_name, cb)

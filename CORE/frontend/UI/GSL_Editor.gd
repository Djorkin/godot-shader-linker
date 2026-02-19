@tool
extends Control

var logger: GslLogger = GslLogger.get_logger()

var Saver_inst : ShaderSaver = ShaderSaver.new()

var LR_inst: LibraryRegistry = LibraryRegistry.new()
var Pipeline_inst: ShaderPipeline = ShaderPipeline.new(LR_inst)

@onready var action_panel = %Action_Panel
@onready var log_module = %LOG
@onready var settings_ui = %Settings

enum SaveMode { NONE, SHADER, MATERIAL }
var save_mode: int = SaveMode.NONE


signal update_json_dir_path(path: String)
signal update_json_debug_enabled(enabled: bool)
signal update_debug_logging_enabled(enabled: bool)
signal request_material_data()

var modules_by_id: Dictionary[String, Object] = {}
var modules_ui: Dictionary[String, Control] = {}
var modules_connections: Dictionary[String, Dictionary] = {}

enum Slot { TAB_BAR, MAIN_TAB, MAIN_VBOX_CONTAINER }

@onready var tab_bar: TabContainer = %TabBar
@onready var main_tab: Control = %MainTab
@onready var main_vbox: Control = %MainVboxContainer

func get_editor_slot(slot: Slot) -> Control:
	match slot:
		Slot.TAB_BAR:
			return tab_bar
		Slot.MAIN_TAB:
			return main_tab
		Slot.MAIN_VBOX_CONTAINER:
			return main_vbox
		_:
			return main_vbox


# Подключение модуля с использованием duck-typing
func attach_module(module: Object = null, id: String = "", editor_slot: Slot = Slot.TAB_BAR) -> void:
	if module == null:
		return 
		
	if not is_node_ready():
		call_deferred("attach_module", module, id, editor_slot)
		return
	
	var module_id := id.strip_edges()
	if module_id.is_empty():
		logger.log_error("attach_module: missing module id")
		return 
	
	# Пока что, подключаем модуль только один раз (без замены)
	if modules_by_id.has(module_id):
		logger.log_warning("attach_module(%s): id already attached, skipping" % module_id)
		return
	
	if not module.has_method("get_ui"):
		logger.log_error("attach_module(%s): missing get_ui()" % module_id)
		return
	var ui = module.call("get_ui")
	if not (ui is Control):
		logger.log_error("attach_module(%s): get_ui() must return Control" % module_id)
		return
	
	var slot: Control = get_editor_slot(editor_slot)
	slot.add_child(ui)
	
	modules_by_id[module_id] = module
	modules_ui[module_id] = ui
	
	bind_module(module_id, module)


func detach_module(id: String) -> void:
	var module_id := id.strip_edges()
	if module_id.is_empty():
		return

	unbind_module(module_id)

	var ui: Control = modules_ui.get(module_id, null)
	if ui != null and is_instance_valid(ui):
		ui.queue_free()
	modules_ui.erase(module_id)
	modules_by_id.erase(module_id)


# Подключение сигналов
# Редактор <-- Модуль
# Модуль --> Редактор
func bind_module(module_id: String, module: Object) -> void:
	var connections: Dictionary = {}

	# <--
	if module.has_method("request_material_data"):
		signal_connect_safe(request_material_data, Callable(module, "request_material_data"))
		connections["request_material_data"] = Callable(module, "request_material_data")

	# -->
	if module.has_signal("material_data_received"):
		object_signal_connect_safe(module, "material_data_received", Callable(self, "_on_transfer_data"))
		connections["material_data_received"] = Callable(self, "_on_transfer_data")

	modules_connections[module_id] = connections
	logger.log_debug("modules_connections: " + str(modules_connections))


func unbind_module(module_id: String) -> void:
	var module: Object = modules_by_id.get(module_id, null)
	var connections: Dictionary = modules_connections.get(module_id, {})

	if module != null and is_instance_valid(module):
		if connections.has("material_data_received") and module.has_signal("material_data_received"):
			var data_callable: Callable = connections["material_data_received"]
			object_signal_disconnect_safe(module, "material_data_received", data_callable)

	if connections.has("request_material_data"):
		var req_callable: Callable = connections["request_material_data"]
		signal_disconnect_safe(request_material_data, req_callable)

	modules_connections.erase(module_id)
	logger.log_debug("modules_connections after erase: " + str(modules_connections))


func signal_connect_safe(_signal: Signal, callable: Callable) -> void:
	if not _signal.is_connected(callable):
		_signal.connect(callable)


func signal_disconnect_safe(_signal: Signal, callable: Callable) -> void:
	if _signal.is_connected(callable):
		_signal.disconnect(callable)


func object_signal_connect_safe(obj: Object, signal_name: String, callable: Callable) -> void:
	if not obj.is_connected(signal_name, callable):
		obj.connect(signal_name, callable)


func object_signal_disconnect_safe(obj: Object, signal_name: String, callable: Callable) -> void:
	if obj.is_connected(signal_name, callable):
		obj.disconnect(signal_name, callable)


func _ready() -> void:
	logger.message_emitted.connect(_on_log_message)
	add_child(Saver_inst)
	load_gsl_settings()
	LR_inst.load_libraries()
	Pipeline_inst.builder_ready.connect(builder_ready)
	action_panel.create_shader.connect(_on_create_shader_pressed)
	action_panel.create_material.connect(_on_create_material_pressed)
	action_panel.bake_aabb.connect(_on_bake_aabb_pressed)
	settings_ui.debug_logging_changed.connect(_on_debug_logging_changed)
	settings_ui.json_debug_changed.connect(_on_json_debug_changed)
	settings_ui.json_dir_path_changed.connect(_on_json_dir_path_changed)
	settings_ui.save_tex_path_changed.connect(_on_save_tex_path_changed)

func _on_log_message(text: String) -> void:
	log_module.append_line(text)

func _on_create_shader_pressed() -> void:
	save_mode = SaveMode.SHADER
	request_material_data.emit()

func _on_create_material_pressed() -> void:
	save_mode = SaveMode.MATERIAL
	request_material_data.emit()

func _on_bake_aabb_pressed() -> void:
	AabbBake.bake_subtree(get_tree().get_edited_scene_root())
	logger.log_success("AABB baked")

func builder_ready(builder: ShaderBuilder) -> void:
	if save_mode == SaveMode.SHADER:
		Saver_inst.save_shader_dialog(builder)
	elif save_mode == SaveMode.MATERIAL:
		Saver_inst.save_material_dialog(builder)
	save_mode = SaveMode.NONE

func _on_debug_logging_changed(enabled: bool) -> void:
	update_debug_logging_enabled.emit(enabled)
	ProjectSettings.set_setting("gsl/debug_logging", enabled)
	ProjectSettings.save()

func _on_json_debug_changed(enabled: bool) -> void:
	update_json_debug_enabled.emit(enabled)
	ProjectSettings.set_setting("gsl/json_debug_enabled", enabled)
	ProjectSettings.save()

func _on_json_dir_path_changed(path: String) -> void:
	update_json_dir_path.emit(path)
	ProjectSettings.set_setting("gsl/json_dir_path", path)
	ProjectSettings.save()

func load_gsl_settings() -> void:
	var debug_enabled := ProjectSettings.get_setting("gsl/debug_logging", false)
	var json_enabled := ProjectSettings.get_setting("gsl/json_debug_enabled", false)
	var json_path := str(ProjectSettings.get_setting("gsl/json_dir_path", "user://gsl_logs"))
	var base_dir := str(ProjectSettings.get_setting("gsl/texture_base_dir", "res://GSL_Textures"))

	if Saver_inst:
		Saver_inst.texture_base_dir = base_dir

	update_debug_logging_enabled.emit(debug_enabled)
	update_json_debug_enabled.emit(json_enabled)
	update_json_dir_path.emit(json_path)

	if settings_ui:
		settings_ui.set_debug_logging_enabled(debug_enabled)
		settings_ui.set_json_debug_enabled(json_enabled)
		settings_ui.set_json_dir_path(json_path)
		settings_ui.set_tex_dir_path(base_dir)

func _on_save_tex_path_changed(path: String) -> void:
	var cleaned := path.strip_edges()
	if cleaned.is_empty():
		cleaned = "res://GSL_Textures"
	if not cleaned.begins_with("res://"):
		cleaned = "res://" + cleaned.trim_prefix("res://")
	if cleaned.ends_with("/"):
		cleaned = cleaned.left(cleaned.length() - 1)
	ProjectSettings.set_setting("gsl/texture_base_dir", cleaned)
	ProjectSettings.save()
	if Saver_inst:
		Saver_inst.texture_base_dir = cleaned

func _on_transfer_data(data: Dictionary) -> void:
	Pipeline_inst.data_transfer(data)

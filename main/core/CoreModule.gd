@tool
extends RefCounted
class_name CoreModule

enum SaveMode { NONE, SHADER, MATERIAL }
var save_mode: int = SaveMode.NONE


var logger: GslLogger = GslLogger.get_logger()

var LR_inst: LibraryRegistry = LibraryRegistry.new()
var Pipeline_inst: ShaderPipeline = ShaderPipeline.new(LR_inst)

const SIGNAL_BUILDER_READY: StringName = &"builder_ready"

# Порты (входы) модуля
const CMD_ACCEPT_DATA: StringName = &"cmd/accept_data"
const CMD_SET_SAVE_MODE: StringName = &"cmd/set_save_mode"
const CMD_CREATE_SHADER: StringName = &"cmd/core/create_shader"
const CMD_CREATE_MATERIAL: StringName = &"cmd/core/create_material"
const SETTING_TEXTURE_BASE_DIR: StringName = &"setting/texture_base_dir"

# Порты (выходы) модуля
const EVT_BUILDER_READY: StringName = &"evt/builder_ready"

var saver_ui: SaverUI = null
var texture_base_dir: String = "res://GSL_Textures"
var editor_port_in: Callable = Callable()

func _init() -> void:
	texture_base_dir = str(ProjectSettings.get_setting("gsl/texture_base_dir", texture_base_dir))
	connect_signals()
	LR_inst.load_libraries()


# TODO: Вынести UI часть
func get_ui() -> Control:
	if saver_ui == null or not is_instance_valid(saver_ui):
		saver_ui = SaverUI.new()
		# Синхронизируем настройки сразу при создании UI
		saver_ui.set_texture_base_dir(texture_base_dir)
	return saver_ui


func get_settings() -> Dictionary[StringName, Dictionary]:
	return {
		SETTING_TEXTURE_BASE_DIR: {"type": "path", "label": "Texture Base Dir", "value": texture_base_dir}
	}

func get_actions() -> Dictionary:
	return {
		CMD_CREATE_SHADER: {"text": "Create Shader", "data": null},
		CMD_CREATE_MATERIAL: {"text": "Create Material", "data": null},
	}


func set_editor_port_in(callback: Callable) -> void:
	editor_port_in = callback


func _on_port_out(id: StringName, data: Variant) -> void:
	match id:
		CMD_ACCEPT_DATA:
			if data is Dictionary:
				accept_data(data)
		CMD_SET_SAVE_MODE:
			set_save_mode(int(data))
		CMD_CREATE_SHADER:
			set_save_mode(SaveMode.SHADER)
			if editor_port_in.is_valid():
				editor_port_in.call(&"cmd/request_material_data", null)
		CMD_CREATE_MATERIAL:
			set_save_mode(SaveMode.MATERIAL)
			if editor_port_in.is_valid():
				editor_port_in.call(&"cmd/request_material_data", null)
		SETTING_TEXTURE_BASE_DIR:
			set_texture_base_dir(str(data))
		_:
			pass


func accept_data(data: Dictionary) -> void:
	Pipeline_inst.data_transfer(data)


func set_save_mode(mode: int) -> void:
	save_mode = mode


func set_texture_base_dir(path: String) -> void:
	var cleaned := path.strip_edges()

	if cleaned.is_empty():
		cleaned = "res://GSL_Textures"
	
	if not cleaned.begins_with("res://"):
		cleaned = "res://" + cleaned.trim_prefix("res://")
	
	if cleaned.ends_with("/"):
		cleaned = cleaned.left(cleaned.length() - 1)
	
	texture_base_dir = cleaned
	ProjectSettings.set_setting("gsl/texture_base_dir", texture_base_dir)
	ProjectSettings.save()
	logger.log_debug("Texture base dir in ProjectSettings: " + ProjectSettings.get_setting("gsl/texture_base_dir"))
	
	if saver_ui != null and is_instance_valid(saver_ui):
		saver_ui.set_texture_base_dir(texture_base_dir)


func _on_builder_ready(builder: ShaderBuilder) -> void:
	if saver_ui == null or not is_instance_valid(saver_ui):
		logger.log_warning("SaverUI is not attached; cannot open save dialog")
		save_mode = SaveMode.NONE
		return

	match save_mode:
		SaveMode.SHADER:
			saver_ui.save_shader_dialog(builder)
		SaveMode.MATERIAL:
			saver_ui.save_material_dialog(builder)
		_:
			logger.log_warning("Unknown save mode: " + str(save_mode))
	
	save_mode = SaveMode.NONE


func connect_signals() -> void:
	if Pipeline_inst != null and Pipeline_inst.has_signal(SIGNAL_BUILDER_READY):
		SignalUtils.object_signal_connect_safe(Pipeline_inst, SIGNAL_BUILDER_READY, Callable(self, "_on_builder_ready"))


func disconnect_signals() -> void:
	if Pipeline_inst != null and Pipeline_inst.has_signal(SIGNAL_BUILDER_READY):
		SignalUtils.object_signal_disconnect_safe(Pipeline_inst, SIGNAL_BUILDER_READY, Callable(self, "_on_builder_ready"))


func shutdown() -> void:
	disconnect_signals()
	saver_ui = null

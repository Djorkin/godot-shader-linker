@tool
extends ShellModule
class_name CoreShell

var logger: GslLogger = GslLogger.get_logger()

#region create_pipeline
# Временно: пайплайн создаётся вручную.
# В будущем здесь будет фабрика пайплайнов,
# чтобы поддерживать несколько бэкендов одновременно.
var shader_pipeline := ShaderPipeline.new()
#endregion


var texture_base_dir: String = "res://GSL_Textures"
var saver: ShaderSaver = null



func connect_module() -> void:
	set_module_name(&"core")
	logger.debug_logging = bool(ProjectSettings.get_setting("gsl/debug_logging", false))
	request_setting(ModuleSetting.setting_toggle(&"debug_logging", "Debug Logging", logger.debug_logging))
	texture_base_dir = str(ProjectSettings.get_setting("gsl/texture_base_dir", texture_base_dir))
	
	saver = ShaderSaver.new()
	saver.set_tex_path(texture_base_dir)
	var saver_ui = SaverUI.new(saver)
	
	shader_pipeline.builder_ready.connect(Callable(saver_ui, "save_dialog"))
	
	request_ui(ModuleUI.new(saver_ui, EditorSlots.Slot.MAIN))
	
	request_button(ModuleButton.button(&"create_shader", "Create Shader"))
	request_button(ModuleButton.button(&"create_material", "Create Material"))
	request_setting(ModuleSetting.setting_path(&"texture_base_dir", "Texture Base Dir", texture_base_dir))


func receive_event(event: ModuleEvent) -> void:
	match event.id:
		&"create_shader":
			saver.set_save_mode(ShaderSaver.SaveMode.SHADER)
			module_hub.dispatch_command(ModuleCommand.new(&"request_material_data", null, module_id, &"transport"))
		
		&"create_material":
			saver.set_save_mode(ShaderSaver.SaveMode.MATERIAL)
			module_hub.dispatch_command(ModuleCommand.new(&"request_material_data", null, module_id, &"transport"))
		
		&"texture_base_dir":
			texture_base_dir = validate_path(str(event.data))
			if saver != null:
				saver.set_tex_path(texture_base_dir)
			save_path(texture_base_dir)
		
		&"material_data_received":
			if event.data is Dictionary:
				shader_pipeline.data_transfer(event.data)
		
		&"debug_logging":
			set_debug_logging(bool(event.data))


func set_debug_logging(enabled: bool) -> void:
	logger.debug_logging = enabled
	ProjectSettings.set_setting("gsl/debug_logging", enabled)
	ProjectSettings.save()


func validate_path(path: String) -> String:
	var cleaned := path.strip_edges()
	
	if cleaned.is_empty():
		cleaned = "res://GSL_Textures"
	
	if not cleaned.begins_with("res://"):
		cleaned = "res://" + cleaned.trim_prefix("res://")
	
	if cleaned.ends_with("/"):
		cleaned = cleaned.left(cleaned.length() - 1)
	
	return cleaned


func save_path(path: String) -> void:
	ProjectSettings.set_setting("gsl/texture_base_dir", path)
	ProjectSettings.save()
	logger.log_debug("Texture base dir in ProjectSettings: " + ProjectSettings.get_setting("gsl/texture_base_dir"))

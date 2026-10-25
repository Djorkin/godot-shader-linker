@tool
extends ShellModule
class_name CoreShell

var logger: GSLLogger = GSLLogger.get_logger()

var shader_pipeline := ShadingPipeline.new()

var texture_base_dir: String = "res://GSL_Textures"
var saver: ShaderSaver = null



func connect_module() -> void:
	set_module_name(&"core")
	logger.debug_logging = bool(ProjectSettings.get_setting("gsl/debug_logging", false))
	request_setting(ModuleSetting.setting_toggle(&"debug_logging", "Debug Logging", logger.debug_logging))
	
	#region R-dump
	logger.dump_enabled = bool(ProjectSettings.get_setting("gsl/dump_enabled", false))
	request_setting(ModuleSetting.setting_toggle(&"dump_enabled", "Dump Log", logger.dump_enabled))
	
	logger.dump_file.set_dir(str(ProjectSettings.get_setting("gsl/dump_dir_path", logger.dump_file.dir_path)))
	request_setting(ModuleSetting.setting_path(&"dump_dir_path", "Dump Dir", logger.dump_file.dir_path))
	#endregion
	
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
		
		#region R-dump
		&"dump_enabled":
			set_dump_enabled(bool(event.data))
		
		&"dump_dir_path":
			set_dump_dir_path(str(event.data))
		#endregion


func set_debug_logging(enabled: bool) -> void:
	logger.debug_logging = enabled
	ProjectSettings.set_setting("gsl/debug_logging", enabled)
	ProjectSettings.save()


#region R-dump

func set_dump_enabled(enabled: bool) -> void:
	logger.dump_enabled = enabled
	ProjectSettings.set_setting("gsl/dump_enabled", enabled)
	ProjectSettings.save()


func set_dump_dir_path(path: String) -> void:
	var cleaned := path.strip_edges()
	
	if not (cleaned.begins_with("user://") or cleaned.begins_with("res://")):
		logger.log_warning("Dump dir must start with user:// or res:// (got: %s). Keeping: %s" % [cleaned, logger.dump_file.dir_path])
		return
	
	logger.dump_file.set_dir(cleaned)
	ProjectSettings.set_setting("gsl/dump_dir_path", logger.dump_file.dir_path)
	ProjectSettings.save()
	logger.log_success("Dump dir: " + logger.dump_file.dir_path)

#endregion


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

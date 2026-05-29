@tool
extends ShellModule
class_name TransportShell


var Importer_inst: Importer = Importer.new()
var wrapper: ServerWrapper = null


func connect_module() -> void:
	set_module_name(&"transport")
	if Importer_inst != null:
		Importer_inst.set_json_dir_path(str(ProjectSettings.get_setting("gsl/json_dir_path", Importer_inst.json_dir_path)))
		Importer_inst.set_json_debug_enabled(bool(ProjectSettings.get_setting("gsl/json_debug_enabled", Importer_inst.json_debug_enabled)))
	
	wrapper = ServerWrapper.new()
	wrapper.raw_material_data_received.connect(_on_raw_material_data_received)
	
	request_ui(ModuleUI.new(wrapper, EditorSlots.Slot.MAIN))
	request_setting(ModuleSetting.setting_toggle(&"json_debug_enabled", "JSON Debug", Importer_inst.json_debug_enabled))
	request_setting(ModuleSetting.setting_path(&"json_dir_path", "JSON Dir", Importer_inst.json_dir_path))


func receive_command(command: ModuleCommand) -> void:
	match command.id:
		&"request_material_data":
			if wrapper != null:
				wrapper.call("request_material_data")


func receive_event(event: ModuleEvent) -> void:
	match event.id:
		&"json_dir_path":
			set_json_dir_path(str(event.data))
		&"json_debug_enabled":
			set_json_debug_enabled(bool(event.data))


func _on_raw_material_data_received(data: Dictionary) -> void:
	var cleaned_data := Importer_inst.data_transfer(data)
	module_hub.dispatch_event(ModuleEvent.new(&"material_data_received", cleaned_data, module_id, &"core"))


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

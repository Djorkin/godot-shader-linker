@tool
extends ShellModule
class_name TransportShell


var Importer_inst: Importer = Importer.new()
var wrapper: ServerWrapper = null


func connect_module() -> void:
	set_module_name(&"transport")
	
	wrapper = ServerWrapper.new()
	wrapper.raw_material_data_received.connect(_on_raw_material_data_received)
	
	request_ui(ModuleUI.new(wrapper, EditorSlots.Slot.MAIN))


func receive_command(command: ModuleCommand) -> void:
	match command.id:
		&"request_material_data":
			if wrapper != null:
				wrapper.call("request_material_data")


func _on_raw_material_data_received(data: Dictionary) -> void:
	var cleaned_data := Importer_inst.data_transfer(data)
	module_hub.dispatch_event(ModuleEvent.new(&"material_data_received", cleaned_data, module_id, &"core"))

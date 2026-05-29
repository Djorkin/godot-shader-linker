@tool
extends RefCounted
class_name ModuleHub

var editor: GSLEditor
var modules: Array[ShellModule] = []

var button_owners: Dictionary[StringName, ShellModule] = {}
var setting_owners: Dictionary[StringName, ShellModule] = {}
var modules_by_id: Dictionary[StringName, ShellModule] = {}

func register_editor(_editor: GSLEditor):
	editor = _editor
	if not editor.button_slot.action_requested.is_connected(_on_action_requested):
		editor.button_slot.action_requested.connect(_on_action_requested)
	if not editor.settings_slot.setting_changed.is_connected(_on_setting_changed):
		editor.settings_slot.setting_changed.connect(_on_setting_changed)


func _on_action_requested(id: StringName) -> void:
	dispatch_action(id)

func _on_setting_changed(id: StringName, value: Variant) -> void:
	dispatch_setting(id, value)


func register_module(module: ShellModule) -> void:
	if modules.has(module):
		return
	
	modules.append(module)
	
	if not module.module_id.is_empty():
		modules_by_id[module.module_id] = module


func unregister_module(module: ShellModule) -> void:
	if modules.has(module):
		modules.erase(module)
	
	for action_id in button_owners.keys():
		if button_owners[action_id] == module:
			button_owners.erase(action_id)
	
	for setting_id in setting_owners.keys():
		if setting_owners[setting_id] == module:
			setting_owners.erase(setting_id)
	
	for module_id in modules_by_id.keys():
		if modules_by_id[module_id] == module:
			modules_by_id.erase(module_id)


func register_button_owner(id: StringName, module: ShellModule) -> void:
	if id.is_empty():
		return
	button_owners[id] = module


func register_setting_owner(id: StringName, module: ShellModule) -> void:
	if id.is_empty():
		return
	setting_owners[id] = module


func dispatch_action(id: StringName) -> void:
	dispatch_event(ModuleEvent.new(id))


func dispatch_setting(id: StringName, value: Variant) -> void:
	dispatch_event(ModuleEvent.new(id, value))


func dispatch_command(cmd: ModuleCommand):
	if cmd == null:
		return
	if cmd.target.is_empty():
		return
	if not modules_by_id.has(cmd.target):
		return
	
	var module: ShellModule = modules_by_id[cmd.target]
	
	module.receive_command(cmd)


func dispatch_event(event: ModuleEvent) -> void:
	if event == null:
		return
	
	if not event.target.is_empty():
		if not modules_by_id.has(event.target):
			return
	
		var target_module: ShellModule = modules_by_id[event.target]
		if target_module == null:
			return
	
		target_module.receive_event(event)
		return
	
	if button_owners.has(event.id):
		var button_module: ShellModule = button_owners[event.id]
		if button_module != null:
			button_module.receive_event(event)
		return
	
	if setting_owners.has(event.id):
		var setting_module: ShellModule = setting_owners[event.id]
		if setting_module != null:
			setting_module.receive_event(event)
		return


func shutdown() -> void:
	editor = null
	modules.clear()
	button_owners.clear()
	setting_owners.clear()
	modules_by_id.clear()

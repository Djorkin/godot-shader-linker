@tool
extends Control
class_name GSLEditor

var logger: GSLLogger = GSLLogger.get_logger()
var modules: Array[ShellModule] = []
var hub: ModuleHub = ModuleHub.new()
var editor_slots: EditorSlots = null
var logger_ui: Control = null

@onready var tab_bar_slot: TabContainer = %TabBar
@onready var main_slot: Control = %MainVboxContainer
@onready var button_slot: ButtonSlot = %Button_Vbox_Slot
@onready var settings_slot: SettingsSlot = %Settings_Slot


func _ready() -> void:
	editor_slots = EditorSlots.new(tab_bar_slot, main_slot, settings_slot, button_slot)
	hub.register_editor(self)
	attach_logger_ui()


func attach(module: ShellModule):
	module.set_hub(hub)
	module.ensure_module_connect()
	attach_module_ui(module)
	modules.append(module)


func attach_module_ui(module: ShellModule):
	hub.register_module(module)
	for ui in module.get_uis():
		connect_ui_to_editor(ui)
	for button in module.get_requested_buttons():
		build_button_to_editor(button)
		hub.register_button_owner(button.id, module)
	for setting in module.get_requested_settings():
		build_setting_to_editor(setting)
		hub.register_setting_owner(setting.id, module)


func connect_ui_to_editor(ui: ModuleUI):
	editor_slots.get_editor_slot(ui.slot).add_child(ui.ui)

func build_button_to_editor(button: ModuleButton):
	editor_slots.button_slot.register_button(button.id, button.text)


func build_setting_to_editor(setting: ModuleSetting):
	match setting.type:
		ModuleSetting.Type.PATH:
			editor_slots.settings_slot.register_path(setting.id, setting.label, setting.placeholder, setting.initial_state)
		ModuleSetting.Type.TOGGLE:
			editor_slots.settings_slot.register_toggle(setting.id, setting.label, setting.initial_state)
		_:
			logger.log_error("Unknown setting type")

func detach(module: ShellModule):
	if modules.has(module):
		module.disconnect_module()
		hub.unregister_module(module)
		modules.erase(module)

func shutdown() -> void:
	hub.shutdown()
	for module in modules:
		detach(module)


func attach_logger_ui() -> void:
	var scene := load_logger_scene()
	if scene == null:
		logger_ui = Control.new()
	else:
		logger_ui = scene.instantiate()
	
	main_slot.add_child(logger_ui)


func load_logger_scene() -> PackedScene:
	var rel := "res://addons/godot_shader_linker_(gsl)/main/frontend/logger/UI/M_Log.tscn"
	if ResourceLoader.exists(rel):
		return ResourceLoader.load(rel)
	push_error("Scene not found: " + rel)
	return null

#signal port_out(id: StringName, data: Variant)
#
#
#func port_in(id: StringName, data: Variant) -> void:
	#match id:
		## Модуль может попросить Editor прокинуть команду в общий порт
		## Например: CoreModule -> request_material_data в TransportModule
		## TODO: Пересмотреть решение 
		#_ when String(id).begins_with("cmd/"):
			#port_out.emit(id, data)
		#&"evt/material_data_received":
			#_on_transit_to_pipeline(data)
		#_:
			#pass
#
#
#var modules_by_id: Dictionary[String, Object] = {}
#var modules_ui: Dictionary[String, Control] = {}
#var modules_connections: Dictionary[String, Array] = {}
#var modules_actions: Dictionary[String, Array] = {}
#
#const SIGNAL_SETTING_CHANGED: StringName = &"setting_changed"
#
#const CMD_REQUEST_MATERIAL_DATA: StringName = &"cmd/request_material_data"
#const CMD_ACCEPT_DATA: StringName = &"cmd/accept_data"
#const CMD_SET_SAVE_MODE: StringName = &"cmd/set_save_mode"
#const CMD_BAKE_AABB: StringName = &"cmd/tools/bake_aabb"
#
#const SETTING_JSON_DIR_PATH: StringName = &"setting/json_dir_path"
#const SETTING_JSON_DEBUG_ENABLED: StringName = &"setting/json_debug_enabled"
#const SETTING_TEXTURE_BASE_DIR: StringName = &"setting/texture_base_dir"
#

#
#
#func _ready() -> void:
	#if settings_slot and settings_slot.has_signal(SIGNAL_SETTING_CHANGED):
		#if not settings_slot.is_connected(SIGNAL_SETTING_CHANGED, Callable(self, "_on_setting_changed")):
			#settings_slot.connect(SIGNAL_SETTING_CHANGED, Callable(self, "_on_setting_changed"))
	#
	#if button_vbox_slot and button_vbox_slot.has_signal(&"action_requested"):
		#if not button_vbox_slot.action_requested.is_connected(_on_action_requested):
			#button_vbox_slot.action_requested.connect(_on_action_requested)
#
#
#func attach_module(module: Object = null, id: String = "", editor_slot: Slot = Slot.NONE) -> void:
	#if not validate_module_attach(module, id):
		#return
	#
	#if not is_node_ready():
		#call_deferred("attach_module", module, id, editor_slot)
		#return
	#
	#var module_id := id.strip_edges()
	#
	#attach_module_ui(module, module_id, editor_slot)
	#attach_module_settings(module, module_id)
	#attach_module_actions(module, module_id)
	#
	#modules_by_id[module_id] = module
	#bind_module(module_id, module)
#
#
#func validate_module_attach(module: Object, id: String) -> bool:
	#if module == null:
		#return false
	#
	#var module_id := id.strip_edges()
	#if module_id.is_empty():
		#logger.log_error("attach_module: missing module id")
		#return false
	#
	#if modules_by_id.has(module_id):
		#logger.log_warning("attach_module(%s): already attached" % module_id)
		#return false
	#
	#return true
#
#
#func attach_module_ui(module: Object, module_id: String, slot_type: Slot) -> void:
	#if not module.has_method("get_ui"):
		#return
	#
	#var ui = module.call("get_ui")
	#if not (ui is Control):
		#logger.log_error("attach_module(%s): get_ui() must return Control" % module_id)
		#return
	#
	#var slot: Control = get_editor_slot(slot_type)
	#slot.add_child(ui)
	#modules_ui[module_id] = ui
#
#
#func attach_module_settings(module: Object, module_id: String) -> void:
	#if not module.has_method("get_settings"):
		#return
	#
	#var settings = module.call("get_settings")
	#if not (settings is Dictionary):
		#return
	#
	#for key in settings:
		#var setting = settings[key]
		#register_setting_ui(module_id, str(key), setting)
		#settings_slot.set_value(StringName(str(key)), setting.get("value", null))
#
#
#func attach_module_actions(module: Object, module_id: String) -> void:
	#if button_vbox_slot == null:
		#return
	#if not module.has_method("get_actions"):
		#return
	#
	#var actions = module.call("get_actions")
	#if not (actions is Dictionary):
		#return
	#
	#var ids: Array = []
	#for key in actions:
		#var action_var: Variant = actions[key]
		#if not (action_var is Dictionary):
			#continue
		#var action: Dictionary = action_var
		#if not action.has("text"):
			#continue
		#
		#var action_id: StringName = key if key is StringName else StringName(str(key))
		#var text := str(action.get("text", str(action_id)))
		#var data: Variant = action.get("data", null)
		#
		#button_vbox_slot.register_button(action_id, text, data)
		#ids.append(action_id)
	#
	#if not ids.is_empty():
		#modules_actions[module_id] = ids
#
#
#func register_setting_ui(module_id: String, key: String, setting: Dictionary) -> void:
	#if not setting.has("type") or not setting.has("label") or not setting.has("value"):
		#return
	#
	#var id: StringName = StringName(key)
	#
	#match setting["type"]:
		#"path":
			#settings_slot.register_path(id, setting["label"], "", str(setting["value"]))
		#"toggle":
			#settings_slot.register_toggle(id, setting["label"], bool(setting["value"]))
		#_:
			#logger.log_warning("attach_module(%s): unknown setting type: %s" % [module_id, setting["type"]])
#
#
#func bind_module(module_id: String, module: Object) -> void:
	#if module.has_method("set_editor_port_in"):
		#module.call("set_editor_port_in", Callable(self, "port_in"))
	#
	#if not module.has_method("_on_port_out"):
		#logger.log_error("attach_module(%s): module missing _on_port_out(id, data)" % module_id)
		#return
	#
	#SignalUtils.signal_connect_safe(port_out, Callable(module, "_on_port_out"))
	#modules_connections[module_id] = [{"type": "signal", "signal": port_out, "callable": Callable(module, "_on_port_out")}]
#
#
#func detach_module(id: String) -> void:
	#var module_id := id.strip_edges()
	#if module_id.is_empty():
		#return
	#
	#unbind_module(module_id)
	#detach_module_actions(module_id)
	#
	#var module: Object = modules_by_id.get(module_id, null)
	#if module != null and is_instance_valid(module) and module.has_method("shutdown"):
		#module.call("shutdown")
	#
	#var ui: Control = modules_ui.get(module_id, null)
	#if ui != null and is_instance_valid(ui):
		#ui.queue_free()
	#
	#modules_ui.erase(module_id)
	#modules_by_id.erase(module_id)
#
#
#func detach_module_actions(module_id: String) -> void:
	#if button_vbox_slot == null:
		#return
	#if not modules_actions.has(module_id):
		#return
	#
	#var ids: Array = modules_actions.get(module_id, [])
	#for action_id in ids:
		#if action_id is StringName:
			#button_vbox_slot.remove_action(action_id)
		#else:
			#button_vbox_slot.remove_action(StringName(str(action_id)))
	#
	#modules_actions.erase(module_id)
#
#
#func unbind_module(module_id: String) -> void:
	#var connections: Array = modules_connections.get(module_id, [])
	#for connect in connections:
		#var dic: Dictionary = connect as Dictionary
		#var type: String = str(dic.get("type", ""))
		#match type:
			#"signal":
				#var _signal: Signal = dic.get("signal")
				#var callback: Callable = dic.get("callable")
				#SignalUtils.signal_disconnect_safe(_signal, callback)
			#"object_signal":
				#var obj: Object = dic.get("object", null)
				#if obj != null and is_instance_valid(obj):
					#var sig_name: StringName = dic.get("signal")
					#var callback: Callable = dic.get("callable")
					#SignalUtils.object_signal_disconnect_safe(obj, sig_name, callback)
			#_:
				#logger.log_error("Unknown connection type: " + type)
				#continue
	#
	#modules_connections.erase(module_id)
#
#
#
#
#func _on_action_requested(id: StringName, data: Variant) -> void:
	#match id:
		#CMD_BAKE_AABB:
			#port_out.emit(id, get_tree().get_edited_scene_root())
		#_:
			#port_out.emit(id, data)
#
#
#func _on_setting_changed(id: StringName, value: Variant) -> void:
	## Editor только транслирует изменение наружу. Сохранение в ProjectSettings делает модуль
	#port_out.emit(id, value)


#func _on_transit_to_pipeline(data: Dictionary) -> void:
#	port_out.emit(CMD_ACCEPT_DATA, data)

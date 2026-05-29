@tool
@abstract
class_name ShellModule
extends RefCounted


var module_id: StringName = &""
var requested_uis: Array[ModuleUI] = []
var requested_buttons: Array[ModuleButton] = []
var requested_settings: Array[ModuleSetting] = []

var module_hub: ModuleHub = null # Объект связи
var _is_connect_done := false # Страховка от накопительного эффекта состояний 


func set_module_name(name: StringName) -> void:
	module_id = name

func ensure_module_connect() -> void:
	if not _is_connect_done:
		connect_module()
		_is_connect_done = true


@abstract
func connect_module() -> void # Функция внутри которой должны реализованы запросы для сопряжения с editor

# Инъекция из editor'а
func set_hub(_hub: ModuleHub) -> void:
	if module_hub:
		return
	module_hub = _hub


#region geters
func get_uis() -> Array[ModuleUI]:
	return requested_uis

func get_requested_buttons() -> Array[ModuleButton]:
	return requested_buttons

func get_requested_settings() -> Array[ModuleSetting]:
	return requested_settings
#endregion


#region requests
func request_ui(ui: ModuleUI) -> void:
	requested_uis.append(ui)

func request_button(button: ModuleButton) -> void:
	requested_buttons.append(button)

func request_setting(setting: ModuleSetting) -> void:
	requested_settings.append(setting)
#endregion


#region receive
func receive_event(event: ModuleEvent) -> void:
	pass

func receive_command(command: ModuleCommand) -> void:
	pass
#endregion


func disconnect_module():
	requested_uis.clear()
	requested_buttons.clear()
	requested_settings.clear()
	_is_connect_done = false

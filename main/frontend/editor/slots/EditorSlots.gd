@tool
extends Control
class_name EditorSlots

enum Slot {NONE, TAB_BAR, MAIN, SETTINGS, BUTTON}

var tab_bar_slot: TabContainer
var main_slot: Control
var button_slot: ButtonSlot
var settings_slot: SettingsSlot 


func _init(tabs: TabContainer, main: Control, settings: SettingsSlot, buttons: ButtonSlot) -> void:
	tab_bar_slot = tabs
	main_slot = main
	settings_slot = settings
	button_slot = buttons


func get_editor_slot(slot: Slot) -> Control:
	match slot:
		Slot.TAB_BAR:
			return tab_bar_slot
		Slot.MAIN:
			return main_slot
		Slot.SETTINGS:
			return settings_slot
		Slot.BUTTON:
			return button_slot
		Slot.NONE:
			return self
		_:
			return self

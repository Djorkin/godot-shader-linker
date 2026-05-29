@tool 
extends RefCounted
class_name ModuleUI

var ui: Control
var slot: EditorSlots.Slot

func _init(_ui: Control, _slot: EditorSlots.Slot = EditorSlots.Slot.NONE) -> void:
	ui = _ui
	slot = _slot

@tool
extends RefCounted
class_name ModuleButton


var id: StringName
var text: String


func _init(_id: StringName, _text: String) -> void:
	id = _id
	text = _text


static func button(id: StringName, text: String) -> ModuleButton:
	return ModuleButton.new(id, text)

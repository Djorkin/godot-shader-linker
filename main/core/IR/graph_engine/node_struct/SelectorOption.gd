@tool
extends RefCounted
class_name SelectorOption

var value: int
var label: String
var node_script: GDScript


func _init(option_value: int, option_label: String, option_script: GDScript) -> void:
	value = option_value
	label = option_label
	node_script = option_script

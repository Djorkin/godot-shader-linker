@tool
extends GSLOperation
class_name OpCall


var function_name: String
var args: Array = []


func _init(_name: String, _args) -> void:
	function_name = _name
	if _args is Array:
		args = _args
	if _args is not Array:
		args = [_args]

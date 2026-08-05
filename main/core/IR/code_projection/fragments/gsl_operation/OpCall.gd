@tool
extends GSLOperation
class_name OpCall


var function_name: String
var args: Array[ModuleFragment] = []


func _init(_name: String) -> void:
	function_name = _name


func bind_args(_args) -> OpCall:
	if _args is Array:
		for item in _args:
			if item is ModuleFragment:
				args.append(item)
			else:
				push_error("OpCall.bind_args: expected ModuleFragment")
		return self
	
	if _args is ModuleFragment:
		args = [_args]
		return self
	
	push_error("OpCall.bind_args: bad arg type")
	return self

func get_children() -> Array[ModuleFragment]:
	return args

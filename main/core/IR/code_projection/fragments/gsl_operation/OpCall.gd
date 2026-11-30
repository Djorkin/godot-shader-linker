@tool
extends GSLOperation
class_name OpCall


var function_name: String
var args: Array[GSLFragment] = []


func _init(_def_name: String = "", _args: Array[GSLFragment] = []) -> void:
	function_name = _def_name
	args = _args


func get_children() -> Array[GSLFragment]:
	return args


func convert_into_evaluation() -> String:
	var arg_strings: Array[String] = []
	
	for arg in get_children():
		arg_strings.append(arg.convert_into_evaluation())
	
	var args_str := String(", ").join(arg_strings)
	return "%s(%s)" % [function_name, args_str]


func get_dependencies() -> Array[GSLFragment]:
	return get_children()


func with_children(children: Array[GSLFragment]) -> GSLOperation:
	return copy_identity_to(OpCall.new(function_name, children))

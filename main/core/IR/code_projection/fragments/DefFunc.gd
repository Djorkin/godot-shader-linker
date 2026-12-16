@tool 
extends GSLDefinition
class_name DefFunc



var args: Array[GSLFragment]
var body: Array[GSLFragment]


func _init(_name: String = "", _args: Array[GSLFragment] = [], _body: Array[GSLFragment] = []) -> void:
	name = _name
	args = _args
	body = _body


func get_children() -> Array[GSLFragment]:
	var result: Array[GSLFragment] = args.duplicate()
	result.append_array(body)
	
	return result


func with_children(children: Array[GSLFragment]) -> GSLDefinition:
	return copy_identity_to(DefFunc.new(name, children.slice(0, args.size()), children.slice(args.size())))

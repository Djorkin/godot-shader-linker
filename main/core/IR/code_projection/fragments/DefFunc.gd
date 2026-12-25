@tool 
extends GSLDefinition
class_name DefFunc

var args: Array[GSLFragment]
var body: GSLEvaluation


func _init(_name: String = "", _args: Array[GSLFragment] = [], _body: GSLEvaluation = null) -> void:
	name = _name
	args = _args
	body = _body if _body != null else GSLEvaluation.new([])


func get_children() -> Array[GSLFragment]:
	var result: Array[GSLFragment] = args.duplicate()
	result.append(body)
	
	return result


func with_children(children: Array[GSLFragment]) -> GSLDefinition:
	return copy_identity_to(DefFunc.new(name, children.slice(0, args.size()), children.back()))

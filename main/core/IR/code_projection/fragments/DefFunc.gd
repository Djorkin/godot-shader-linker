@tool 
extends GSLDefinition
class_name DefFunc

var args: Array[GSLFragment]
var body: GSLEvaluation


func _init(_name: String = "", _args: Array[GSLFragment] = [], _body: GSLEvaluation = null) -> void:
	name = _name
	args = _args
	body = _body if _body != null else GSLEvaluation.new([])


func convert_into_evaluation(_operands: PackedStringArray) -> String:
	return get_name()


func get_children() -> Array[GSLFragment]:
	var result: Array[GSLFragment] = args.duplicate()
	result.append(body)
	
	return result

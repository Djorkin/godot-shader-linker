@tool
extends GSLFragment
class_name RefCall


var target: GSLFragment
var args: Array[GSLFragment]


func _init(_target: GSLFragment, _args: Array[GSLFragment] = []) -> void:
	target = _target
	args = _args


func get_operands() -> Array[GSLFragment]:
	var children: Array[GSLFragment] = [target]
	children.append_array(args)
	return children


func convert_into_evaluation(operands: PackedStringArray) -> String:
	return "%s(%s)" % [operands[0], ", ".join(operands.slice(1))]

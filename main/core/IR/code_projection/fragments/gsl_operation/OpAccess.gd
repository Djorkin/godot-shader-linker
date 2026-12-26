@tool
extends GSLOperation
class_name OpAccess

var operand: GSLFragment
var member: StringName


func _init(_operand: GSLFragment, _member: StringName) -> void:
	operand = _operand
	member = _member


func get_operands() -> Array[GSLFragment]:
	return [operand]


func convert_into_evaluation(operands: PackedStringArray) -> String:
	return "(%s).%s" % [operands[0], member]

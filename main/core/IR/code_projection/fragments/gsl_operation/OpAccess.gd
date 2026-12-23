@tool
extends GSLOperation
class_name OpAccess

var operand: GSLFragment
var member: StringName


func _init(_operand: GSLFragment, _member: StringName) -> void:
	operand = _operand
	member = _member


func get_children() -> Array[GSLFragment]:
	return [operand]


func get_dependencies() -> Array[GSLFragment]:
	return get_children()


func with_children(children: Array[GSLFragment]) -> GSLOperation:
	return copy_identity_to(OpAccess.new(children[0], member))


func convert_into_evaluation() -> String:
	return "(%s).%s" % [operand.convert_into_evaluation(), member]

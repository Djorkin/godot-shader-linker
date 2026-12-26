@tool
extends GSLOperation
class_name OpReturn

var value: GSLFragment


func _init(_value: GSLFragment) -> void:
	value = _value


func get_operands() -> Array[GSLFragment]:
	return [value]


func convert_into_evaluation(operands: PackedStringArray) -> String:
	return "return %s" % operands[0]

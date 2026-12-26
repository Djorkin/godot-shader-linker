@tool
extends GSLFragment
class_name GSLTxtIn

var value: String


func _init(_value: String) -> void:
	value = _value


func convert_into_evaluation(_operands: PackedStringArray) -> String:
	return value

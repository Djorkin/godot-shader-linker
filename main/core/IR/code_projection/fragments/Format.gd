@tool
extends GSLFragment
class_name GSLFormat

var value: String


func _init(_value: String) -> void:
	value = _value


func convert_into_evaluation() -> String:
	return value

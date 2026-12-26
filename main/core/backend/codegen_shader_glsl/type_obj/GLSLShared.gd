@tool
class_name GLSLShared
extends GSLFragment

var variable: GLSLSharedVar
var initialization: GSLEvaluation


func _init(_variable: GLSLSharedVar, _initialization: GSLEvaluation) -> void:
	variable = _variable
	initialization = _initialization


func get_children() -> Array[GSLFragment]:
	return [variable, initialization]


func convert_into_evaluation(_operands: PackedStringArray) -> String:
	return variable.get_code_name()

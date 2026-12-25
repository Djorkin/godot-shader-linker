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


func with_children(children: Array[GSLFragment]) -> GSLFragment:
	return copy_identity_to(GLSLShared.new(children[0], children[1]))


func convert_into_evaluation() -> String:
	return variable.get_code_name()

@tool
extends GSLDefinition
class_name GLSLSharedVarRequest

var s_var: int = -1
var shared_var: GLSLSharedVar



func _init(_s_var: int = -1, _shared_var: GLSLSharedVar = null) -> void:
	s_var = _s_var
	shared_var = _shared_var


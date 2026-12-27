@tool
extends GSLDirective
class_name GLSLDefine


var name: String


func _init(_name: String) -> void:
	name = _name


func convert_into_declaration() -> String:
	return "#define %s" % name
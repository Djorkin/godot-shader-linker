@tool
extends GSLDirective
class_name GLSLDefine


var name: String


func _init(_name: String) -> void:
	super()
	name = _name


func convert_into_declaration() -> String:
	return "#define %s" % name
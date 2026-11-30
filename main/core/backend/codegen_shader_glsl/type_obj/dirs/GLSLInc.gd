@tool
extends GSLDirective
class_name GLSLInc


var value: String


func _init(_path: String) -> void:
	value = _path


func convert_into_declaration() -> String:
	return "#include \"%s\"" % value

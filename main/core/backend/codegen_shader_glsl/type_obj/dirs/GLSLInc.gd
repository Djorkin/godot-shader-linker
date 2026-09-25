@tool
extends GSLDirective
class_name GLSLInc


var value: String


func _init(_path: String) -> void:
	super()
	value = ProjectSettings.globalize_path(_path).to_lower()


func convert_into_declaration() -> String:
	return "#include \"%s\"" % value

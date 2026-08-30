@tool
extends GSLDirective
class_name GLSLInc


var value: String


func _init(_path: String) -> void:
	value = ProjectSettings.globalize_path(_path).to_lower()



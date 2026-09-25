@tool
extends GSLDirective
class_name GLSLRenderMode


var modes: Array[String]

func _init(_mode: String) -> void:
	super()
	modes = [_mode]


func convert_into_declaration() -> String:
	return "render_mode %s" % ", ".join(modes)
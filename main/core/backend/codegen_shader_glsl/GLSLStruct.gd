@tool
extends CodeStruct
class_name GLSLStruct


var includes: Array[String] = []
var uniforms: Array[String] = []
var fragment_func: Array[String] = []


func _init() -> void:
    set_section(IncBlock, includes)
    set_section(UniformBlock, uniforms)
    set_section(FragmentBlock, fragment_func)


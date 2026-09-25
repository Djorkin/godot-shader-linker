@tool
extends RefCounted
class_name GLSLStruct


var includes: Array[String] = []
var uniforms: Array[String] = []
var fragment_func: Array[String] = []

var section_by_block := {
    IncBlock: includes,
    UniformBlock: uniforms,
    FragmentBlock: fragment_func
}

func get_code() -> Array[String]:
    var code := []
    for sec in section_by_block.values():
        code.append_array(sec)
    return code

@tool
@abstract
class_name GLSLModule
extends GSLModule


func inc_(inc: String) -> void:
	var inc_struct = GLSLInc.new(inc)
	inc_struct.stage = GLSLStruct.SECTION.INCLUDES
	fragments.append(inc_struct)


func gen_(gen_func: OpFunc) -> void:
	gen_func.stage = GLSLStruct.SECTION.GEN
	fragments.append(gen_func)


func fragment_(fragment: ModuleFragment) -> void:
	fragment.stage = GLSLStruct.SECTION.FRAGMENT
	fragments.append(fragment)


func vertex_(fragment: ModuleFragment) -> void: 
	fragment.stage = GLSLStruct.SECTION.VERTEX
	fragments.append(fragment)


func uniform_(type, name, default_value) -> GLSLUniform:
	var uniform := GLSLUniform.new(type, name, default_value)
	uniform.stage = GLSLStruct.SECTION.UNIFORMS
	return uniform

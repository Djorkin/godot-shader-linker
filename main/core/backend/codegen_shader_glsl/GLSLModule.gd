@tool
@abstract
class_name GLSLModule
extends GSLModule



func uniform_(type, name, default_value) -> GLSLUniform:
	var uniform := GLSLUniform.new(type, name, default_value)
	return uniform


func inc_(inc: String) -> void:
	var inc_struct = GLSLInc.new(inc)
	inc_struct.stage = GLSLStruct.STAGE.INCLUDES
	fragments.append(inc_struct)


func gen_(gen_func: OpFunc) -> void:
	gen_func.stage = GLSLStruct.STAGE.GEN
	fragments.append(gen_func)


func fragment_(fragment: ModuleFragment) -> void:
	fragment.stage = GLSLStruct.STAGE.FRAGMENT
	fragments.append(fragment)


func vertex_(fragment: ModuleFragment) -> void: 
	fragment.stage = GLSLStruct.STAGE.VERTEX
	fragments.append(fragment)

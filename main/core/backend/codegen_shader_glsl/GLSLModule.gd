@tool
@abstract
class_name GLSLModule
extends GSLModule



func uniform_(type, name, default_value) -> GLSLUniform:
	var uniform := GLSLUniform.new(type, name, default_value)
	return uniform


func inc_(inc: String) -> void:
	var inc_struct = GLSLInc.new(registry.get_include(inc))
	fragments.append(inc_struct)


func func_(out_type: String, name: String, args: Array[GSLFragment] = [], body: Array[GSLFragment] = []) -> OpFunc:
	var func_op := GLSLFunc.new(out_type, name, args, body)
	return func_op


func gen_(gen_func: GLSLFunc) -> void:
	fragments.append(gen_func)


func fragment_(fragment: GSLFragment) -> void:
	fragments.append(fragment)


func vertex_(fragment: GSLFragment) -> void: 
	fragments.append(fragment)

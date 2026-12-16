@tool
@abstract
class_name GLSLModule
extends GSLModule


var fragment_func: GLSLFunc = GLSLFunc.new(GSLDefinition.Type.VOID, "fragment", [], [])
var vertex_func: GLSLFunc = GLSLFunc.new(GSLDefinition.Type.VOID, "vertex", [], [])

func uniform_(type, name, default_value) -> GLSLUniform:
	return GLSLUniform.new(type, name, default_value)


func inc_(inc: String) -> GLSLInc:
	return GLSLInc.new(registry.get_include(inc))


func render_mode_(...mods: Array) -> GLSLRenderMode:
	var check_mods: Array[GLSLRenderMode.Mode] = []
	check_mods.assign(mods)
	
	return GLSLRenderMode.new(check_mods)


func func_(return_type: GSLDefinition.Type, name: String, args: Array[GSLFragment] = [], body: Array[GSLFragment] = []) -> GLSLFunc:
	return GLSLFunc.new(return_type, name, args, body)


func glsl_fragment_(op: GSLOperation) -> void:
	fragment_func.body.append(op)


func glsl_vertex_(op: GSLOperation) -> void: 
	vertex_func.body.append(op)

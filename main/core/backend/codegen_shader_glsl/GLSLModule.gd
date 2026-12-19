@tool
@abstract
class_name GLSLModule
extends GSLModule


func uniform_(type, name, default_value) -> GLSLUniform:
	return GLSLUniform.new(type, name, default_value)


func inc_(inc: String) -> GLSLInc:
	return GLSLInc.new(inc)


func render_mode_(...mods: Array) -> GLSLRenderMode:
	var check_mods: Array[GLSLRenderMode.Mode] = []
	check_mods.assign(mods)
	
	return GLSLRenderMode.new(check_mods)


func func_(return_type: GSLDefinition.Type, name: String, args: Array[GSLFragment] = [], body: Array[GSLFragment] = []) -> GLSLFunc:
	return GLSLFunc.new(return_type, name, args, body)


func glsl_vertex_(...ops: Array) -> GLSLFunc:
	var body: Array[GSLFragment] = []
	body.assign(ops)
	
	return func_(GSLDefinition.Type.VOID, "vertex", [], body)


func glsl_fragment_(...ops: Array) -> GLSLFunc:
	var body: Array[GSLFragment] = []
	body.assign(ops)
	
	return func_(GSLDefinition.Type.VOID, "fragment", [], body)

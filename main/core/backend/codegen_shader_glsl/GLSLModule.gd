@tool
@abstract
class_name GLSLModule
extends GSLModule

const RenderMode = GLSLRenderMode.Mode


func uniform_(type, name, default_value) -> GLSLUniform:
	var uniform := GLSLUniform.new(type, name, default_value)
	return uniform


func inc_(inc: String) -> void:
	var inc_struct = GLSLInc.new(registry.get_include(inc))
	add_vertex(inc_struct)


func render_mode_(mode: GLSLRenderMode.Mode) -> void:
	add_vertex(GLSLRenderMode.new([mode]))


func func_(name: String, args: Array[GSLFragment] = [], body: Array[GSLFragment] = []) -> OpFunc:
	var func_op := GLSLFunc.new(GSLDefinition.Type.VOID, name, args, body)
	return func_op


func gen_(gen_func: GLSLFunc) -> void:
	eval_roots.append(gen_func)
	gen_func.recurse(add_vertex)


func glsl_fragment_(op: GSLOperation) -> void:
	eval_roots.append(op)
	op.recurse(add_vertex)


func glsl_vertex_(op: GSLOperation) -> void: 
	eval_roots.append(op)
	op.recurse(add_vertex)

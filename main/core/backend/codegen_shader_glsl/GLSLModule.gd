@tool
@abstract
class_name GLSLModule
extends GSLModule

const Type := GSLDefinition.Type


func setup_sources() -> void:
	for socket in node_interface.get_input_sockets():
		if socket.source == null and socket.value != null:
			socket.source = uniform_(socket.type, socket.name, socket.value)


func uniform_(type, name, default_value) -> GLSLUniform:
	return GLSLUniform.new(type, name, default_value)


func instance_uniform_(type: GSLDefinition.Type, name: StringName, index: int) -> GLSLInstanceUniform:
	return GLSLInstanceUniform.new(type, name, index)


func varying_(type, name) -> GLSLSharedVar:
	return GLSLSharedVar.new(type, name)


func shared_vertex_(variable: GLSLSharedVar, expression: GSLFragment, dependencies: GSLEvaluation = null) -> GLSLShared:
	return GLSLShared.new(variable, shared_(variable.get_code_name(),
		dependencies if dependencies != null else eval_(),
		glsl_vertex_(assign_(variable, expression))
	))


func shared_output_(key: StringName) -> GSLEvaluation:
	var socket := out_socket_(key)
	var shared := socket.source as GSLRef
	return on_output_(socket, shared.evaluation)


func fragment_output_(key: StringName, expression: GSLFragment) -> GSLEvaluation:
	return on_output_(key, glsl_fragment_(assign_(out_socket_(key), expression)))


func define_(name: String) -> GLSLDefine:
	return GLSLDefine.new(name)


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

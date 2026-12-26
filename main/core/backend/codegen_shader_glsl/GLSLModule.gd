@tool
@abstract
class_name GLSLModule
extends GSLModule

const Type := GSLDefinition.Type


func setup_sources() -> void:
	for socket in node_interface.get_input_sockets():
		if socket.source == null and socket.value != null:
			socket.source = uniform_(socket.type, socket.name, socket.value)


func uniform_(type: Type, name: StringName, default_value) -> GLSLUniform:
	return GLSLUniform.new(type, name, default_value)


func resource_uniform_(type: Type, name: StringName, source_path: String = "", source_object: Resource = null, wait_for_import: bool = true) -> GLSLResourceUniform:
	return GLSLResourceUniform.new(type, name, source_path, source_object, wait_for_import)


func instance_uniform_(type: GSLDefinition.Type, name: StringName, index: int) -> GLSLInstanceUniform:
	return GLSLInstanceUniform.new(type, name, index)


func varying_(type: Type, name: StringName) -> GLSLSharedVar:
	return GLSLSharedVar.new(type, name)


func shared_vertex_(variable: GLSLSharedVar, expression: GSLFragment, dependencies: GSLEvaluation = null) -> GLSLShared:
	return GLSLShared.new(variable, eval_(dependencies if dependencies != null else eval_(), glsl_vertex_(assign_(variable, expression))))


func shared_output_(key: StringName) -> GSLEvaluation:
	var socket := out_socket_(key)
	return on_output_([socket], socket.source)


func fragment_output_(key: StringName, expression: GSLFragment) -> GSLEvaluation:
	var socket := out_socket_(key)
	return on_output_([socket], glsl_fragment_(assign_(socket, expression)))


func define_(name: String) -> GLSLDefine:
	return GLSLDefine.new(name)


func inc_(inc: String) -> GLSLInc:
	return GLSLInc.new(inc)


func render_mode_(...mods: Array) -> GLSLRenderMode:
	var check_mods: Array[GLSLRenderMode.Mode] = []
	check_mods.assign(mods)
	
	return GLSLRenderMode.new(check_mods)


func func_(return_type: GSLDefinition.Type, name: String, args: Array[GSLFragment] = [], body: GSLEvaluation = null) -> GLSLFunc:
	return GLSLFunc.new(return_type, name, args, body)


func subgraph_func_(input: InputSocket) -> GLSLSubgraphFunc:
	return GLSLSubgraphFunc.new(input)


func glsl_vertex_(...ops: Array) -> GLSLFunc:
	return func_(Type.VOID, "vertex", [], GSLEvaluation.new(ops))


func glsl_fragment_(...ops: Array) -> GLSLFunc:
	return func_(Type.VOID, "fragment", [], GSLEvaluation.new(ops))

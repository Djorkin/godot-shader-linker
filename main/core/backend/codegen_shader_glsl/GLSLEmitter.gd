@tool
extends GSLEmitter
class_name GLSLEmitter

var recurser := OpRecurser.new()



func emit(shader_desc: ShaderDescription) -> GLSLProgram:
	var program := GLSLProgram.new()
	
	for entity in shader_desc.global:
		emit_program_entity(program, entity)
	
	for entity in shader_desc.gen_body:
		program.gen.append(emit_entity(entity))
	
	program.vertex.append(emit_entity(shader_desc.vertex_func))
	program.fragment.append(emit_entity(shader_desc.fragment_func))
	
	return program


func emit_entity(entity: NodeEntity) -> String:
	return recurser.reduce(entity,
		func(e: NodeEntity, children: Array):
			return emit_node(e, children)
	)


func emit_node(entity: NodeEntity, children: Array) -> String:
	if entity is RefSource:
		return emit_ref(entity)
	
	if entity is OpAssign:
		return convert_assign(children[0], children[1])
	
	if entity is OpCall:
		return convert_call(entity.function_name, children)
	
	if entity is OpFunc:
		var body: Array[String] = []
		var args: Array[String] = []
		for op in entity.body:
			body.append(emit_entity(op))
		
		for arg in entity.args:
			args.append(emit_entity(arg))
		
		return convert_func(entity.out_type, entity.name, args, body)
	
	return ""


func emit_program_entity(program: GLSLProgram, entity: NodeEntity) -> void:
	if entity is GLSLDefine:
		program.defines.append(glsl_define_def(entity))
		
	if entity is GLSLInc:
		program.includes.append(glsl_include_def(entity))
		
	if entity is GLSLRenderMode:
		program.render_modes.append(entity.name)
		
	if entity is GLSLUniform:
		program.uniforms.append(glsl_uniform_def(entity))
		
	if entity is GLSLSharedVar:
		program.globals.append(glsl_shared_varyings_def(entity))
		
	if entity is GLSLInstanceUniform:
		program.globals.append(glsl_instance_uniforms_def(entity))


func emit_ref(ref: RefSource) -> String:
	if ref is RefUniform:
		return get_uniform_name(ref.node, ref.name)
	
	if ref is RefSocket:
		return emit_socket_ref(ref)
	
	if ref.source != null:
		return emit_entity(ref.source)
	
	return ""


func emit_socket_ref(ref: RefSocket) -> String:
	if ref.direction == RefSocket.Direction.OUTPUT:
		return get_output_var_name(ref.node, str(ref.socket_index))
	
	if ref.source != null:
		return emit_entity(ref.source)
	
	return "null"


func convert_assign(rv: String, lv: String) -> String:
	return "%s = %s;" % [rv, lv]


func convert_call(name: String, args: Array[String]) -> String:
	return "%s(%s)" % [name, ", ".join(args)]


func convert_func(type: String, name: String, args: Array[String], body: Array[String]) -> String:
	return """
%s %s(%s) {
%s
}
""" % [
		type,
		name,
		", ".join(args),
		"\n".join(body)
	]


func glsl_uniform_def(uniform: GLSLUniform) -> String:
	var uniform_str = "uniform %s %s" % [uniform.get_type_name(), get_uniform_name(uniform.mark.node_id, uniform.name)]
	
	if uniform.hint != GLSLUniform.Hint.NONE:
		uniform_str += " : %s" % uniform.get_hint_string()
	
	var default_value_str := uniform.get_default_value_string()
	
	if default_value_str != "":
		uniform_str += " = %s" % default_value_str
	
	uniform_str += ";"
	
	return uniform_str


func glsl_define_def(def: GLSLDefine) -> String:
	return "#define %s" % def.name

func glsl_include_def(inc: GLSLInc) -> String:
	return '#include "%s"' % inc.path

func glsl_shared_varyings_def(_var: GLSLSharedVar) -> String:
	var type: String = SocketCompatibility.TYPE_TO_GLSL.get(_var.type, "") 
	var name: String = _var.glsl_name
	return ("varying %s %s;" % [type, name])


func glsl_instance_uniforms_def(uniform: GLSLInstanceUniform) -> String:
	var type: String = SocketCompatibility.TYPE_TO_GLSL.get(uniform.type, "")
	return ("instance uniform %s %s : instance_index(%d);" % [type, uniform.name, uniform.index])


func get_glsl_uniform_ref(ref: RefSource) -> String:
	return get_uniform_name(ref.node, ref.name)


func get_uniform_name(node_id: String, key: String) -> String:
	return build_symbol("u", node_id, key)


func get_output_var_name(node_id: String, output_name: String) -> String:
	return build_symbol("output", node_id, output_name)


func build_symbol(prefix: String, node_id: String, key: String) -> String:
	return "%s_%s_%s" % [prefix, node_id.replace("-", "_"), key.to_lower().replace(" ", "_")]


#func apply(builder: ShaderBuilder) -> void:
	#var shared_var_list: Array[GLSLSharedVar] = []
	#
	#for shared_var in unique_shared_vars.values():
		#shared_var_list.append(shared_var)
	#
	#if shared_var_list.is_empty():
		#return
	#
	#builder.add_shared_varyings(shared_var_list)
	#
	#var needs_ctx := false
	#
	#for _var in shared_var_list:
		#if _var.needs_ctx:
			#needs_ctx = true
			#break
	#
	#if needs_ctx:
		#builder.add_code(GLSLCodeTemplate.new(
			#GLSLCodeTemplate.Stage.VERTEX,
			#"TransformCtx svCtx = make_ctx(MODEL_MATRIX, MODEL_NORMAL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);"
		#))
		#builder.add_code(GLSLCodeTemplate.new(
			#GLSLCodeTemplate.Stage.FRAGMENT,
			#"TransformCtx svCtx = make_ctx(MODEL_MATRIX, MODEL_NORMAL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);"
		#))
	#
	#for _var in shared_var_list:
		#if String(_var.stage_code).strip_edges() == "": 
			#continue
		#
		#builder.add_code(GLSLCodeTemplate.new(_var.stage, _var.stage_code))

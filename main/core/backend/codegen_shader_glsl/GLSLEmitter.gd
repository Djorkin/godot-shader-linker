@tool
extends GSLEmitter
class_name GLSLEmitter

var recurser := OpRecurser.new()
var logger := GslLogger.get_logger()


var reference_emitters: Dictionary[Script, Callable]= {
	GLSLUniform: glsl_uniform_name,
	GLSLLocalVar: glsl_local_var_name,
}

var definition_emitters: Dictionary[Script, Callable]= {
	GLSLUniform: glsl_uniform_def,
	GLSLInc: glsl_include_def,
	GLSLDefine: glsl_define_def,
}

func emit(shader_desc: ShaderDescription) -> GLSLProgram:
	var program := GLSLProgram.new()
	
	for parts in shader_desc.all_program:
		for entity in parts:
			program.uniforms.append(emit_entity(entity))
	
	return program


func emit_entity(entity: NodeEntity) -> String:
	if entity is GSLDefinition:
		
		var cb = definition_emitters.get(entity.get_script())
		
		if cb != null:
			return cb.call(entity)
		
		return "null"
	
	if entity is RefSource:
		
		var cb = reference_emitters.get(entity.source.get_script())
		#var type: String = SocketCompatibility.TYPE_TO_GLSL.get(entity.source.type)
		
		if cb != null:
			return cb.call(entity.mark.node_id, entity.mark.key)
		
		return "null"
	
	
	## 
	
	if entity is OpCall:
		var args: Array[String] = []
		
		for arg in entity.args:
			args.append(emit_entity(arg))
		
		return convert_call(entity.function_name, args)
	
	if entity is OpAssign:
		return convert_assign(emit_entity(entity.lv), emit_entity(entity.rv))
		
	if entity is OpFunc:
		var args: Array[String] = []
		
		for arg in entity.args:
			args.append(emit_entity(arg))
		
		var body: Array[String] = []
		
		for e in entity.body:
			body.append(emit_entity(e))
		
		return convert_func(entity.out_type, entity.name, args, body)
	
	return "null"


func convert_assign(lv: String, rv: String) -> String:
	return "%s = %s;" % [lv, rv]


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
	var uniform_str = "uniform %s %s" % [uniform.get_type_name(), glsl_uniform_name(uniform.mark.node_id, uniform.name)]
	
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


func glsl_uniform_name(node_id: String, key: String) -> String:
	return glsl_symbol("u", node_id, key)


func glsl_local_var_name(node_id: String, output_name: String) -> String:
	return glsl_symbol("output", node_id, output_name)


func glsl_symbol(prefix: String, node_id: String, key: String) -> String:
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

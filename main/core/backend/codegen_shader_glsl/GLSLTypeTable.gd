@tool
extends RefCounted
class_name GLSLTypeTable

enum QUALIFIER {
	NONE,
	UNIFORM,
	VARYING,
	INSTANCE_UNIFORM,
	INCLUDE,
	DEFINE,
}

const glsl_qualifiers: Dictionary[int, String] = {
	QUALIFIER.UNIFORM: "uniform",
	QUALIFIER.VARYING: "varying",
	QUALIFIER.INSTANCE_UNIFORM: "instance uniform",
	QUALIFIER.INCLUDE: "#include",
	QUALIFIER.DEFINE: "#define",
}



#static var reference_emitters: Dictionary[Script, Callable] = {
	#GLSLUniform: glsl_uniform_name,
	#GLSLLocalVar: glsl_local_var_name,
#}
#
#static var definition_emitters: Dictionary[Script, Callable] = {
	#GLSLUniform: glsl_uniform_def,
	#GLSLInc: glsl_include_def,
	#GLSLDefine: glsl_define_def,
	#GLSLConstant: glsl_const_def
#}
#
#
#
#static func glsl_uniform_def(uniform: GLSLUniform) -> String:
	#var uniform_str = "uniform %s %s" % [uniform.get_type_name(), glsl_uniform_name(uniform.mark.node_id, uniform.name)]
	#
	#if uniform.hint != GLSLUniform.Hint.NONE:
		#uniform_str += " : %s" % uniform.get_hint_string()
	#
	#var default_value_str := uniform.get_default_value_string()
	#
	#if default_value_str != "":
		#uniform_str += " = %s" % default_value_str
	#
	#uniform_str += ";"
	#
	#return uniform_str
#
#
#static func glsl_def(qualifier: int, type: String, name: String, hint: String = "", default_value: String = "") -> String:
	#var str = "%s %s %s" % [glsl_qualifiers[qualifier], type, name]
	#
	#if str.hint != GLSLUniform.Hint.NONE:
		#str += " : %s" % str.get_hint_string()
	#
	#if default_value != "":
		#str += " = %s" % default_value
	#
	#str += ";"
	#
	#return str
#
#
#static func glsl_const_def(v: GLSLConstant) -> String:
	#return "%s" % v.value
#
#static func glsl_define_def(def: GLSLDefine) -> String:
	#return "#define %s" % def.name
#
#static func glsl_include_def(inc: GLSLInc) -> String:
	#return '#include "%s"' % inc.path
#
#static func glsl_shared_varyings_def(_var: GLSLSharedVar) -> String:
	#var type: String = SocketCompatibility.TYPE_TO_GLSL.get(_var.type, "") 
	#var name: String = _var.glsl_name
	#return ("varying %s %s;" % [type, name])
#
#
#static func glsl_instance_uniforms_def(uniform: GLSLInstanceUniform) -> String:
	#var type: String = SocketCompatibility.TYPE_TO_GLSL.get(uniform.type, "")
	#return ("instance uniform %s %s : instance_index(%d);" % [type, uniform.name, uniform.index])
#
#
#static func glsl_uniform_name(node_id: String, key: String) -> String:
	#return glsl_symbol("u", node_id, key)
#
#
#static func glsl_local_var_name(node_id: String, output_name: String) -> String:
	#return glsl_symbol("output", node_id, output_name)
#
#
#static func glsl_symbol(prefix: String, node_id: String, key: String) -> String:
	#return "%s_%s_%s" % [prefix, node_id.replace("-", "_"), key.to_lower().replace(" ", "_")]

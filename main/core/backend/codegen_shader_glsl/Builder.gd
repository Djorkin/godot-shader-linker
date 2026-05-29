@tool
class_name ShaderBuilder
extends RefCounted


var resource_uniforms: Array[GLSLResourceUniform] = []

var _shader_type: String
var render_modes: Array[String] = []
var defines: Array[String] = []
var includes: Array[String] = []
var uniforms: Array[String] = []

var global_blocks := []
var function_blocks := []
var vertex_blocks := []
var fragment_blocks := []


func shader_type(type: String) -> void:
	_shader_type = type


func add_render_modes(render_mode_block: Array[String]) -> void:
	render_modes.append_array(render_mode_block)


func add_defines(define_block: Array[String]) -> void:
	for def in define_block:
		defines.append("#define %s" % def)


func add_resource_uniforms(resource_uniform_block: Array[GLSLResourceUniform]) -> void:
	for uniform in resource_uniform_block:
		add_uniform(uniform)
		resource_uniforms.append(uniform)


func add_includes(include_block: Array[String]):
	for inc in include_block:
		includes.append('#include "%s"' % inc)


func add_uniform(uniform: GLSLUniform) -> void:
	var uniform_str = "uniform %s %s" % [uniform.get_type_name(), uniform.name]
	
	if uniform.hint != GLSLUniform.Hint.NONE:
		uniform_str += " : %s" % uniform.get_hint_string()
	
	var default_value_str := uniform.get_default_value_string()
	
	if default_value_str != "":
		uniform_str += " = %s" % default_value_str
	
	uniform_str += ";"
	
	uniforms.append(uniform_str)


func add_shared_varyings(_vars: Array[GLSLSharedVar]) -> void:
	for _var in _vars:
		var type: String = SocketCompatibility.TYPE_TO_GLSL.get(_var.type, "") 
		var name: String = _var.glsl_name
		global_blocks.append("varying %s %s;" % [type, name])


func add_instance_uniforms(_uniforms: Array[GLSLInstanceUniform]) -> void:
	for uniform in _uniforms:
		var type: String = SocketCompatibility.TYPE_TO_GLSL.get(uniform.type, "")
		global_blocks.append("instance uniform %s %s : instance_index(%d);" % [type, uniform.name, uniform.index])


func add_code(block: GLSLCodeTemplate) -> void:
	var code := String(block.template).strip_edges()
	
	match block.stage:
		GLSLCodeTemplate.Stage.FUNCTIONS:
			function_blocks.append(code)
		GLSLCodeTemplate.Stage.VERTEX:
			vertex_blocks.append(code)
		GLSLCodeTemplate.Stage.FRAGMENT:
			fragment_blocks.append(code)


func add_vertex_code(code: String) -> void:
	vertex_blocks.append(code)


func add_fragment_code(code: String) -> void:
	fragment_blocks.append(code)


func build_shader() -> String:
	var parts := []
	
	parts.append("shader_type %s;" % _shader_type)
	
	if render_modes:
		parts.append("render_mode %s;" % ", ".join(render_modes) + "\n")
	
	if defines:
		parts.append("// DEFINES")
		parts.append("\n".join(defines))
	
	if global_blocks:
		parts.append("// GLOBAL")
		parts.append("\n".join(global_blocks))
	
	if uniforms:
		parts.append("// UNIFORMS")
		parts.append("\n".join(uniforms))
	
	if includes:
		parts.append("#define INCLUDE_WRAPPER" + "\n") 
		parts.append("// INCLUDES")
		parts.append("\n".join(includes) + "\n")
	
	if function_blocks:
		parts.append("// FUNCTIONS")
		parts.append("\n".join(function_blocks) + "\n")
	
	if vertex_blocks.size() > 0:
		parts.append(build_stage_code("vertex", vertex_blocks) + "\n")
	
	if fragment_blocks.size() > 0:
		parts.append(build_stage_code("fragment", fragment_blocks) + "\n")
	
	return "\n".join(parts)


func build_stage_code(stage_name: String, blocks: Array) -> String:
	var code := []
	code.append("void %s() {" % stage_name)
	for block in blocks:
		for line in str(block).split("\n"):
			if line.strip_edges():
				code.append("\t" + line)
	code.append("}")
	return "\n".join(code)

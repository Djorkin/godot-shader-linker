@tool
class_name ShaderBuilder
extends GSLBuilder


var resource_uniforms: Array[GLSLResourceUniform] = []
var code: String


func get_code() -> String:
	return code


func build_shader(struct: CodeStruct) -> String:
	code = "shader_type spatial;\n" + "\n".join(struct.get_code())
	logger.log_debug(code)
	return code

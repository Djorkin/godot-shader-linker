@tool
class_name ShaderBuilder
extends RefCounted


var resource_uniforms: Array[GLSLResourceUniform] = []
var code: String


func get_code() -> String:
	return code


func build_shader(struct: GLSLStruct) -> String:
	resource_uniforms.assign(struct.resource_uniforms)
	code = "\n".join(struct.get_code())
	GSLLogger.get_logger().log_debug(code)
	return code

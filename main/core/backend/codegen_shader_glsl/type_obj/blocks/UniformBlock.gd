@tool
extends GSLBlock
class_name UniformBlock

var unique: Dictionary[String, GLSLUniform] = {}
var names_by_index: Dictionary[int, String] = {}
var resource_uniforms: Array[GLSLResourceUniform]


func _init(resources: Array[GLSLResourceUniform] = []) -> void:
	resource_uniforms = resources


func capture(pool: Array[GSLFragment]) -> void:
	for frag in pool:
		program.walk(frag, capture_uniform)


func capture_uniform(frag: GSLFragment) -> void:
	if frag is not GLSLUniform:
		return
	
	var key: String = frag.get_code_name()
	if unique.has(key):
		var previous := unique[key]
		if previous.type != frag.type or previous.get_script() != frag.get_script():
			GSLLogger.get_logger().log_error("Conflicting uniform declarations for %s" % key)
		elif frag is GLSLResourceUniform and (previous.source_path != frag.source_path or previous.source_object != frag.source_object):
			GSLLogger.get_logger().log_error("Conflicting uniform resources for %s" % key)
		elif frag is GLSLInstanceUniform and previous.index != frag.index:
			GSLLogger.get_logger().log_error("Conflicting instance indices for %s" % key)
		return
	
	if frag is GLSLInstanceUniform:
		if names_by_index.has(frag.index):
			GSLLogger.get_logger().log_error("Instance index %d used by %s and %s" % [frag.index, names_by_index[frag.index], key])
			return
		names_by_index[frag.index] = key
	
	if frag is GLSLResourceUniform:
		resource_uniforms.append(frag)
	
	unique[key] = frag
	add_declaration(frag)

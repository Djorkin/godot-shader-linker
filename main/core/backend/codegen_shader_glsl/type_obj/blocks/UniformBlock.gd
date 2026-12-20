@tool
extends GSLBlock
class_name UniformBlock

var unique: Dictionary[String, bool] = {}


func capture(pool: Array[GSLFragment]) -> void:
	for frag in pool:
		frag.recurse(capture_uniform)


func capture_uniform(frag: GSLFragment) -> void:
	if frag is not GLSLUniform:
		return
	
	var key: String = frag.get_code_name()
	if unique.has(key):
		return
	
	unique[key] = true
	add_declaration(frag)

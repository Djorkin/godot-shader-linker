@tool
extends GSLBlock
class_name VaryingBlock

var unique: Dictionary[String, GLSLSharedVar] = {}


func capture(pool: Array[GSLFragment]) -> void:
	for frag in pool:
		program.walk(frag, capture_varying)


func capture_varying(frag: GSLFragment) -> void:
	if frag is not GLSLSharedVar:
		return
	
	var key: String = frag.get_code_name()
	if unique.has(key):
		if unique[key].type != frag.type:
			GSLLogger.get_logger().log_error("Conflicting varying types for %s" % key)
		return
	
	unique[key] = frag
	add_declaration(frag)

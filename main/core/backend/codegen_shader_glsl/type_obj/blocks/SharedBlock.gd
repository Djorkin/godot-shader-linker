@tool
extends GSLBlock
class_name SharedBlock

var initializers: Dictionary[String, Array] = {}


func capture(pool: Array[GSLFragment]) -> void:
	for fragment in pool:
		program.walk(fragment, capture_shared)
	
	for linearize in initializers.values():
		pool.append_array(linearize)


func capture_shared(fragment: GSLFragment) -> void:
	if fragment is GLSLShared:
		var body := program.linearize(fragment.initialization)
		if not body.is_empty():
			initializers[fragment.variable.get_code_name()] = body

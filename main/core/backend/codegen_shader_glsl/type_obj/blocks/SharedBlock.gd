@tool
extends GSLBlock
class_name SharedBlock

var initializers: Dictionary[String, GSLEvaluation] = {}


func capture(pool: Array[GSLFragment]) -> void:
	for fragment in pool:
		fragment.recurse(capture_shared)
	
	for initialization in initializers.values():
		pool.append_array(initialization.frags)


func capture_shared(fragment: GSLFragment) -> void:
	if fragment is GLSLShared:
		initializers[fragment.variable.get_code_name()] = fragment.initialization

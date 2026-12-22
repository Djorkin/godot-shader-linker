@tool
extends RefCounted
class_name GSLEvaluation


var evals: Array = []
var output_indices: Array[int] = []
var shared_key: StringName = &""


func _init(_evals: Array, _output_indices: Array[int] = []) -> void:
	output_indices = _output_indices
	for item in _evals:
		if item is GSLFragment or item is GSLEvaluation:
			evals.append(item)
		else:
			GSLLogger.get_logger().log_error("Invalid evaluation argument")


func get_fragments() -> Array[GSLFragment]:
	var result: Array[GSLFragment] = []
	
	for item in evals:
		if item is GSLEvaluation:
			result.append_array(item.get_fragments())
		else:
			result.append(item)
	
	return result

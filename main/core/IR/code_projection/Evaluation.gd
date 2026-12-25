@tool
extends GSLFragment
class_name GSLEvaluation


var frags: Array[GSLFragment] = []
var bound_outputs: Array[OutputSocket] = []


func _init(_frags: Array, _bound_outputs: Array[OutputSocket] = []) -> void:
	bound_outputs = _bound_outputs
	for frag in _frags:
		if frag is GSLFragment:
			frags.append(frag)
		else:
			GSLLogger.get_logger().log_error("Invalid evaluation argument")


func get_children() -> Array[GSLFragment]:
	return frags


func with_children(children: Array[GSLFragment]) -> GSLFragment:
	return copy_identity_to(GSLEvaluation.new(children, bound_outputs))

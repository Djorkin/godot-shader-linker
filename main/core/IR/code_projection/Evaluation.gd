@tool
extends RefCounted
class_name GSLEvaluation


var evals: Array[GSLFragment] = []


func _init(_evals: Array[GSLFragment]) -> void:
	evals = _evals


func get_fragments() -> Array[GSLFragment]:
	return evals

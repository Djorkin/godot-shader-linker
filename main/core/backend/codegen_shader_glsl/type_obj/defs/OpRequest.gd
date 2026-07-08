@tool 
extends RefCounted
class_name OpRequest


var operation: GSLOperation
var stage: int


func _init(_operation: GSLOperation) -> void:
	operation = _operation


func bind_stage(_stage: int) -> OpRequest:
	stage = _stage
	return self

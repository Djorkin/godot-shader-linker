@tool 
extends RefCounted
class_name OpRequest


var operation: GSLOperation
var stage: ShaderDescription.Stage


func _init(_operation: GSLOperation, _stage: ShaderDescription.Stage) -> void:
	operation = _operation
	stage = _stage

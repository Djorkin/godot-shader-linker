@tool
extends RefCounted
class_name GLSLEvalRequest


var eval_struct: GLSLEvalStruct
var bind: SocketBind


func _init(_eval_struct: GLSLEvalStruct) -> void:
	eval_struct = _eval_struct


func bind_to_socket(output_socket_index: int, input_socket_index: int, active: bool = true) -> GLSLEvalRequest:
	bind = SocketBind.new(output_socket_index, input_socket_index, active)
	return self

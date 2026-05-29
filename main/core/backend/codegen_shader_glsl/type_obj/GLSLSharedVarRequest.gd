@tool
extends RefCounted
class_name GLSLSharedVarRequest

var s_var: int = -1
var shared_var: GLSLSharedVar
var bind: SocketBind
var source_output_socket_index: int = -1

func _init(_s_var: int = -1, _shared_var: GLSLSharedVar = null) -> void:
	s_var = _s_var
	shared_var = _shared_var


func bind_to_socket(output_socket_index: int, input_socket_index: int, active: bool = true) -> GLSLSharedVarRequest:
	bind = SocketBind.new(output_socket_index, input_socket_index, active)
	return self


func export_output_socket(output_socket_index: int) -> GLSLSharedVarRequest:
	source_output_socket_index = output_socket_index
	return self

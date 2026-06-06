@tool
extends RefCounted
class_name GLSLSharedVarRequest

var s_var: int = -1
var shared_var: GLSLSharedVar
var bind: SocketBind


func _init(_s_var: int = -1, _shared_var: GLSLSharedVar = null) -> void:
	s_var = _s_var
	shared_var = _shared_var


func bind_to_socket(
		input_socket_index: int = SocketBind.ANY_SOCKET,
		is_input_active: bool = true,
		output_socket_index: int = SocketBind.ANY_SOCKET,
		is_output_active: bool = true
		) -> GLSLSharedVarRequest:
	
	bind = SocketBind.new()
	
	bind.input_socket_index = input_socket_index
	bind.input_active = is_input_active
	
	bind.output_socket_index = output_socket_index
	bind.output_active = is_output_active
	
	return self


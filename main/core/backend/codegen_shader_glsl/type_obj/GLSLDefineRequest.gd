@tool
extends RefCounted
class_name GLSLDefineRequest


var define: String
var bind: SocketBind
var value_condition: SocketCondition


func _init(_define: String) -> void:
	define = _define


func bind_to_socket(
		input_socket_index: int = SocketBind.ANY_SOCKET,
		is_input_active: bool = true,
		output_socket_index: int = SocketBind.ANY_SOCKET,
		is_output_active: bool = true
		) -> GLSLDefineRequest:
	
	bind = SocketBind.new()
	
	bind.input_socket_index = input_socket_index
	bind.input_active = is_input_active
	
	bind.output_socket_index = output_socket_index
	bind.output_active = is_output_active
	
	return self


func when_condition(condition: SocketCondition) -> GLSLDefineRequest:
	value_condition = condition
	return self

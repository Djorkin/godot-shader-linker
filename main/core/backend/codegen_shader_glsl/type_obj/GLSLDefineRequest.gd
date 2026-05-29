@tool
extends RefCounted
class_name GLSLDefineRequest


var define: String
var bind: SocketBind
var value_condition: SocketCondition


func _init(_define: String) -> void:
	define = _define


func bind_to_socket(output_socket_index: int, input_socket_index: int, active: bool = true) -> GLSLDefineRequest:
	bind = SocketBind.new(output_socket_index, input_socket_index, active)
	return self


func when_input_value(input_socket_index: int, op: SocketCondition.Op, expected_value) -> GLSLDefineRequest:
	value_condition = SocketCondition.new(input_socket_index, op, expected_value)
	return self


func when_condition(condition: SocketCondition) -> GLSLDefineRequest:
	value_condition = condition
	return self

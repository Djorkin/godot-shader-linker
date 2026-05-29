@tool
extends RefCounted
class_name SocketBind


var output_socket_index: int
var input_socket_index: int
var active: bool
var output_active: bool
var input_active: bool


func _init(_output_socket_index: int = -1, _input_socket_index: int = -1, _active: bool = true) -> void:
	output_socket_index = _output_socket_index
	input_socket_index = _input_socket_index
	active = _active

	if output_socket_index >= 0 and input_socket_index >= 0:
		output_active = true
		input_active = _active
	else:
		output_active = _active
		input_active = _active



func when_output_active(_active: bool) -> SocketBind:
	output_active = _active
	return self


func when_input_active(_active: bool) -> SocketBind:
	input_active = _active
	return self

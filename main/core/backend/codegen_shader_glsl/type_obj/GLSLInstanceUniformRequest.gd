@tool
extends RefCounted
class_name GLSLInstanceUniformRequest


var uniform_id: GLSLInstanceUniforms.InstanceUniform
var bind: SocketBind


func _init(_uniform_id: GLSLInstanceUniforms.InstanceUniform) -> void:
	uniform_id = _uniform_id


func bind_to_socket(
		input_socket_index: int = SocketBind.ANY_SOCKET,
		is_input_active: bool = true,
		output_socket_index: int = SocketBind.ANY_SOCKET,
		is_output_active: bool = true
		) -> GLSLInstanceUniformRequest:
	
	bind = SocketBind.new()
	
	bind.input_socket_index = input_socket_index
	bind.input_active = is_input_active
	
	bind.output_socket_index = output_socket_index
	bind.output_active = is_output_active
	
	return self

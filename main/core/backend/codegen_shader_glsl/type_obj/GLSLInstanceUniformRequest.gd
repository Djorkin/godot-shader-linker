@tool
extends RefCounted
class_name GLSLInstanceUniformRequest


var uniform_id: GLSLInstanceUniforms.InstanceUniform
var bind: SocketBind


func _init(_uniform_id: GLSLInstanceUniforms.InstanceUniform) -> void:
	uniform_id = _uniform_id


func bind_to_socket(output_socket_index: int, input_socket_index: int, active: bool = true) -> GLSLInstanceUniformRequest:
	bind = SocketBind.new(output_socket_index, input_socket_index, active)
	return self

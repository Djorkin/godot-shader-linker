@tool
extends GSLSubCollector
class_name UniformSubCollector

var logger: GslLogger = GslLogger.get_logger()


func collect(node: NodeShading) -> void:
	for uniform in node.get_requested_uniforms():
		collect_requested_uniform(uniform, node)
	for socket in node.get_input_sockets():
		collect_socket_uniform(socket, node)


func collect_socket_uniform(socket: InputSocket, node: NodeShading) -> void:
	if not should_create_uniform_from_socket(socket):
		return
	
	var uniform := GLSLUniform.new(socket.type, socket.socket_name, socket.default, socket.uniform_hint, socket.uniform_hint_params)
	
	uniform.set_mark(NodeMark.new(node.unique_id, uniform.name))
	code_desc.add_global_entity(uniform)


func collect_requested_uniform(uniform: GLSLUniform, node: NodeShading) -> void:
	#uniform.set_owner(node)
	uniform.set_mark(NodeMark.new(node.unique_id, uniform.name))
	code_desc.add_global_entity(uniform)


func should_create_uniform_from_socket(socket: InputSocket) -> bool:
	match socket.type:
		Socket.Type.SHADER:
			return false
		_:
			return true

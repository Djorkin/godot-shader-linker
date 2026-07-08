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
	
	uniform.mark.bind_id_node(node)
	uniform.mark.key = uniform.name
	uniform.mark.set_dir(RefSocket.Direction.INPUT)
	
	code_desc.add_stage_entity(uniform)


func collect_requested_uniform(uniform: GLSLUniform, node: NodeShading) -> void:
	uniform.mark.bind_id_node(node)
	uniform.mark.key = uniform.name
	code_desc.add_stage_entity(uniform)


func should_create_uniform_from_socket(socket: InputSocket) -> bool:
	match socket.type:
		Socket.Type.SHADER:
			return false
		_:
			return true

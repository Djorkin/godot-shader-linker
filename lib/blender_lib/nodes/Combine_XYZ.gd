@tool
extends NodeShading


func setup() -> void:
	set_node_name("Combine XYZ")
	
	create_socket(InputSocket.new("X", Socket.Type.FLOAT, 0.0))
	create_socket(InputSocket.new("Y", Socket.Type.FLOAT, 0.0))
	create_socket(InputSocket.new("Z", Socket.Type.FLOAT, 0.0))
	create_socket(OutputSocket.new("Vector", Socket.Type.VEC3)) # 0
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	vec3 {local_var} = vec3({x}, {y}, {z});
	"""
		).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
	)

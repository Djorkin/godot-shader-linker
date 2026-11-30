@tool
extends GLSLModule


func setup() -> void:
	set_node_name("Combine XYZ")
	
	create_socket(InputSocket.new("X", GSLSocket.Type.FLOAT, 0.0))
	create_socket(InputSocket.new("Y", GSLSocket.Type.FLOAT, 0.0))
	create_socket(InputSocket.new("Z", GSLSocket.Type.FLOAT, 0.0))
	create_socket(OutputSocket.new("Vector", GSLSocket.Type.VEC3)) # 0
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	vec3 {local_var} = vec3({x}, {y}, {z});
	"""
		).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
	)

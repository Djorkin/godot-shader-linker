@tool
extends NodeShading


func setup() -> void:
	set_node_name("Separate XYZ")
	
	create_socket(InputSocket.new("Vector", Socket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
	create_socket(OutputSocket.new("X", Socket.Type.FLOAT)) # 0
	create_socket(OutputSocket.new("Y", Socket.Type.FLOAT)) # 1
	create_socket(OutputSocket.new("Z", Socket.Type.FLOAT)) # 2
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	float {local_var} = ({vector}).x;
	"""
		).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
	)
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	float {local_var} = ({vector}).y;
	"""
		).bind_to_socket(SocketBind.ANY_SOCKET, true, 1)
	)
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	float {local_var} = ({vector}).z;
	"""
		).bind_to_socket(SocketBind.ANY_SOCKET, true, 2)
	)

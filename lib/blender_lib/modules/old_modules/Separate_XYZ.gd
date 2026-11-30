@tool
extends GLSLModule


func setup() -> void:
	set_node_name("Separate XYZ")
	
	create_socket(InputSocket.new("Vector", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
	create_socket(OutputSocket.new("X", GSLSocket.Type.FLOAT)) # 0
	create_socket(OutputSocket.new("Y", GSLSocket.Type.FLOAT)) # 1
	create_socket(OutputSocket.new("Z", GSLSocket.Type.FLOAT)) # 2
	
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

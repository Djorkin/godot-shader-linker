@tool
extends NodeShading

enum MappingType { POINT, TEXTURE, VECTOR, NORMAL}


func setup() -> void:
	set_node_name("Mapping")
	create_socket(InputSocket.new("Vector", Socket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new("Location", Socket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new("Rotation", Socket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new("Scale", Socket.Type.VEC3, Vector3.ONE))
	create_socket(OutputSocket.new("Vector", Socket.Type.VEC3))
	
	request_uniform(
		GLSLUniform.new(
			Socket.Type.INT, 
			"MappingType", 
			MappingType.POINT, 
			GLSLUniform.Hint.ENUM, 
			["Point","Texture","Vector","Normal"]
		)
	)
	
	request_inc(GLSLInc.new("MAPPING"))
	
	request_operation(
		OpRequest.new(
			OpAssign.new(
				RefSocket.new(RefSocket.Direction.OUTPUT, "Vector"), 
					OpCall.new(
						"apply_mapping", 
						[
							RefUniform.new("MappingType"),
							RefSocket.new(RefSocket.Direction.INPUT, "Vector"),
							RefSocket.new(RefSocket.Direction.INPUT, "Location"),
							RefSocket.new(RefSocket.Direction.INPUT, "Rotation").bind_to_socket(2, true, 0),
							#OpCall.new("radians", RefSocket.new(RefSocket.Direction.INPUT, "Rotation")).bind_to_socket(2, false, 0),
							RefSocket.new(RefSocket.Direction.INPUT, "Scale"),
						]
					)
				),
			).bind_stage(ShaderDescription.FRAGMENT)
		)


func is_root_node() -> bool:
	return true

@tool
#extends GSLModule
#
#enum MappingType { POINT, TEXTURE, VECTOR, NORMAL}
#
#
#func setup() -> void:
	#set_node_name("Mapping")
	#create_socket(InputSocket.new("Vector", GSLSocket.Type.VEC3, Vector3.ZERO))
	#create_socket(InputSocket.new("Location", GSLSocket.Type.VEC3, Vector3.ZERO))
	#create_socket(InputSocket.new("Rotation", GSLSocket.Type.VEC3, Vector3.ZERO))
	#create_socket(InputSocket.new("Scale", GSLSocket.Type.VEC3, Vector3.ONE))
	#create_socket(OutputSocket.new("Vector", GSLSocket.Type.VEC3))
	#
	#request_uniform(
		#GLSLUniform.new(
			#GSLSocket.Type.INT, 
			#"MappingType", 
			#MappingType.POINT, 
			#GLSLUniform.Hint.ENUM, 
			#["Point","Texture","Vector","Normal"]
		#)
	#)
	#
	#request_inc(GLSLInc.new("MAPPING"))
	#
	#request_operation(
		#OpRequest.new(
			#OpAssign.new(
				#GSLRef.new("Vector", GSLRef.Direction.OUTPUT), 
					#RefCall.new(
						#"apply_mapping", 
						#[
							#GSLRef.new("MappingType"),
							#GSLRef.new("Vector", GSLRef.Direction.INPUT),
							#GSLRef.new("Location", GSLRef.Direction.INPUT),
							#GSLRef.new("Rotation", GSLRef.Direction.INPUT).bind_to_socket(2, true, 0),
							##RefCall.new("radians", GSLRef.new(GSLRef.Direction.INPUT, "Rotation")).bind_to_socket(2, false, 0),
							#GSLRef.new("Scale", GSLRef.Direction.INPUT),
						#]
					#)
				#),
			#).bind_stage(GLSLStruct.STAGE.FRAGMENT)
		#)
#
#
#func is_root_node() -> bool:
	#return true

@tool
extends GLSLModule
class_name BlenderTextureCoord




func interface() -> GSLNodeInterface:
	return interface_(
		create_out_socket(OutputSocket.new("Generated", GSLSocket.Type.VEC3)),
		create_out_socket(OutputSocket.new("Normal", GSLSocket.Type.VEC3)),
		create_out_socket(OutputSocket.new("UV", GSLSocket.Type.VEC3)),
		create_out_socket(OutputSocket.new("Object", GSLSocket.Type.VEC3)),
		create_out_socket(OutputSocket.new("Camera", GSLSocket.Type.VEC3)),
		create_out_socket(OutputSocket.new("Window", GSLSocket.Type.VEC3)),
		create_out_socket(OutputSocket.new("Reflection", GSLSocket.Type.VEC3))
	)


func evaluation() -> GSLEvaluation:
	return

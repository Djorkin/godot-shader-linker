@tool
extends BlenderModule
class_name BlenderSeparateXYZ


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.VEC3, &"Vector", Vector3.ZERO),
		output_(Type.FLOAT, &"X"),
		output_(Type.FLOAT, &"Y"),
		output_(Type.FLOAT, &"Z")
	)


func evaluation() -> GSLEvaluation:
	return eval_(
		fragment_output_(&"X", access_(in_socket_(&"Vector"), &"x")),
		fragment_output_(&"Y", access_(in_socket_(&"Vector"), &"y")),
		fragment_output_(&"Z", access_(in_socket_(&"Vector"), &"z"))
	)

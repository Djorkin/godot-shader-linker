@tool
extends BlenderModule
class_name BlenderCombineXYZ


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.FLOAT, &"X", 0.0),
		input_(Type.FLOAT, &"Y", 0.0),
		input_(Type.FLOAT, &"Z", 0.0),
		output_(Type.VEC3, &"Vector")
	)


func evaluation() -> GSLEvaluation:
	return eval_(
		fragment_output_(&"Vector", call_(txtin_("vec3"), [in_socket_(&"X"), in_socket_(&"Y"), in_socket_(&"Z")]))
	)

@tool
extends BlenderModule
class_name BlenderNormalMap


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.FLOAT, &"Strength", 1.0),
		input_(Type.VEC4, &"Color", Vector4(0.5, 0.5, 1.0, 1.0), GSLDefinition.Semantic.COLOR),
		output_(Type.VEC3, &"Normal", GSLDefinition.Semantic.NORMAL)
	)


func setup_sources() -> void:
	super()
	(in_socket_(&"Strength").source as GLSLUniform).hint_(GLSLUniform.Hint.RANGE, [0, 10, 0.01])


func evaluation() -> GSLEvaluation:
	return eval_(
		define_("INCLUDE_WRAPPER"),
		inc_("NORMAL_MAP"),
		fragment_output_(&"Normal", call_(txtin_("get_normal_map"), [
			access_(in_socket_(&"Color"), &"rgb"), in_socket_(&"Strength"), builtin_(&"NORMAL"), builtin_(&"TANGENT")
		]))
	)

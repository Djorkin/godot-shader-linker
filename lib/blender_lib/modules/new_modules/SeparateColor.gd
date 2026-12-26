@tool
extends BlenderModule
class_name BlenderSeparateColor

enum Mode { RGB, HSV, HSL }


func parameters() -> Array[GSLParameter]:
	return [param_(&"Mode", Mode.RGB)]


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.VEC4, &"Color", Vector4(0.0, 0.0, 0.0, 1.0), GSLDefinition.Semantic.COLOR),
		output_(Type.FLOAT, &"R"),
		output_(Type.FLOAT, &"G"),
		output_(Type.FLOAT, &"B")
	)


func evaluation() -> GSLEvaluation:
	var mode: int = get_param(&"Mode")
	if mode == Mode.RGB:
		return split_(in_socket_(&"Color"))
	
	var channels := local_var_(Type.VEC3, &"Channels")
	return on_output_(
		
		[out_socket_(&"R"), out_socket_(&"G"), out_socket_(&"B")],
		inc_("COLOR_CONVERSIONS"),
		glsl_fragment_(assign_(channels, call_(txtin_("rgb_to_hsv" if mode == Mode.HSV else "rgb_to_hsl"), [
			access_(in_socket_(&"Color"), &"rgb")
		]))),
		split_(channels)
	)


func split_(channels: GSLFragment) -> GSLEvaluation:
	return eval_(
		fragment_output_(&"R", access_(channels, &"x")),
		fragment_output_(&"G", access_(channels, &"y")),
		fragment_output_(&"B", access_(channels, &"z"))
	)

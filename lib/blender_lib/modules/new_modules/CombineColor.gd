@tool
extends BlenderModule
class_name BlenderCombineColor

enum Mode { RGB, HSV, HSL }


func parameters() -> Array[GSLParameter]:
	return [param_(&"Mode", Mode.RGB)]


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.FLOAT, &"R", 0.0),
		input_(Type.FLOAT, &"G", 0.0),
		input_(Type.FLOAT, &"B", 0.0),
		output_(Type.VEC4, &"Color", GSLDefinition.Semantic.COLOR)
	)


func evaluation() -> GSLEvaluation:
	var channels := call_(txtin_("vec3"), [in_socket_(&"R"), in_socket_(&"G"), in_socket_(&"B")])
	match get_param(&"Mode"):
		Mode.RGB:
			return fragment_output_(&"Color", call_(txtin_("vec4"), [channels, txtin_("1.0")]))
		Mode.HSV:
			channels = call_(txtin_("hsv_to_rgb"), [channels])
		Mode.HSL:
			channels = call_(txtin_("hsl_to_rgb"), [channels])
	return on_output_([out_socket_(&"Color")],
		inc_("COLOR_CONVERSIONS"),
		glsl_fragment_(assign_(out_socket_(&"Color"), call_(txtin_("vec4"), [channels, txtin_("1.0")])))
	)

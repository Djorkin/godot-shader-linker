@tool
extends BlenderModule
class_name BlenderTextureImage

var image_path: String


func parameters() -> Array[GSLParameter]:
	return [
		param_(&"interpolation", 0),
		param_(&"projection", 0),
		param_(&"box_blend", 0.0),
		param_(&"extension", 0),
		param_(&"color_space", 0),
		param_(&"alpha_mode", 0)
	]


func setup_parameters(params: Dictionary) -> void:
	super(params)
	var path = params.get("image_path")
	image_path = path if path is String else ""


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.VEC3, &"Vector", Vector3.ZERO),
		output_(Type.VEC4, &"Color"),
		output_(Type.FLOAT, &"Alpha")
	)


func setup_sources() -> void:
	in_socket_(&"Vector").when_unlinked_(txtin_("vec3(UV, 0.0)"))


func evaluation() -> GSLEvaluation:
	var color := out_socket_(&"Color")
	var alpha := out_socket_(&"Alpha")
	
	var params := call_(txtin_("Tex_img_params"), [
		uniform_(Type.INT, &"interpolation", get_param(&"interpolation")).hint_(GLSLUniform.Hint.ENUM, ["Linear", "Closest", "Cubic"]),
		uniform_(Type.INT, &"projection", get_param(&"projection")).hint_(GLSLUniform.Hint.ENUM, ["Flat", "Box", "Sphere", "Tube"]),
		uniform_(Type.FLOAT, &"box_blend", get_param(&"box_blend")).hint_(GLSLUniform.Hint.RANGE, [0, 1, 0.01]),
		uniform_(Type.INT, &"extension", get_param(&"extension")).hint_(GLSLUniform.Hint.ENUM, ["Repeat", "Extend", "Clip", "Mirror"]),
		uniform_(Type.INT, &"color_space", get_param(&"color_space")).hint_(GLSLUniform.Hint.ENUM, ["sRGB", "Non-Color"]),
		uniform_(Type.INT, &"alpha_mode", get_param(&"alpha_mode")).hint_(GLSLUniform.Hint.ENUM, ["Straight", "Premultiplied", "ChannelPacked", "None"])
	])
	
	var sample_image := call_(txtin_("_sample_image"), [
		in_socket_(&"Vector"),
		mul_(object_normal_(), txtin_("ROT_X(-90.0)")),
		resource_uniform_(Type.SAMPLER_2D, &"image_texture", image_path),
		params
	])
	
	return eval_(
		on_output_([color, alpha],
			coords_(), inc_("COLOR_CONVERSIONS"), inc_("STRUCT_TEX_IMG"), inc_("TEX_IMAGE"),
			glsl_fragment_(assign_(color, sample_image))
		),
		fragment_output_(&"Alpha", access_(color, &"a"))
	)

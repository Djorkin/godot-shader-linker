@tool
extends BlenderModule
class_name BlenderTextureImage

enum ImageProjection { FLAT, BOX, SPHERE, TUBE }
enum Extension { REPEAT, EXTEND, CLIP, MIRROR }
enum Interpolation { LINEAR, CLOSEST, CUBIC }

var image_path: String


func parameters() -> Array[GSLParameter]:
	return [
		param_(&"interpolation", 0),
		param_(&"projection", 0),
		param_(&"box_blend", 0.0),
		param_(&"extension", 0),
		param_(&"color_space", 0)
	]


func setup_parameters(params: Dictionary) -> void:
	super(params)
	var path = params.get("image_path")
	image_path = path if path is String else ""


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.VEC3, &"Vector", Vector3.ZERO),
		output_(Type.VEC4, &"Color", GSLDefinition.Semantic.COLOR),
		output_(Type.FLOAT, &"Alpha")
	)


func setup_sources() -> void:
	in_socket_(&"Vector").when_unlinked_(call_(txtin_("vec3"), [builtin_(&"UV"), txtin_("0.0")]))


func evaluation() -> GSLEvaluation:
	var color := out_socket_(&"Color")
	var alpha := out_socket_(&"Alpha")
	var image := resource_uniform_(Type.SAMPLER_2D, &"image_texture", image_path)
	var projection: int = get_param(&"projection")
	var extension: int = get_param(&"extension")
	
	if get_param(&"color_space") == 0:
		image.hint_(GLSLUniform.Hint.SOURCE_COLOR)
	image.hint_(GLSLUniform.Hint.FILTER, "nearest" if get_param(&"interpolation") == Interpolation.CLOSEST else "linear_mipmap")
	image.hint_(GLSLUniform.Hint.REPEAT, "enable" if extension == Extension.REPEAT else "disable")
	
	var needs_helpers := projection != ImageProjection.FLAT or extension in [Extension.CLIP, Extension.MIRROR]
	return eval_(
		on_output_([color, alpha],
			coords_(),
			inc_("TEX_IMAGE") if needs_helpers else eval_(),
			glsl_fragment_(assign_(color, sample_image_(image, projection, extension)))
		),
		fragment_output_(&"Alpha", access_(color, &"a"))
	)


func sample_image_(image: GLSLResourceUniform, projection: int, extension: int) -> RefCall:
	var coord := in_socket_(&"Vector")
	var sample := "texture"
	match extension:
		Extension.CLIP:
			sample = "sample_clip"
		Extension.MIRROR:
			sample = "sample_mirror"
		Extension.REPEAT:
			if projection in [ImageProjection.SPHERE, ImageProjection.TUBE]:
				sample = "sample_seam"
	
	var fetch := txtin_(sample)
	match projection:
		ImageProjection.BOX:
			var normal := mul_(object_normal_(), txtin_("ROT_X(-90.0)"))
			return call_(txtin_("blend_box"), [
				normal, uniform_(Type.FLOAT, &"box_blend", get_param(&"box_blend")).hint_(GLSLUniform.Hint.RANGE, [0, 1, 0.01]),
				call_(fetch, [image, call_(txtin_("box_uv_x"), [coord, normal])]),
				call_(fetch, [image, call_(txtin_("box_uv_y"), [coord, normal])]),
				call_(fetch, [image, call_(txtin_("box_uv_z"), [coord, normal])])
			])
		ImageProjection.SPHERE:
			return call_(fetch, [image, call_(txtin_("sphere_map"), [coord])])
		ImageProjection.TUBE:
			return call_(fetch, [image, call_(txtin_("tube_map"), [coord])])
		_:
			return call_(fetch, [image, call_(txtin_("flip_uv"), [access_(coord, &"xy")])])

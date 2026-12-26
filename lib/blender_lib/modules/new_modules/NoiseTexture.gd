@tool
extends BlenderModule
class_name BlenderNoiseTexture

enum Dimension { D1, D2, D3, D4 }

const FRACTALS := ["multi_fractal", "ridged_multi_fractal", "hybrid_multi_fractal", "fbm", "hetero_terrain"]
const POINT_TYPES := [Type.FLOAT, Type.VEC2, Type.VEC3, Type.VEC4]
const OFFSETS := ["_rand_float_offset", "_rand_vec2_offset", "_rand_vec3_offset", "_rand_vec4_offset"]


func parameters() -> Array[GSLParameter]:
	return [param_(&"dimensions", Dimension.D3), param_(&"fractal_type", 3), param_(&"normalize", true)]


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.VEC3, &"Vector", Vector3.ZERO),
		input_(Type.FLOAT, &"W", 0.0),
		input_(Type.FLOAT, &"Scale", 5.0),
		input_(Type.FLOAT, &"Detail", 2.0),
		input_(Type.FLOAT, &"Roughness", 0.5),
		input_(Type.FLOAT, &"Lacunarity", 2.0),
		input_(Type.FLOAT, &"Offset", 0.0),
		input_(Type.FLOAT, &"Gain", 0.5),
		input_(Type.FLOAT, &"Distortion", 0.0),
		output_(Type.FLOAT, &"Value"),
		output_(Type.VEC4, &"Color", GSLDefinition.Semantic.COLOR)
	)


func setup_sources() -> void:
	super()
	in_socket_(&"Vector").when_unlinked_(generated_())


func coordinate_(dimension: int) -> GSLFragment:
	match dimension:
		Dimension.D1:
			return in_socket_(&"W")
		Dimension.D2:
			return access_(in_socket_(&"Vector"), &"xy")
		Dimension.D4:
			return call_(txtin_("vec4"), [in_socket_(&"Vector"), in_socket_(&"W")])
		_:
			return in_socket_(&"Vector")


func evaluation() -> GSLEvaluation:
	var dim := clampi(get_param(&"dimensions"), Dimension.D1, Dimension.D4)
	var fractal := clampi(get_param(&"fractal_type"), 0, FRACTALS.size() - 1)
	var noise := txtin_("noise_%s%s_np" % [FRACTALS[fractal], "4" if dim == Dimension.D4 else ""])
	var point := local_var_(POINT_TYPES[dim], &"noise_point")
	var value := out_socket_(&"Value")
	var color := out_socket_(&"Color")
	
	var params := call_(txtin_("NoiseParams"), [
		in_socket_(&"W") if dim in [Dimension.D1, Dimension.D4] else txtin_("0.0"),
		in_socket_(&"Scale"), in_socket_(&"Detail"), in_socket_(&"Roughness"),
		in_socket_(&"Lacunarity"), in_socket_(&"Offset"), in_socket_(&"Distortion"),
		in_socket_(&"Gain"), uniform_(Type.BOOL, &"normalize", get_param(&"normalize"))
	])
	
	var offset := txtin_(OFFSETS[dim])
	var green := add_(point, call_(offset, [txtin_("%d.0" % (dim + 1))]))
	var blue := add_(point, call_(offset, [txtin_("%d.0" % (dim + 2))]))
	
	return eval_(
		on_output_([value, color],
			define_("INCLUDE_WRAPPER"), 
			inc_("STRUCT_NOISE_PARAMS"), 
			inc_("BLENDER_HASH"),
			inc_("NOISE_BASE"), 
			inc_("FRACTAL_NOISE"), 
			inc_("NOISE_TEXTURE"),
			
			glsl_fragment_(
				assign_(point, call_(txtin_("noise_distort"), [mul_(coordinate_(dim), in_socket_(&"Scale")), in_socket_(&"Distortion")])),
				assign_(value, call_(noise, [point, params]))
			)
		),
		fragment_output_(&"Color", call_(txtin_("vec4"), [
			value, call_(noise, [green, params]), call_(noise, [blue, params]), txtin_("1.0")
		]))
	)

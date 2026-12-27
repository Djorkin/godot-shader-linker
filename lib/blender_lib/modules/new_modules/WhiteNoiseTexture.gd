@tool
extends BlenderModule
class_name BlenderWhiteNoiseTexture

enum Dimension { D1, D2, D3, D4 }


func parameters() -> Array[GSLParameter]:
	return [param_(&"dimensions", Dimension.D3)]


func interface() -> GSLNodeInterface:
	var value := output_(Type.FLOAT, &"Value")
	var color := output_(Type.VEC4, &"Color", GSLDefinition.Semantic.COLOR)
	var vector := input_(Type.VEC3, &"Vector", Vector3.ZERO)
	var w := input_(Type.FLOAT, &"W", 0.0)
	
	match get_param(&"dimensions"):
		Dimension.D1:
			return interface_(w, value, color)
		Dimension.D4:
			return interface_(vector, w, value, color)
		_:
			return interface_(vector, value, color)


func setup_sources() -> void:
	super()
	if get_param(&"dimensions") != Dimension.D1:
		in_socket_(&"Vector").when_unlinked_(generated_())


func evaluation() -> GSLEvaluation:
	var point: GSLFragment
	var value: GSLFragment
	var rgb: GSLFragment
	
	match get_param(&"dimensions"):
		Dimension.D1:
			point = in_socket_(&"W")
			value = call_(txtin_("hash_float_to_float"), [point])
			rgb = extended_color_(value, point, "vec2")
		Dimension.D2:
			point = access_(in_socket_(&"Vector"), &"xy")
			value = call_(txtin_("hash_vec2_to_float"), [point])
			rgb = extended_color_(value, point, "vec3")
		Dimension.D4:
			point = call_(txtin_("vec4"), [in_socket_(&"Vector"), in_socket_(&"W")])
			value = call_(txtin_("hash_vec4_to_float"), [point])
			rgb = access_(call_(txtin_("hash_vec4_to_vec4"), [point]), &"rgb")
		_:
			point = in_socket_(&"Vector")
			value = call_(txtin_("hash_vec3_to_float"), [point])
			rgb = call_(txtin_("hash_vec3_to_vec3"), [point])
	
	return eval_(
		on_output_([out_socket_(&"Value"), out_socket_(&"Color")], inc_("BLENDER_HASH")),
		fragment_output_(&"Value", value),
		fragment_output_(&"Color", call_(txtin_("vec4"), [rgb, txtin_("1.0")]))
	)


func extended_color_(value: GSLFragment, point: GSLFragment, vector_type: String) -> RefCall:
	var hash_func := txtin_("hash_%s_to_float" % vector_type)
	return call_(txtin_("vec3"), [
		value,
		call_(hash_func, [call_(txtin_(vector_type), [point, txtin_("1.0")])]),
		call_(hash_func, [call_(txtin_(vector_type), [point, txtin_("2.0")])])
	])

@tool
extends GLSLModule
class_name BlenderMapping

enum MappingType { POINT, TEXTURE, VECTOR, NORMAL }

const I_VECTOR: StringName = &"Vector"
const I_LOCATION: StringName = &"Location"
const I_ROTATION: StringName = &"Rotation"
const I_SCALE: StringName = &"Scale"

const O_VECTOR: StringName = &"Vector"

const P_MAPPING_TYPE: StringName = &"MappingType"


func select() -> GSLNodeSelector:
	return selector_(P_MAPPING_TYPE, MappingType.POINT, [
		option_(MappingType.POINT, "Point", PointMapping),
		option_(MappingType.TEXTURE, "Texture", TextureMapping),
		option_(MappingType.VECTOR, "Vector", VectorMapping),
		option_(MappingType.NORMAL, "Normal", NormalMapping),
	])


func node_interface():
	create_in_socket(uniform_(GSLDefinition.Type.VEC3, I_VECTOR, Vector3.ZERO))
	create_in_socket(uniform_(GSLDefinition.Type.VEC3, I_LOCATION, Vector3.ZERO))
	create_in_socket(uniform_(GSLDefinition.Type.VEC3, I_ROTATION, Vector3.ZERO))
	create_in_socket(uniform_(GSLDefinition.Type.VEC3, I_SCALE, Vector3.ONE))
	create_out_socket(local_var_(GSLDefinition.Type.VEC3, O_VECTOR))


func eval_graph():
	inc_("MAPPING")


func rotation_arg() -> GSLFragment:
	var rotation := in_socket_(I_ROTATION)
	return rotation.when_unlinked_(call_("radians", [rotation]))


class PointMapping extends BlenderMapping:
	
	func eval_graph():
		super()
		var result := call_("MAPPING_TYPE_POINT", [
			in_socket_(I_VECTOR),
			in_socket_(I_LOCATION),
			rotation_arg(),
			in_socket_(I_SCALE),
		])
		glsl_fragment_(assign_(out_socket_(O_VECTOR), result))


class TextureMapping extends BlenderMapping:
	
	func eval_graph():
		super()
		var result := call_("MAPPING_TYPE_TEXTURE", [
			in_socket_(I_VECTOR),
			in_socket_(I_LOCATION),
			rotation_arg(),
			in_socket_(I_SCALE),
		])
		glsl_fragment_(assign_(out_socket_(O_VECTOR), result))


class VectorMapping extends BlenderMapping:
	
	func eval_graph():
		super()
		var result := call_("MAPPING_TYPE_VECTOR", [
			in_socket_(I_VECTOR),
			rotation_arg(),
			in_socket_(I_SCALE),
		])
		glsl_fragment_(assign_(out_socket_(O_VECTOR), result))


class NormalMapping extends BlenderMapping:
	
	func eval_graph():
		super()
		var result := call_("MAPPING_TYPE_NORMAL", [
			in_socket_(I_VECTOR),
			rotation_arg(),
			in_socket_(I_SCALE),
		])
		glsl_fragment_(assign_(out_socket_(O_VECTOR), result))

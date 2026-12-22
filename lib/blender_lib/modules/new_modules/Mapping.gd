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


func interface() -> GSLNodeInterface:
	
	return interface_(
		input_(Type.VEC3, I_VECTOR, Vector3.ZERO),
		input_(Type.VEC3, I_LOCATION, Vector3.ZERO),
		input_(Type.VEC3, I_ROTATION, Vector3.ZERO),
		input_(Type.VEC3, I_SCALE, Vector3.ONE),
		output_(Type.VEC3, O_VECTOR)
	)


func evaluation() -> GSLEvaluation:
	for socket in node_interface.get_input_sockets():
		socket.source = uniform_(socket.type, socket.name, socket.value)
	
	return eval_(inc_("MAPPING"))


func rotation_arg() -> GSLFragment:
	var rotation := in_socket_(I_ROTATION)
	return rotation.when_unlinked_(call_("radians", [rotation.source]))


func mapping_def_call_4a(func_name: String) -> GSLFragment:
	var result := call_(func_name, [
		in_socket_(I_VECTOR),
		in_socket_(I_LOCATION),
		rotation_arg(),
		in_socket_(I_SCALE),
	])
	
	return result

# Три аргумента, без location
func mapping_def_call_3a(func_name: String) -> GSLFragment:
	var result := call_(func_name, [
		in_socket_(I_VECTOR),
		rotation_arg(),
		in_socket_(I_SCALE),
	])
	
	return result


class PointMapping extends BlenderMapping:
	
	func evaluation() -> GSLEvaluation:
		return eval_(super(), glsl_fragment_(assign_(out_socket_(O_VECTOR), mapping_def_call_4a("MAPPING_TYPE_POINT"))))


class TextureMapping extends BlenderMapping:
	
	func evaluation() -> GSLEvaluation:
		return eval_(super(), glsl_fragment_(assign_(out_socket_(O_VECTOR), mapping_def_call_4a("MAPPING_TYPE_TEXTURE"))))


class VectorMapping extends BlenderMapping:
	
	func evaluation() -> GSLEvaluation:
		return eval_(super(), glsl_fragment_(assign_(out_socket_(O_VECTOR), mapping_def_call_3a("MAPPING_TYPE_VECTOR"))))


class NormalMapping extends BlenderMapping:
	
	func evaluation() -> GSLEvaluation:
		return eval_(super(), glsl_fragment_(assign_(out_socket_(O_VECTOR), mapping_def_call_3a("MAPPING_TYPE_NORMAL"))))

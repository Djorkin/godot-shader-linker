@tool
extends BlenderModule
class_name BlenderMapping

enum MappingType { POINT, TEXTURE, VECTOR, NORMAL }

const I_VECTOR: StringName = &"Vector"
const I_LOCATION: StringName = &"Location"
const I_ROTATION: StringName = &"Rotation"
const I_SCALE: StringName = &"Scale"

const O_VECTOR: StringName = &"Vector"

const P_MAPPING_TYPE: StringName = &"MappingType"


func parameters() -> Array[GSLParameter]:
	return [param_(P_MAPPING_TYPE, MappingType.POINT)]


func interface() -> GSLNodeInterface:
	
	return interface_(
		input_(Type.VEC3, I_VECTOR, Vector3.ZERO),
		input_(Type.VEC3, I_LOCATION, Vector3.ZERO),
		input_(Type.VEC3, I_ROTATION, Vector3.ZERO),
		input_(Type.VEC3, I_SCALE, Vector3.ONE),
		output_(Type.VEC3, O_VECTOR)
	)


func setup_sources() -> void:
	super()
	var rotation := in_socket_(I_ROTATION)
	rotation.when_unlinked_(call_(txtin_("radians"), [rotation.source]))


func evaluation() -> GSLEvaluation:
	var vector := in_socket_(I_VECTOR)
	var location := in_socket_(I_LOCATION)
	var rotation := in_socket_(I_ROTATION)
	var scale := in_socket_(I_SCALE)
	
	var expression: RefCall
	
	match get_param(P_MAPPING_TYPE):
		MappingType.TEXTURE:
			expression = call_(txtin_("MAPPING_TYPE_TEXTURE"), [vector, location, rotation, scale])
		MappingType.VECTOR:
			expression = call_(txtin_("MAPPING_TYPE_VECTOR"), [vector, rotation, scale])
		MappingType.NORMAL:
			expression = call_(txtin_("MAPPING_TYPE_NORMAL"), [vector, rotation, scale])
		_:
			expression = call_(txtin_("MAPPING_TYPE_POINT"), [vector, location, rotation, scale])
	
	return eval_(
		inc_("MAPPING"),
		glsl_fragment_(assign_(out_socket_(O_VECTOR), expression))
	)

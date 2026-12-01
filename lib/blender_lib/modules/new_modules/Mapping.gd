@tool
extends GLSLModule
class_name BlenderMapping

enum MappingType {POINT, TEXTURE, VECTOR, NORMAL}

const I_VECTOR: StringName = &"Vector"
const I_LOCATION: StringName = &"Location"
const I_ROTATION: StringName = &"Rotation"
const I_SCALE: StringName = &"Scale"

const O_VECTOR: StringName = &"Vector"

const P_MAPPING_TYPE: StringName = &"MappingType"


func node_interface():
	create_in_socket(uniform_(GSLDefinition.Type.VEC3, I_VECTOR, Vector3.ZERO))
	create_in_socket(uniform_(GSLDefinition.Type.VEC3, I_LOCATION, Vector3.ZERO))
	create_in_socket(uniform_(GSLDefinition.Type.VEC3, I_ROTATION, Vector3.ZERO))
	create_in_socket(uniform_(GSLDefinition.Type.VEC3, I_SCALE, Vector3.ONE))
	create_out_socket(local_var_(GSLDefinition.Type.VEC3, O_VECTOR)) 
	
	register_fragment_(uniform_(GSLDefinition.Type.INT, P_MAPPING_TYPE, MappingType.POINT)
		.hint_(GLSLUniform.Hint.ENUM, ["Point","Texture","Vector","Normal"]))


func eval_graph():
	inc_("MAPPING") 
	
	var mapping_type := param_(P_MAPPING_TYPE)
	var vector := in_socket_(I_VECTOR)
	var location := in_socket_(I_LOCATION)
	var rotation := in_socket_(I_ROTATION)
	var scale := in_socket_(I_SCALE)
	
	glsl_fragment_(
		assign_(out_socket_(O_VECTOR), 
			call_("apply_mapping",
				[
				mapping_type,
				vector,
				location,
				rotation.when_unlinked_(call_("radians", [rotation])),
				scale,
				]
			)
		)
	)

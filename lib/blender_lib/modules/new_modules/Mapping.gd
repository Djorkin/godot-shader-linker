@tool
extends GLSLModule

enum MappingType {POINT, TEXTURE, VECTOR, NORMAL}

const I_VECTOR: StringName = &"Vector"
const I_LOCATION: StringName = &"Location"
const I_ROTATION: StringName = &"Rotation"
const I_SCALE: StringName = &"Scale"

const O_VECTOR: StringName = &"Vector"

const P_MAPPING_TYPE: StringName = &"MappingType"


func graph_interface():
	set_node_name("Mapping")
	create_in_socket(I_VECTOR, Socket.Type.VEC3, Vector3.ZERO)
	create_in_socket(I_LOCATION, Socket.Type.VEC3, Vector3.ZERO)
	create_in_socket(I_ROTATION, Socket.Type.VEC3, Vector3.ZERO)
	create_in_socket(I_SCALE, Socket.Type.VEC3, Vector3.ONE)
	create_out_socket(O_VECTOR, Socket.Type.VEC3)


func build():
	inc_("MAPPING")
	
	register_fragment_(uniform_(Socket.Type.INT, P_MAPPING_TYPE, MappingType.POINT)
		.hint_(GLSLUniform.Hint.ENUM, ["Point","Texture","Vector","Normal"]))
	
	var mapping := call_("apply_mapping").bind_args(
		[
		param_(P_MAPPING_TYPE),
		in_socket_(I_VECTOR),
		in_socket_(I_LOCATION), 
		#in_socket_(I_ROTATION).if_not_active(call_("radians").bind_args(in_socket_(I_ROTATION))),
		in_socket_(I_ROTATION),
		in_socket_(I_SCALE), 
		]
	)
	
	fragment_(
		assign_(out_socket_(O_VECTOR), mapping)
	)


func is_root_node() -> bool: # Временный тест хак
	return true

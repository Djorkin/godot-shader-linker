@tool
extends GLSLModule

enum MappingType {POINT, TEXTURE, VECTOR, NORMAL}

const I_VECTOR: String = "Vector"
const I_LOCATION: String = "Location"
const I_ROTATION: String = "Rotation"
const I_SCALE: String = "Scale"

const O_VECTOR: String = "Vector"

const PARAM_MAPPING_TYPE: String = "MappingType"


func interface():
	set_node_name("Mapping")
	create_socket(InputSocket.new(I_VECTOR, Socket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new(I_LOCATION, Socket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new(I_ROTATION, Socket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new(I_SCALE, Socket.Type.VEC3, Vector3.ONE))
	create_socket(OutputSocket.new(O_VECTOR, Socket.Type.VEC3))


func build():
	inc_("MAPPING")
	
	register_fragment_(uniform_(Socket.Type.INT, PARAM_MAPPING_TYPE, MappingType.POINT)
		.hint_(GLSLUniform.Hint.ENUM, ["Point","Texture","Vector","Normal"]))
	
	var mapping := call_("apply_mapping").bind_args(
		[
		param_(PARAM_MAPPING_TYPE),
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

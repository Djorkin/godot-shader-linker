@tool
extends BlenderModule
class_name BlenderMix

enum DataType { FLOAT_TYPE, VECTOR_TYPE, COLOR_TYPE }
enum VectorFactorMode { UNIFORM, NON_UNIFORM }

const BLEND_FUNCTIONS := [
	"blend", "dark", "mul", "burn", "light",
	"screen", "dodge", "add", "overlay",
	"soft", "linear", "diff", "exclusion",
	"sub", "div", "hue", "sat", "color", "val"
]


func parameters() -> Array[GSLParameter]:
	return [
		param_(&"DataType", DataType.COLOR_TYPE),
		param_(&"BlendType", 0),
		param_(&"ClampResult", false),
		param_(&"ClampFactor", false),
		param_(&"VectorFactorMode", VectorFactorMode.UNIFORM)
	]


func interface() -> GSLNodeInterface:
	var factor := input_(Type.FLOAT, &"Factor", 0.5)
	var type := Type.FLOAT
	var initial: Variant = 0.0
	var semantic := GSLDefinition.Semantic.NONE
	
	match get_param(&"DataType"):
		
		DataType.COLOR_TYPE:
			type = Type.VEC4
			initial = Vector4(0.5, 0.5, 0.5, 1.0)
			semantic = GSLDefinition.Semantic.COLOR
		
		DataType.VECTOR_TYPE:
			type = Type.VEC3
			initial = Vector3(0.5, 0.5, 0.5)
			
			if get_param(&"VectorFactorMode") == VectorFactorMode.NON_UNIFORM:
				factor = input_(Type.VEC3, &"NonUniformFactor", initial)
	
	return interface_(
		factor,
		input_(type, &"A", initial, semantic),
		input_(type, &"B", initial, semantic),
		output_(Type.FLOAT, &"Value"),
		output_(Type.VEC3, &"Vector"),
		output_(Type.VEC4, &"Color", GSLDefinition.Semantic.COLOR)
	)


func setup_sources() -> void:
	super()
	
	if node_interface.get_input_socket_by_index(0).type == Type.FLOAT:
		(node_interface.get_input_socket_by_index(0).source as GLSLUniform).hint_(GLSLUniform.Hint.RANGE, [0, 1])
	
	if get_param(&"DataType") == DataType.COLOR_TYPE:
		
		for socket in [in_socket_(&"A"), in_socket_(&"B")]:
			var color := socket.source as GLSLUniform
			
			if color.value is Vector3:
				color.value = Vector4(color.value.x, color.value.y, color.value.z, 1.0)
			
			color.hint_(GLSLUniform.Hint.SOURCE_COLOR)


func evaluation() -> GSLEvaluation:
	var a := in_socket_(&"A")
	var b := in_socket_(&"B")
	var factor: GSLFragment = node_interface.get_input_socket_by_index(0)
	
	if get_param(&"DataType") == DataType.COLOR_TYPE:
		if get_param(&"ClampFactor"):
			factor = call_(txtin_("clamp"), [factor, txtin_("0.0"), txtin_("1.0")])
		
		var mode: int = get_param(&"BlendType")
		if mode < 0 or mode >= BLEND_FUNCTIONS.size():
			mode = 0
		
		var rgb := call_(txtin_("node_mix_" + BLEND_FUNCTIONS[mode]), [factor, access_(a, &"rgb"), access_(b, &"rgb")])
		
		if get_param(&"ClampResult"):
			rgb = call_(txtin_("node_mix_clamp"), [rgb])
		
		return eval_(
			inc_("COLOR_CONVERSIONS"), inc_("MIX_MODES"),
			fragment_output_(&"Color", call_(txtin_("vec4"), [rgb, txtin_("1.0")]))
		)
	
	var vector := a.type == Type.VEC3
	var function := "mix_float"
	
	if vector:
		function = "mix_vector_non_uniform" if node_interface.get_input_socket_by_index(0).type == Type.VEC3 else "mix_vector"
	
	var result := local_var_(a.type, &"Mixed")
	var clamp_factor := txtin_("true" if get_param(&"ClampFactor") else "false")
	
	return on_output_([out_socket_(&"Color"), out_socket_(&"Vector"), out_socket_(&"Value")],
		inc_("MIX_FUNCTIONS"),
		glsl_fragment_(assign_(result, call_(txtin_(function), [clamp_factor, factor, a, b]))),
		fragment_output_(&"Color", call_(txtin_("vec4"), [call_(txtin_("vec3"), [result]), txtin_("1.0")])),
		fragment_output_(&"Vector", call_(txtin_("vec3"), [result])),
		fragment_output_(&"Value", call_(txtin_("dot"), [result, txtin_("vec3(1.0 / 3.0)")]) if vector else result)
	)

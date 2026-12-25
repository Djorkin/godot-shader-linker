@tool
extends BlenderModule
class_name BlenderMapRange

enum DataType { FLOAT, VECTOR }
enum Mode { LINEAR, STEPPED, SMOOTHSTEP, SMOOTHERSTEP }


func parameters() -> Array[GSLParameter]:
	return [param_(&"DataType", DataType.FLOAT), param_(&"Mode", Mode.LINEAR), param_(&"Clamp", true)]


func interface() -> GSLNodeInterface:
	var vector: bool = get_param(&"DataType") == DataType.VECTOR
	var type := Type.VEC3 if vector else Type.FLOAT
	var zero: Variant = Vector3.ZERO if vector else 0.0
	var one: Variant = Vector3.ONE if vector else 1.0
	
	var sockets: Array[GSLSocket] = [
		input_(type, &"Vector" if vector else &"Value", zero),
		input_(type, &"From Min", zero),
		input_(type, &"From Max", one),
		input_(type, &"To Min", zero),
		input_(type, &"To Max", one)
	]
	
	if get_param(&"Mode") == Mode.STEPPED:
		sockets.append(input_(type, &"Steps", one * 4.0))
	
	sockets.append(output_(type, &"Result"))
	
	return GSLNodeInterface.new(sockets)


func evaluation() -> GSLEvaluation:
	var t := local_var_(out_socket_(&"Result").type, &"RangeFactor")
	
	var factor: GSLFragment = call_(txtin_("safe_divide"), [
		sub_(node_interface.get_input_socket_by_index(0), in_socket_(&"From Min")),
		sub_(in_socket_(&"From Max"), in_socket_(&"From Min"))
	])
	
	if get_param(&"Clamp"):
		factor = call_(txtin_("saturate"), [factor])
	
	return on_output_([out_socket_(&"Result")],
		inc_("MATH"),
		glsl_fragment_(
			assign_(t, factor),
			assign_(out_socket_(&"Result"), call_(txtin_("mix"), [
				in_socket_(&"To Min"), in_socket_(&"To Max"), interpolate_(t)
			]))
		)
	)


func interpolate_(t: GSLFragment) -> GSLFragment:
	
	match get_param(&"Mode"):
		Mode.STEPPED:
			var intervals := sub_(call_(txtin_("max"), [in_socket_(&"Steps"), txtin_("1.0")]), txtin_("1.0"))
			return div_(call_(txtin_("round"), [mul_(t, intervals)]), call_(txtin_("max"), [intervals, txtin_("1.0")]))
		Mode.SMOOTHSTEP:
			return call_(txtin_("smoothstep"), [txtin_("0.0"), txtin_("1.0"), t])
		Mode.SMOOTHERSTEP:
			var polynomial := add_(mul_(t, sub_(mul_(t, txtin_("6.0")), txtin_("15.0"))), txtin_("10.0"))
			return mul_(mul_(mul_(t, t), t), polynomial)
	
	return t

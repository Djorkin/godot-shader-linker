@tool
extends BlenderModule
class_name BlenderMath

enum Operation {
	ADD,
	SUBTRACT,
	MULTIPLY,
	DIVIDE,
	MULTIPLY_ADD,
	POWER,
	LOGARITHM,
	SQRT,
	INVERSE_SQRT,
	ABSOLUTE,
	EXPONENT,
	SINE,
	COSINE,
	TANGENT,
	FLOOR,
	CEIL,
	FRACT,
	MINIMUM,
	MAXIMUM,
	LESS_THAN,
	GREATER_THAN,
	SIGN,
	MODULO,
	TRUNCATED_MODULO,
	FLOORED_MODULO,
	WRAP,
	SNAP,
	PINGPONG,
	ATAN2,
	COMPARE,
	ROUND,
	TRUNCATE,
	SMOOTH_MINIMUM,
	SMOOTH_MAXIMUM,
	ARCSINE,
	ARCCOSINE,
	ARCTANGENT,
	HYPERBOLIC_SINE,
	HYPERBOLIC_COSINE,
	HYPERBOLIC_TANGENT,
	TO_RADIANS,
	TO_DEGREES,
}

const UNARY := {
	Operation.ABSOLUTE: "abs", Operation.EXPONENT: "exp",
	Operation.SINE: "sin", Operation.COSINE: "cos", Operation.TANGENT: "tan",
	Operation.FLOOR: "floor", Operation.CEIL: "ceil", Operation.FRACT: "fract",
	Operation.ROUND: "round", Operation.TRUNCATE: "trunc", Operation.SIGN: "sign",
	Operation.ARCSINE: "asin", Operation.ARCCOSINE: "acos", Operation.ARCTANGENT: "atan",
	Operation.HYPERBOLIC_SINE: "sinh", Operation.HYPERBOLIC_COSINE: "cosh", Operation.HYPERBOLIC_TANGENT: "tanh",
	Operation.TO_RADIANS: "radians", Operation.TO_DEGREES: "degrees"
}


func parameters() -> Array[GSLParameter]:
	return [param_(&"Operation", Operation.ADD), param_(&"UseClamp", false), param_(&"ClampResult", false)]


func interface() -> GSLNodeInterface:
	var op: int = get_param(&"Operation")
	var a := input_(Type.FLOAT, &"A", 0.0)
	var result := output_(Type.FLOAT, &"Value")
	
	if op in UNARY or op in [Operation.LOGARITHM, Operation.SQRT, Operation.INVERSE_SQRT]:
		return interface_(a, result)
	
	var b := input_(Type.FLOAT, &"B", 0.0)
	
	match op:
		Operation.MULTIPLY_ADD:
			return interface_(a, b, input_(Type.FLOAT, &"C", 0.0), result)
		Operation.COMPARE:
			return interface_(a, b, input_(Type.FLOAT, &"C", 0.001), result)
		Operation.WRAP, Operation.SMOOTH_MINIMUM, Operation.SMOOTH_MAXIMUM:
			return interface_(a, b, input_(Type.FLOAT, &"C", 1.0), result)
	
	return interface_(a, b, result)


func evaluation() -> GSLEvaluation:
	var result := expression(get_param(&"Operation"), in_socket_(&"A"), in_socket_(&"B"), in_socket_(&"C"))
	
	if get_param(&"UseClamp") or get_param(&"ClampResult"):
		result = call_(txtin_("saturate"), [result])
	
	return eval_(inc_("MATH"), fragment_output_(&"Value", result))


func expression(op: int, a: InputSocket, b: InputSocket, c: InputSocket) -> GSLFragment:
	if op in UNARY:
		return call_(txtin_(UNARY[op]), [a])
	
	match op:
		Operation.ADD: return add_(a, b)
		Operation.SUBTRACT: return sub_(a, b)
		Operation.MULTIPLY: return mul_(a, b)
		Operation.DIVIDE: return call_(txtin_("safe_divide"), [a, b])
		Operation.MULTIPLY_ADD: return add_(mul_(a, b), c)
		Operation.POWER: return call_(txtin_("compatible_pow"), [a, b])
		Operation.LOGARITHM: return call_(txtin_("log"), [call_(txtin_("max"), [a, txtin_("1e-8")])])
		Operation.SQRT: return call_(txtin_("sqrt"), [call_(txtin_("max"), [a, txtin_("0.0")])])
		Operation.INVERSE_SQRT: return call_(txtin_("inversesqrt"), [call_(txtin_("max"), [a, txtin_("1e-8")])])
		Operation.MINIMUM: return call_(txtin_("min"), [a, b])
		Operation.MAXIMUM: return call_(txtin_("max"), [a, b])
		Operation.LESS_THAN: return call_(txtin_("float"), [lt_(a, b)])
		Operation.GREATER_THAN: return call_(txtin_("float"), [gt_(a, b)])
		Operation.COMPARE: return call_(txtin_("float"), [le_(call_(txtin_("abs"), [sub_(a, b)]), call_(txtin_("abs"), [c]))])
		Operation.MODULO, Operation.FLOORED_MODULO: return call_(txtin_("compatible_mod"), [a, b])
		Operation.TRUNCATED_MODULO: return sub_(a, mul_(b, call_(txtin_("trunc"), [call_(txtin_("safe_divide"), [a, b])])))
		Operation.WRAP: return call_(txtin_("wrap"), [a, b, c])
		Operation.SNAP: return mul_(call_(txtin_("floor"), [call_(txtin_("safe_divide"), [a, b])]), b)
		Operation.PINGPONG:
			var span := call_(txtin_("abs"), [b])
			var phase := call_(txtin_("compatible_mod"), [a, mul_(txtin_("2.0"), span)])
			return sub_(span, call_(txtin_("abs"), [sub_(phase, span)]))
		Operation.ATAN2: return call_(txtin_("atan"), [a, b])
		Operation.SMOOTH_MINIMUM, Operation.SMOOTH_MAXIMUM:
			var width := call_(txtin_("abs"), [c])
			var delta := call_(txtin_("max"), [sub_(width, call_(txtin_("abs"), [sub_(a, b)])), txtin_("0.0")])
			var offset := div_(mul_(delta, delta), mul_(txtin_("4.0"), call_(txtin_("max"), [width, txtin_("1e-8")])))
			if op == Operation.SMOOTH_MINIMUM:
				return sub_(call_(txtin_("min"), [a, b]), offset)
			return add_(call_(txtin_("max"), [a, b]), offset)
	
	return a

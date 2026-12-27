@tool
extends BlenderModule
class_name BlenderVectorMath

enum Operation {
	ADD,
	SUBTRACT,
	MULTIPLY,
	DIVIDE,
	MULTIPLY_ADD,
	CROSS_PRODUCT,
	PROJECT,
	REFLECT,
	REFRACT,
	FACEFORWARD,
	DOT_PRODUCT,
	DISTANCE,
	LENGTH,
	SCALE,
	NORMALIZE,
	ABSOLUTE,
	POWER,
	SIGN,
	MINIMUM,
	MAXIMUM,
	FLOOR,
	CEIL,
	FRACTION,
	MODULO,
	WRAP,
	SNAP,
	SINE,
	COSINE,
	TANGENT,
}

const UNARY := {
	Operation.NORMALIZE: "safe_normalize", Operation.LENGTH: "length", Operation.ABSOLUTE: "abs",
	Operation.SIGN: "sign", Operation.FLOOR: "floor", Operation.CEIL: "ceil", Operation.FRACTION: "fract",
	Operation.SINE: "sin", Operation.COSINE: "cos", Operation.TANGENT: "tan"
}


func parameters() -> Array[GSLParameter]:
	return [param_(&"Operation", Operation.ADD)]


func interface() -> GSLNodeInterface:
	var op: int = get_param(&"Operation")
	var a := input_(Type.VEC3, &"A", Vector3.ZERO)
	var vector := output_(Type.VEC3, &"Vector")
	var value := output_(Type.FLOAT, &"Value")
	
	if op in UNARY:
		return interface_(a, vector, value)
	
	if op == Operation.SCALE:
		return interface_(a, input_(Type.FLOAT, &"B", 1.0), vector, value)
	
	var b := input_(Type.VEC3, &"B", Vector3.ONE if op == Operation.WRAP else Vector3.ZERO)
	
	match op:
		Operation.REFRACT:
			return interface_(a, b, input_(Type.FLOAT, &"C", 1.45), vector, value)
		Operation.FACEFORWARD:
			return interface_(a, b, input_(Type.VEC3, &"C", Vector3.BACK), vector, value)
		Operation.MULTIPLY_ADD, Operation.WRAP:
			return interface_(a, b, input_(Type.VEC3, &"C", Vector3.ZERO), vector, value)
	
	return interface_(a, b, vector, value)


func evaluation() -> GSLEvaluation:
	var op: int = get_param(&"Operation")
	var scalar := op in [Operation.LENGTH, Operation.DISTANCE, Operation.DOT_PRODUCT]
	
	return eval_(
		inc_("MATH"),
		fragment_output_(&"Value" if scalar else &"Vector",
			expression(op, in_socket_(&"A"), in_socket_(&"B"), in_socket_(&"C")))
	)


func expression(op: int, a: InputSocket, b: InputSocket, c: InputSocket) -> GSLFragment:
	if op in UNARY:
		return call_(txtin_(UNARY[op]), [a])
	
	match op:
		Operation.ADD: return add_(a, b)
		Operation.SUBTRACT: return sub_(a, b)
		Operation.MULTIPLY, Operation.SCALE: return mul_(a, b)
		Operation.DIVIDE: return call_(txtin_("safe_divide"), [a, b])
		Operation.MULTIPLY_ADD: return add_(mul_(a, b), c)
		Operation.CROSS_PRODUCT: return call_(txtin_("cross"), [a, b])
		Operation.PROJECT: return mul_(div_(call_(txtin_("dot"), [a, b]), call_(txtin_("max"), [call_(txtin_("dot"), [b, b]), txtin_("1e-8")])), b)
		Operation.REFLECT: return call_(txtin_("reflect"), [a, call_(txtin_("safe_normalize"), [b])])
		Operation.REFRACT: return call_(txtin_("refract"), [a, call_(txtin_("safe_normalize"), [b]), c])
		Operation.FACEFORWARD: return call_(txtin_("faceforward"), [a, b, c])
		Operation.DOT_PRODUCT: return call_(txtin_("dot"), [a, b])
		Operation.DISTANCE: return call_(txtin_("distance"), [a, b])
		Operation.POWER: return call_(txtin_("compatible_pow"), [a, b])
		Operation.MINIMUM: return call_(txtin_("min"), [a, b])
		Operation.MAXIMUM: return call_(txtin_("max"), [a, b])
		Operation.MODULO: return call_(txtin_("compatible_mod"), [a, b])
		Operation.WRAP: return call_(txtin_("wrap"), [a, b, c])
		Operation.SNAP: return mul_(call_(txtin_("floor"), [call_(txtin_("safe_divide"), [a, b])]), b)
	
	return a

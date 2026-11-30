@tool
extends GLSLModule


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

var operation: int = Operation.ADD


func setup() -> void:
	set_node_name("Vector Math")
	
	create_socket(InputSocket.new("A", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
	
	var op := int(operation)
	var unary_ops := PackedInt32Array([
		Operation.NORMALIZE,
		Operation.LENGTH,
		Operation.ABSOLUTE,
		Operation.SIGN,
		Operation.FLOOR,
		Operation.CEIL,
		Operation.FRACTION,
		Operation.SINE,
		Operation.COSINE,
		Operation.TANGENT,
	])
	var ternary_ops := PackedInt32Array([
		Operation.MULTIPLY_ADD,
		Operation.REFRACT,
		Operation.FACEFORWARD,
		Operation.WRAP,
	])
	
	if op in unary_ops:
		pass
	elif op == Operation.SCALE:
		create_socket(InputSocket.new("B", GSLSocket.Type.FLOAT, 1.0))
	elif op in [
		Operation.ADD,
		Operation.SUBTRACT,
		Operation.MULTIPLY,
		Operation.DIVIDE,
		Operation.CROSS_PRODUCT,
		Operation.PROJECT,
		Operation.REFLECT,
		Operation.REFRACT,
		Operation.DOT_PRODUCT,
		Operation.DISTANCE,
		Operation.MINIMUM,
		Operation.MAXIMUM,
		Operation.MODULO,
		Operation.POWER,
		Operation.SNAP,
	]:
		create_socket(InputSocket.new("B", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
	elif op in ternary_ops:
		match op:
			Operation.REFRACT:
				create_socket(InputSocket.new("B", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
				create_socket(InputSocket.new("C", GSLSocket.Type.FLOAT, 1.45))
			Operation.FACEFORWARD:
				create_socket(InputSocket.new("B", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
				create_socket(InputSocket.new("C", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 1.0)))
			Operation.MULTIPLY_ADD:
				create_socket(InputSocket.new("B", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
				create_socket(InputSocket.new("C", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
			Operation.WRAP:
				create_socket(InputSocket.new("B", GSLSocket.Type.VEC3, Vector3(1.0, 1.0, 1.0)))
				create_socket(InputSocket.new("C", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
			_:
				pass
	
	create_socket(OutputSocket.new("Vector", GSLSocket.Type.VEC3))
	create_socket(OutputSocket.new("Value", GSLSocket.Type.FLOAT))
	
	request_inc("MATH")
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"operation",
			operation,
			GLSLUniform.Hint.ENUM,
			[
				"Add","Subtract","Multiply","Divide","Multiply Add","Cross Product","Project","Reflect","Refract","Faceforward","Dot Product","Distance","Length","Scale","Normalize","Absolute","Power","Sign","Minimum","Maximum","Floor","Ceil","Fraction","Modulo","Wrap","Snap","Sine","Cosine","Tangent"
			]
		)
	)
	
	var vec_expr := get_vec_expr()
	var val_expr := get_val_expr()
	
	if vec_expr != "":
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
				"""
				// {node}: {uid}
				vec3 {local_var} = %s;
				"""
				% vec_expr
			).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
		)
	
	if val_expr != "":
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
				"""
				// {node}: {uid}
				float {local_var} = %s;
				"""
				% val_expr
			).bind_to_socket(SocketBind.ANY_SOCKET, true, 1)
		)


func get_vec_expr() -> String:
	match int(operation):
		Operation.ADD:
			return "(({a}) + ({b}))"
		Operation.SUBTRACT:
			return "(({a}) - ({b}))"
		Operation.MULTIPLY:
			return "(({a}) * ({b}))"
		Operation.DIVIDE:
			return "safe_divide(({a}), ({b}))"
		Operation.MULTIPLY_ADD:
			return "(({a}) * ({b}) + ({c}))"
		Operation.CROSS_PRODUCT:
			return "cross(({a}), ({b}))"
		Operation.PROJECT:
			return "((dot({a},{b}) / max(dot({b},{b}), 1e-8)) * ({b}))"
		Operation.REFLECT:
			return "reflect(({a}), safe_normalize({b}))"
		Operation.REFRACT:
			return "refract(({a}), safe_normalize({b}), ({c}))"
		Operation.FACEFORWARD:
			return "faceforward(({a}), ({b}), ({c}))"
		Operation.SCALE:
			return "(({a}) * vec3({b}))"
		Operation.NORMALIZE:
			return "safe_normalize({a})"
		Operation.ABSOLUTE:
			return "abs({a})"
		Operation.POWER:
			return "compatible_pow(({a}), ({b}))"
		Operation.SIGN:
			return "sign({a})"
		Operation.MINIMUM:
			return "min(({a}), ({b}))"
		Operation.MAXIMUM:
			return "max(({a}), ({b}))"
		Operation.FLOOR:
			return "floor({a})"
		Operation.CEIL:
			return "ceil({a})"
		Operation.FRACTION:
			return "fract({a})"
		Operation.MODULO:
			return "compatible_mod(({a}), ({b}))"
		Operation.WRAP:
			return "wrap(({a}), ({b}), ({c}))"
		Operation.SNAP:
			return "(floor(safe_divide(({a}), ({b}))) * ({b}))"
		Operation.SINE:
			return "sin({a})"
		Operation.COSINE:
			return "cos({a})"
		Operation.TANGENT:
			return "tan({a})"
		_:
			return ""


func get_val_expr() -> String:
	match int(operation):
		Operation.DOT_PRODUCT:
			return "dot(({a}), ({b}))"
		Operation.DISTANCE:
			return "distance(({a}), ({b}))"
		Operation.LENGTH:
			return "length({a})"
		_:
			return ""


func set_uniform_override(name: String, value) -> void:
	if name == "operation":
		var new_op := int(value)
		if new_op != operation:
			operation = new_op
			need_rebuild()
		super.set_uniform_override(name, new_op)
		return
	
	if name == "b" and int(operation) == Operation.SCALE:
		super.set_uniform_override(name, float(value))
		return
	
	if name == "c" and int(operation) == Operation.REFRACT:
		super.set_uniform_override(name, float(value))
		return
	
	super.set_uniform_override(name, value)


func rebuild() -> void:
	super.rebuild()

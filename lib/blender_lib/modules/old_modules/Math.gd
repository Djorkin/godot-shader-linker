@tool
extends GLSLModule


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

var operation: int = Operation.ADD
var clamp_result: bool = false


func setup() -> void:
	set_node_name("Math")
	
	create_socket(InputSocket.new("A", GSLSocket.Type.FLOAT, 0.0))
	create_socket(InputSocket.new("B", GSLSocket.Type.FLOAT, 0.0))
	
	var needs_c := false
	var c_default := 0.0
	
	match operation:
		Operation.MULTIPLY_ADD:
			needs_c = true
			c_default = 0.0
		Operation.COMPARE:
			needs_c = true
			c_default = 0.001
		Operation.WRAP:
			needs_c = true
			c_default = 1.0
			get_input_sockets()[1] = InputSocket.new("B", GSLSocket.Type.FLOAT, 0.0)
		Operation.SMOOTH_MINIMUM, Operation.SMOOTH_MAXIMUM:
			needs_c = true
			c_default = 1.0
		_:
			pass
	
	if needs_c:
		create_socket(InputSocket.new("C", GSLSocket.Type.FLOAT, c_default))
	
	create_socket(OutputSocket.new("Value", GSLSocket.Type.FLOAT)) # 0
	
	request_inc("MATH")
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"operation",
			operation,
			GLSLUniform.Hint.ENUM,
			[
				"Add",
				"Subtract",
				"Multiply",
				"Divide",
				"Multiply Add",
				"Power",
				"Logarithm",
				"Square Root",
				"Inverse Square Root",
				"Absolute",
				"Exponent",
				"Sine",
				"Cosine",
				"Tangent",
				"Floor",
				"Ceil",
				"Fract",
				"Minimum",
				"Maximum",
				"Less Than",
				"Greater Than",
				"Sign",
				"Modulo",
				"Truncated Modulo",
				"Floored Modulo",
				"Wrap",
				"Snap",
				"PingPong",
				"Arctan2",
				"Compare",
				"Round",
				"Truncate",
				"Smooth Minimum",
				"Smooth Maximum",
				"Arcsine",
				"Arccosine",
				"Arctangent",
				"Hyperbolic Sine",
				"Hyperbolic Cosine",
				"Hyperbolic Tangent",
				"To Radians",
				"To Degrees"
			]
		)
	)
	request_uniform(GLSLUniform.new(GSLSocket.Type.BOOL, "clamp_result", clamp_result))
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	float {local_var} = %s;
	{local_var} = {clamp_result} ? clamp({local_var}, 0.0, 1.0) : {local_var};
	""" % get_expr("{a}", "{b}", "{c}")
		).bind_to_socket(SocketBind.ANY_SOCKET, false, 0)
	)


func get_expr(a: String, b: String, c: String = "0.0") -> String:
	match int(operation):
		Operation.ADD:
			return "(%s + %s)" % [a, b]
		Operation.SUBTRACT:
			return "(%s - %s)" % [a, b]
		Operation.MULTIPLY:
			return "(%s * %s)" % [a, b]
		Operation.DIVIDE:
			return "safe_divide(%s, %s)" % [a, b]
		Operation.MULTIPLY_ADD:
			return "((%s * %s) + %s)" % [a, b, c]
		Operation.POWER:
			return "compatible_pow(%s, %s)" % [a, b]
		Operation.LOGARITHM:
			return "log(max(%s, 1e-8))" % [a]
		Operation.SQRT:
			return "sqrt(max(%s, 0.0))" % [a]
		Operation.INVERSE_SQRT:
			return "inversesqrt(max(%s, 1e-8))" % [a]
		Operation.ABSOLUTE:
			return "abs(%s)" % [a]
		Operation.EXPONENT:
			return "exp(%s)" % [a]
		# Trigonometric (одноарг.)
		Operation.SINE:
			return "sin(%s)" % [a]
		Operation.COSINE:
			return "cos(%s)" % [a]
		Operation.TANGENT:
			return "tan(%s)" % [a]
		# Rounding
		Operation.ROUND:
			return "round(%s)" % [a]
		Operation.FLOOR:
			return "floor(%s)" % [a]
		Operation.CEIL:
			return "ceil(%s)" % [a]
		Operation.TRUNCATE:
			return "trunc(%s)" % [a]
		Operation.FRACT:
			return "fract(%s)" % [a]
		# Comparison (2-arg / 3-arg)
		Operation.MINIMUM:
			return "min(%s, %s)" % [a, b]
		Operation.MAXIMUM:
			return "max(%s, %s)" % [a, b]
		Operation.LESS_THAN:
			return "((%s) < (%s) ? 1.0 : 0.0)" % [a, b]
		Operation.GREATER_THAN:
			return "((%s) > (%s) ? 1.0 : 0.0)" % [a, b]
		Operation.SIGN:
			return "sign(%s)" % [a]
		Operation.COMPARE:
			return "(abs((%s) - (%s)) <= abs(%s) ? 1.0 : 0.0)" % [a, b, c]
		Operation.SMOOTH_MINIMUM:
			return "(min(%s, %s) - (max(abs(%s) - abs((%s) - (%s)), 0.0) * max(abs(%s) - abs((%s) - (%s)), 0.0)) / (4.0 * max(abs(%s), 1e-8)))" % [a, b, c, a, b, c, a, b, c, a]
		Operation.SMOOTH_MAXIMUM:
			return "(max(%s, %s) + (max(abs(%s) - abs((%s) - (%s)), 0.0) * max(abs(%s) - abs((%s) - (%s)), 0.0)) / (4.0 * max(abs(%s), 1e-8)))" % [a, b, c, a, b, c, a, b, c, a]
		# Modulo / step-like
		Operation.MODULO:
			return "compatible_mod(%s, %s)" % [a, b]
		Operation.TRUNCATED_MODULO:
			return "((%s) - (%s) * trunc((%s)/max(%s, 1e-8)))" % [a, b, a, b]
		Operation.FLOORED_MODULO:
			return "((%s) - (%s) * floor((%s)/max(%s, 1e-8)))" % [a, b, a, b]
		Operation.WRAP:
			return "wrap((%s), (%s), (%s))" % [a, b, c]
		Operation.SNAP:
			return "((abs(%s) < 1e-8) ? 0.0 : (floor(safe_divide((%s), (%s))) * (%s)))" % [b, a, b, b]
		Operation.PINGPONG:
			return "((abs(%s) < 1e-8) ? 0.0 : (abs(%s) - abs(mod(%s, 2.0*abs(%s)) - abs(%s))))" % [b, b, a, b, b]
		# Angle with two args
		Operation.ATAN2:
			return "atan(%s, %s)" % [a, b]
		# New trigonometric & conversions
		Operation.ARCSINE:
			return "asin(%s)" % [a]
		Operation.ARCCOSINE:
			return "acos(%s)" % [a]
		Operation.ARCTANGENT:
			return "atan(%s)" % [a]
		Operation.HYPERBOLIC_SINE:
			return "(0.5 * (exp(%s) - exp(-(%s))))" % [a, a]
		Operation.HYPERBOLIC_COSINE:
			return "(0.5 * (exp(%s) + exp(-(%s))))" % [a, a]
		Operation.HYPERBOLIC_TANGENT:
			return "((exp(2.0*(%s)) - 1.0) / (exp(2.0*(%s)) + 1.0))" % [a, a]
		Operation.TO_RADIANS:
			return "radians(%s)" % [a]
		Operation.TO_DEGREES:
			return "degrees(%s)" % [a]
		_:
			return String(a)


func set_uniform_override(name: String, value) -> void:
	match name:
		"use_clamp":
			name = "clamp_result"
		"c":
			name = "c"
		_:
			pass
	
	if name == "operation":
		var new_operation := int(value)
		
		if new_operation != operation:
			operation = new_operation
			need_rebuild()
	
	super.set_uniform_override(name, value)

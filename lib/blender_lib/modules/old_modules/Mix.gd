@tool
extends GLSLModule

enum DataType { FLOAT_TYPE, VECTOR_TYPE, COLOR_TYPE }
enum BlendType {
	MIX,
	DARKEN,
	MULTIPLY,
	COLOR_BURN,
	LIGHTEN,
	SCREEN,
	COLOR_DODGE,
	ADD,
	OVERLAY,
	SOFT_LIGHT,
	LINEAR_LIGHT,
	DIFFERENCE,
	EXCLUSION,
	SUBTRACT,
	DIVIDE,
	HUE,
	SATURATION,
	COLOR,
	VALUE
}
enum VectorFactorMode { UNIFORM, NON_UNIFORM }

var mix_data_type: int = DataType.COLOR_TYPE
var mix_blend_type: int = BlendType.MIX
var clamp_result: bool = false
var clamp_factor: bool = false
var vector_factor_mode: int = VectorFactorMode.UNIFORM


func setup() -> void:
	set_node_name("Mix")
	
	match mix_data_type:
		DataType.COLOR_TYPE:
			create_socket(InputSocket.new("Factor", GSLSocket.Type.FLOAT, 0.5).with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1]))
			create_socket(InputSocket.new("A_Color", GSLSocket.Type.VEC4, Vector4(0.5, 0.5, 0.5, 1.0)).with_uniform_hint(GLSLUniform.Hint.SOURCE_COLOR))
			create_socket(InputSocket.new("B_Color", GSLSocket.Type.VEC4, Vector4(0.5, 0.5, 0.5, 1.0)).with_uniform_hint(GLSLUniform.Hint.SOURCE_COLOR))
		DataType.VECTOR_TYPE:
			if vector_factor_mode == VectorFactorMode.UNIFORM:
				create_socket(InputSocket.new("Factor", GSLSocket.Type.FLOAT, 0.5).with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1]))
			else:
				create_socket(InputSocket.new("NonUniformFactor", GSLSocket.Type.VEC3, Vector3(0.5, 0.5, 0.5)))
			create_socket(InputSocket.new("A_Vector", GSLSocket.Type.VEC3, Vector3(0.5, 0.5, 0.5)))
			create_socket(InputSocket.new("B_Vector", GSLSocket.Type.VEC3, Vector3(0.5, 0.5, 0.5)))
		_:
			create_socket(InputSocket.new("Factor", GSLSocket.Type.FLOAT, 0.5).with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1]))
			create_socket(InputSocket.new("A_Float", GSLSocket.Type.FLOAT, 0.0))
			create_socket(InputSocket.new("B_Float", GSLSocket.Type.FLOAT, 0.0))
	
	create_socket(OutputSocket.new("Color", GSLSocket.Type.VEC4))
	create_socket(OutputSocket.new("Vector", GSLSocket.Type.VEC3))
	create_socket(OutputSocket.new("Value", GSLSocket.Type.FLOAT))
	
	if mix_data_type == DataType.COLOR_TYPE:
		request_inc("COLOR_CONVERSIONS")
		request_inc("MIX_MODES")
	else:
		request_inc("MIX_FUNCTIONS")
	
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"mix_data_type",
			mix_data_type,
			GLSLUniform.Hint.ENUM,
			["Float", "Vector", "Color"]
		)
	)
	request_uniform(GLSLUniform.new(GSLSocket.Type.BOOL, "clamp_factor", clamp_factor))
	
	var blend_func := _build_color_blend_func()
	var func_name := _vector_func_name()
	var factor_expr := _factor_expr()
	
	match mix_data_type:
		DataType.COLOR_TYPE:
			request_uniform(
				GLSLUniform.new(
					GSLSocket.Type.INT,
					"mix_blend_type",
					mix_blend_type,
					GLSLUniform.Hint.ENUM,
					["Mix","Darken","Multiply","Color Burn","Lighten","Screen","Color Dodge","Add","Overlay","Soft Light","Linear Light","Difference","Exclusion","Subtract","Divide","Hue","Saturation","Color","Value"]
				)
			)
			request_uniform(GLSLUniform.new(GSLSocket.Type.BOOL, "clamp_result", clamp_result))
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FUNCTIONS,
	"""
	// {node}: {uid}
	vec3 mix_color_{uid}(bool use_cf, bool use_cr, float factor, vec3 a, vec3 b) {{
		float t = use_cf ? clamp(factor, 0.0, 1.0) : factor;
		vec3 res = %s(t, a, b);
		if (use_cr) {{ res = node_mix_clamp(res); }}
		return res;
	}}
	""" % blend_func
				)
			)
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	vec3 res_col_{uid} = mix_color_{uid}({clamp_factor}, {clamp_result}, {factor}, {a_color}.rgb, {b_color}.rgb);
	vec4 {local_var} = vec4(res_col_{uid}, 1.0);
	"""
				).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
			)
		DataType.VECTOR_TYPE:
			request_uniform(
				GLSLUniform.new(
					GSLSocket.Type.INT,
					"vector_factor_mode",
					vector_factor_mode,
					GLSLUniform.Hint.ENUM,
					["Uniform", "Non-Uniform"]
				)
			)
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	vec3 {local_var} = %s({clamp_factor}, %s, {a_vector}, {b_vector});
	""" % [func_name, factor_expr]).bind_to_socket(SocketBind.ANY_SOCKET, true, 1))
			
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	vec3 vec_out_{uid} = %s({clamp_factor}, %s, {a_vector}, {b_vector});
	float {local_var} = ((vec_out_{uid}).x + (vec_out_{uid}).y + (vec_out_{uid}).z) / 3.0;
	""" % [func_name, factor_expr]).bind_to_socket(SocketBind.ANY_SOCKET, true, 2))
			
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
					"""
					// {node}: {uid}
					vec3 vec_out_{uid} = %s({clamp_factor}, %s, {a_vector}, {b_vector});
					vec4 {local_var} = vec4(vec_out_{uid}, 1.0);
					"""
					% [func_name, factor_expr]
				).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
			)
		_:
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	float {local_var} = mix_float({clamp_factor}, {factor}, {a_float}, {b_float});
	""").bind_to_socket(SocketBind.ANY_SOCKET, true, 2)
			)
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	float val_out_{uid} = mix_float({clamp_factor}, {factor}, {a_float}, {b_float});
	vec3 {local_var} = vec3(val_out_{uid});
	""").bind_to_socket(SocketBind.ANY_SOCKET, true, 1)
			)
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	float val_out_{uid} = mix_float({clamp_factor}, {factor}, {a_float}, {b_float});
	vec4 {local_var} = vec4(val_out_{uid}, val_out_{uid}, val_out_{uid}, 1.0);
	""").bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
			)


func _build_color_blend_func() -> String:
	var blend_map := [
		"blend", "dark", "mul", "burn", "light", "screen", "dodge", "add", "overlay",
		"soft", "linear", "diff", "exclusion", "sub", "div", "hue", "sat", "color", "val"
	]
	return "node_mix_%s" % blend_map[int(mix_blend_type)]


func _factor_expr() -> String:
	if mix_data_type == DataType.VECTOR_TYPE and vector_factor_mode != VectorFactorMode.UNIFORM:
		return "{nonuniformfactor}"
	return "{factor}"


func _vector_func_name() -> String:
	if vector_factor_mode != VectorFactorMode.UNIFORM:
		return "mix_vector_non_uniform"
	return "mix_vector"


func set_uniform_override(name: String, value) -> void:
	match name:
		"data_type":
			name = "mix_data_type"
		"blend_type":
			name = "mix_blend_type"
		"a":
			if mix_data_type == DataType.COLOR_TYPE:
				name = "a_color"
			elif mix_data_type == DataType.VECTOR_TYPE:
				name = "a_vector"
			else:
				name = "a_float"
		"b":
			if mix_data_type == DataType.COLOR_TYPE:
				name = "b_color"
			elif mix_data_type == DataType.VECTOR_TYPE:
				name = "b_vector"
			else:
				name = "b_float"
		_:
			pass
	
	if name in ["a_color", "b_color"]:
		if typeof(value) == TYPE_VECTOR3:
			value = Vector4(value.x, value.y, value.z, 1.0)
		elif typeof(value) == TYPE_ARRAY and value.size() == 3:
			value = Vector4(value[0], value[1], value[2], 1.0)
	
	if name == "mix_data_type":
		var new_type := int(value)
		if new_type != mix_data_type:
			mix_data_type = new_type
			need_rebuild()
	elif name == "vector_factor_mode":
		var new_vec_mode := int(value)
		if new_vec_mode != vector_factor_mode:
			vector_factor_mode = new_vec_mode
			need_rebuild()
	elif name == "mix_blend_type":
		mix_blend_type = int(value)
		need_rebuild()
	elif name == "clamp_result":
		clamp_result = bool(value)
	elif name == "clamp_factor":
		clamp_factor = bool(value)
	
	super.set_uniform_override(name, value)


func rebuild() -> void:
	super.rebuild()

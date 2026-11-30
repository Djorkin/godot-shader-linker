@tool
extends GLSLModule


enum DimensionType { D1, D2, D3, D4 }

var dimensions: int = DimensionType.D3


func setup() -> void:
	set_node_name("White Noise")
	
	create_socket(InputSocket.new("Vector", GSLSocket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new("W", GSLSocket.Type.FLOAT, 0.0))
	create_socket(OutputSocket.new("Value", GSLSocket.Type.FLOAT))
	create_socket(OutputSocket.new("Color", GSLSocket.Type.VEC4))
	
	request_inc("COORDS")
	request_inc("TEX_COORD")
	request_inc("BLENDER_HASH")
	
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"dimensions",
			dimensions,
			GLSLUniform.Hint.ENUM,
			["1D", "2D", "3D", "4D"]
		)
	)
	
	if dimensions != DimensionType.D1:
		request_define(
			GLSLDefineRequest.new("NEED_AABB").bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
		request_instance_uniform(
			GLSLInstanceUniformRequest.new(GLSLInstanceUniforms.InstanceUniform.BBOX_MIN).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
		request_instance_uniform(
			GLSLInstanceUniformRequest.new(GLSLInstanceUniforms.InstanceUniform.BBOX_MAX).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
		request_shared_var(
			GLSLSharedVarRequest.new(
				-1,
				GLSLSharedVar.new("wn_generated_%s" % unique_id, GSLSocket.Type.VEC3, GLSLCodeTemplate.Stage.VERTEX)
			).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.VERTEX,
	"""
	// {node}: {uid}
	{wn_generated_%s} = get_generated(VERTEX);
	""" % unique_id
			).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
	
	var vector_expr := "vec3(0.0)"
	if dimensions != DimensionType.D1:
		vector_expr = "{vector}"
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
				_get_fragment_code("{vector}", "{w}")
			).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
		)
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
				_get_fragment_code("{vector}", "{w}")
			).bind_to_socket(SocketBind.ANY_SOCKET, true, 1)
		)
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
				_get_fragment_code("{wn_generated_%s}" % unique_id, "{w}") 
			).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
	else:
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
				_get_fragment_code(vector_expr, "{w}")
			).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
		)
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
				_get_fragment_code(vector_expr, "{w}")
			).bind_to_socket(SocketBind.ANY_SOCKET, true, 1)
		)


func _get_fragment_code(vector_expr: String, w_expr: String) -> String:
	var uid := unique_id
	
	var code := "\n// {node}: {uid}\n"
	match int(dimensions):
		DimensionType.D1:
			code += "float value_%s = hash_float_to_float(%s);\n" % [uid, w_expr]
			code += "vec3 color_rgb_%s = vec3(hash_float_to_float(%s), hash_vec2_to_float(vec2(%s, 1.0)), hash_vec2_to_float(vec2(%s, 2.0)));\n" % [uid, w_expr, w_expr, w_expr]
		DimensionType.D2:
			code += "vec2 v2_%s = %s.xy;\n" % [uid, vector_expr]
			code += "float value_%s = hash_vec2_to_float(v2_%s);\n" % [uid, uid]
			code += "vec3 color_rgb_%s = vec3(hash_vec2_to_float(v2_%s), hash_vec3_to_float(vec3(v2_%s, 1.0)), hash_vec3_to_float(vec3(v2_%s, 2.0)));\n" % [uid, uid, uid, uid]
		DimensionType.D3:
			code += "float value_%s = hash_vec3_to_float(%s);\n" % [uid, vector_expr]
			code += "vec3 color_rgb_%s = hash_vec3_to_vec3(%s);\n" % [uid, vector_expr]
		_:
			code += "vec4 v4_%s = vec4(%s, %s);\n" % [uid, vector_expr, w_expr]
			code += "float value_%s = hash_vec4_to_float(v4_%s);\n" % [uid, uid]
			code += "vec3 color_rgb_%s = hash_vec4_to_vec4(v4_%s).rgb;\n" % [uid, uid]
	
	code += "float output_%s_value = value_%s;\n" % [uid, uid]
	code += "vec4 output_%s_color = vec4(color_rgb_%s, 1.0);\n" % [uid, uid]
	return code


func set_uniform_override(name: String, value) -> void:
	if name == "dimensions":
		var new_dimensions := int(value)
		if new_dimensions != dimensions:
			dimensions = new_dimensions
			need_rebuild()
		super.set_uniform_override(name, new_dimensions)
		return
	
	super.set_uniform_override(name, value)

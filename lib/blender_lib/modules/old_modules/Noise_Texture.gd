@tool
extends GLSLModule


enum DimensionType { D1, D2, D3, D4 }
enum FractalType {
	MULTIFRACTAL,
	RIDGED_MULTIFRACTAL,
	HYBRID_MULTIFRACTAL,
	FBM,
	HETERO_TERRAIN
}

var dimensions: int = DimensionType.D3
var fractal_type: int = FractalType.FBM
var normalize: bool = true


func setup() -> void:
	set_node_name("Noise Texture")
	
	create_socket(InputSocket.new("Vector", GSLSocket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new("W", GSLSocket.Type.FLOAT, 0.0))
	create_socket(InputSocket.new("Scale", GSLSocket.Type.FLOAT, 5.0))
	create_socket(InputSocket.new("Detail", GSLSocket.Type.FLOAT, 2.0).with_uniform_hint(GLSLUniform.Hint.RANGE, [0.0, 15.0, 0.1]))
	create_socket(InputSocket.new("Roughness", GSLSocket.Type.FLOAT, 0.5).with_uniform_hint(GLSLUniform.Hint.RANGE, [0.0, 1.0, 0.01]))
	create_socket(InputSocket.new("Lacunarity", GSLSocket.Type.FLOAT, 2.0))
	create_socket(InputSocket.new("Offset", GSLSocket.Type.FLOAT, 0.0))
	create_socket(InputSocket.new("Gain", GSLSocket.Type.FLOAT, 0.5))
	create_socket(InputSocket.new("Distortion", GSLSocket.Type.FLOAT, 0.0))
	
	create_socket(OutputSocket.new("Value", GSLSocket.Type.FLOAT))
	create_socket(OutputSocket.new("Color", GSLSocket.Type.VEC4))
	
	request_inc("COORDS")
	request_inc("TEX_COORD")
	request_inc("STRUCT_NOISE_PARAMS")
	request_inc("BLENDER_HASH")
	request_inc("NOISE_BASE")
	request_inc("FRACTAL_NOISE")
	request_inc("NOISE_TEXTURE")
	
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"dimensions",
			dimensions,
			GLSLUniform.Hint.ENUM,
			["1D", "2D", "3D", "4D"]
		)
	)
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"fractal_type",
			fractal_type,
			GLSLUniform.Hint.ENUM,
			["Multifractal", "Ridged Multifractal", "Hybrid Multifractal", "fBm", "Hetero Terrain"]
		)
	)
	request_uniform(GLSLUniform.new(GSLSocket.Type.BOOL, "normalize", normalize))
	
	if dimensions != DimensionType.D1:
		request_define(
			GLSLDefineRequest.new("NEED_AABB").bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
		request_instance_uniform(GLSLInstanceUniformRequest.new(GLSLInstanceUniforms.InstanceUniform.BBOX_MIN).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
		request_instance_uniform(
			GLSLInstanceUniformRequest.new(GLSLInstanceUniforms.InstanceUniform.BBOX_MAX).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
		request_shared_var(
			GLSLSharedVarRequest.new(GLSLSharedVars.Var.GENERATED).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
	
	var connected_fragment_code := build_fragment_code("{vector}")
	var generated_fragment_code := build_fragment_code("{sv_generated}")
	var d1_fragment_code := build_fragment_code("vec3(0.0)")
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FUNCTIONS,
			_build_functions_code()
		)
	)
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
			connected_fragment_code
		).bind_to_socket(0, true, 0)
	)
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
			connected_fragment_code
		).bind_to_socket(0, true, 1)
	)
	
	if dimensions == DimensionType.D1:
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
				d1_fragment_code
			).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)
	else:
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
				generated_fragment_code
			).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
		)


func get_base_func() -> String:
	var base_funcs_np := [
		"noise_multi_fractal_np",
		"noise_ridged_multi_fractal_np",
		"noise_hybrid_multi_fractal_np",
		"noise_fbm_np",
		"noise_hetero_terrain_np"
	]
	var base_funcs_4 := [
		"noise_multi_fractal4_np",
		"noise_ridged_multi_fractal4_np",
		"noise_hybrid_multi_fractal4_np",
		"noise_fbm4_np",
		"noise_hetero_terrain4_np"
	]
	
	if int(dimensions) == DimensionType.D4:
		return base_funcs_4[int(fractal_type)]
	
	return base_funcs_np[int(fractal_type)]


func _build_functions_code() -> String:
	var base_func := get_base_func()
	var body := ""
	
	match int(dimensions):
		DimensionType.D1:
			body = """
    float pw = params.w * params.scale;
    if (params.distortion != 0.0) {
        float pd = pw + _rand_float_offset(0.0);
        pw += snoise(pd) * params.distortion;
    }
	
    value = %s(pw, params);
	
    float q1 = pw + _rand_float_offset(1.0);
    float q2 = pw + _rand_float_offset(2.0);
    vec3 c = vec3(
        %s(q1, params),
        %s(q2, params),
        0.0);
    color = vec4(value, c.r, c.g, 1.0);
	""" % [base_func, base_func, base_func]
		DimensionType.D2:
			body = """
    vec2 p2 = coord.xy * params.scale;
    if (params.distortion != 0.0) {
        p2 += vec2(
            snoise(p2 + _rand_vec2_offset(0.0)),
            snoise(p2 + _rand_vec2_offset(1.0))
        ) * params.distortion;
    }
	
    value = %s(p2, params);
	
    vec2 q1 = p2 + _rand_vec2_offset(2.0);
    vec2 q2 = p2 + _rand_vec2_offset(3.0);
    vec3 c = vec3(
        %s(q1, params),
        %s(q2, params),
        0.0);
    color = vec4(value, c.r, c.g, 1.0);
	""" % [base_func, base_func, base_func]
		DimensionType.D3:
			body = """
    vec3 p = coord * params.scale;
    if (params.distortion != 0.0) {
        p += vec3(
            snoise(p + _rand_vec3_offset(0.0)),
            snoise(p + _rand_vec3_offset(1.0)),
            snoise(p + _rand_vec3_offset(2.0))
        ) * params.distortion;
    }
	
    value = %s(p, params);
	
    vec3 p1 = p + _rand_vec3_offset(3.0);
    vec3 p2b = p + _rand_vec3_offset(4.0);
    vec3 c = vec3(
        %s(p1, params),
        %s(p2b, params),
        0.0);
    color = vec4(value, c.r, c.g, 1.0);
	""" % [base_func, base_func, base_func]
		_:
			body = """
    vec4 p4 = vec4(coord, params.w) * params.scale;
    if (params.distortion != 0.0) {
        p4 += vec4(
            snoise(p4 + _rand_vec4_offset(0.0)),
            snoise(p4 + _rand_vec4_offset(1.0)),
            snoise(p4 + _rand_vec4_offset(2.0)),
            snoise(p4 + _rand_vec4_offset(3.0))
        ) * params.distortion;
    }
	
    value = %s(p4, params);
	
    vec4 p1 = p4 + _rand_vec4_offset(4.0);
    vec4 p2b = p4 + _rand_vec4_offset(5.0);
    vec3 c = vec3(
        %s(p1, params),
        %s(p2b, params),
        0.0);
    color = vec4(value, c.r, c.g, 1.0);
	""" % [base_func, base_func, base_func]
	
	return """
	// {node}: {uid}
	void noise_texture_{uid}(vec3 coord, NoiseParams params, out float value, out vec4 color) {{
%s
	}}
	""" % body.indent("	")


func build_params_code() -> String:
	var lines: Array[String] = []
	
	if int(dimensions) == DimensionType.D1 or int(dimensions) == DimensionType.D4:
		lines.append("params_{uid}.w = {w};")
	
	lines.append("params_{uid}.scale = {scale};")
	lines.append("params_{uid}.detail = {detail};")
	lines.append("params_{uid}.roughness = {roughness};")
	lines.append("params_{uid}.lacunarity = {lacunarity};")
	
	if int(fractal_type) in [FractalType.RIDGED_MULTIFRACTAL, FractalType.HYBRID_MULTIFRACTAL, FractalType.HETERO_TERRAIN]:
		lines.append("params_{uid}.offset = {offset};")
	
	lines.append("params_{uid}.distortion = {distortion};")
	
	if int(fractal_type) in [FractalType.RIDGED_MULTIFRACTAL, FractalType.HYBRID_MULTIFRACTAL]:
		lines.append("params_{uid}.gain = {gain};")
	
	if int(fractal_type) == FractalType.FBM:
		lines.append("params_{uid}.normalize = {normalize};")
	
	return "\n".join(lines)


func build_fragment_code(vector_expr: String) -> String:
	return """
	// {node}: {uid}
	NoiseParams params_{uid};
	%s
	float value_{uid};
	vec4 color_{uid};
	noise_texture_{uid}(%s, params_{uid}, value_{uid}, color_{uid});
	float output_{uid}_value = value_{uid};
	vec4 output_{uid}_color = color_{uid};
	""" % [build_params_code(), vector_expr]


func set_uniform_override(name: String, value) -> void:
	if name == "dimensions":
		var new_dimensions := int(value)
		if new_dimensions != dimensions:
			dimensions = new_dimensions
			need_rebuild()
		super.set_uniform_override(name, new_dimensions)
		return
	
	if name == "fractal_type":
		var new_fractal_type := int(value)
		if new_fractal_type != fractal_type:
			fractal_type = new_fractal_type
			need_rebuild()
		super.set_uniform_override(name, new_fractal_type)
		return
	
	if name == "normalize":
		normalize = bool(value)
	
	super.set_uniform_override(name, value)

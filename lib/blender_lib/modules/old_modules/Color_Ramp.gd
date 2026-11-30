@tool
extends GLSLModule


enum Mode { CONST, LINEAR }

var mode: int = Mode.LINEAR
var gradient: Gradient = Gradient.new()
var colormap_uniform: GLSLResourceUniform = null


func setup() -> void:
	set_node_name("Color Ramp")
	
	create_socket(InputSocket.new("Fac", GSLSocket.Type.FLOAT, 0.5))
	create_socket(OutputSocket.new("Color", GSLSocket.Type.VEC4))
	create_socket(OutputSocket.new("Alpha", GSLSocket.Type.FLOAT))
	
	request_inc("COLOR_RAMP")
	
	colormap_uniform = GLSLResourceUniform.new(
		GSLSocket.Type.SAMPLER_2D,
		"colormap",
		"",
		gradient,
		false,
		GLSLUniform.Hint.DEFAULT_WHITE
	)
	request_resource_uniform(colormap_uniform)
	
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"opt_mode",
			mode,
			GLSLUniform.Hint.ENUM,
			["CONST", "LINEAR"]
		)
	)
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FUNCTIONS,
			_build_functions_code()
		)
	)
	
	var color_frag := GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		_build_fragment_color_code()
	)
	color_frag.bind.output_socket_index = 0
	color_frag.bind.output_active = true
	color_frag.bind.input_socket_index = SocketBind.ANY_SOCKET
	
	request_template(color_frag)
	
	var alpha_frag := GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		_build_fragment_alpha_code()
	)
	alpha_frag.bind.output_socket_index = 1
	alpha_frag.bind.output_active = true
	alpha_frag.bind.input_socket_index = SocketBind.ANY_SOCKET
	request_template(alpha_frag)


func _build_functions_code() -> String:
	var call_line := ""
	match int(mode):
		Mode.CONST:
			call_line = "\tvaltorgb_lut_nearest(fac, {colormap}, outcol, outa);"
		Mode.LINEAR:
			call_line = "\tvaltorgb_lut(fac, {colormap}, outcol, outa);"
		_:
			call_line = "\tvaltorgb_lut(fac, {colormap}, outcol, outa);"
	
	return """
	// {node}: {uid}
	vec4 color_ramp_{uid}(float fac) {{
		vec4 outcol; float outa;
	%s
		return outcol;
	}}
	float alpha_ramp_{uid}(float fac) {{
		vec4 outcol; float outa;
	%s
		return outa;
		}}
	""" % [call_line, call_line]



func _build_fragment_color_code() -> String:
	return """
	// {node}: {uid}
	vec4 {local_var} = color_ramp_{uid}({fac});
	"""


func _build_fragment_alpha_code() -> String:
	return """
	// {node}: {uid}
	float {local_var} = alpha_ramp_{uid}({fac});
	"""


func set_uniform_override(name: String, value) -> void:
	if name == "opt_mode":
		mode = int(value)
		if mode == Mode.CONST:
			gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
		else:
			gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_LINEAR
		need_rebuild()
		super.set_uniform_override(name, value)
		return
	
	if name == "mode":
		if String(value).to_upper() == "CONSTANT":
			mode = Mode.CONST
			gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
		else:
			mode = Mode.LINEAR
			gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_LINEAR
		need_rebuild()
		super.set_uniform_override(name, value)
		return
	
	if name == "stops":
		update_gradient_from_stops(value)
		return
	
	super.set_uniform_override(name, value)


func update_gradient_from_stops(stops) -> void:
	if typeof(stops) != TYPE_ARRAY:
		return
	
	gradient = Gradient.new()
	
	for stop in stops:
		if typeof(stop) != TYPE_ARRAY or stop.size() < 2:
			continue
		var pos_raw = stop[0]
		var col_raw = stop[1]
		var pos := float(pos_raw)
		
		var col := Color(1, 1, 1, 1)
		if typeof(col_raw) == TYPE_ARRAY and col_raw.size() >= 4:
			col = Color(col_raw[0], col_raw[1], col_raw[2], col_raw[3])
		
		gradient.add_point(pos, col)
	
	if colormap_uniform != null:
		colormap_uniform.source_object = gradient

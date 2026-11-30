@tool
extends GLSLModule


enum InterpolationType { LINEAR, CLOSEST, CUBIC }
enum ProjectionType { FLAT, BOX, SPHERE, TUBE }
enum ExtensionType { REPEAT, EXTEND, CLIP, MIRROR }
enum ColorSpaceType { SRGB, NON_COLOR }
enum AlphaModeType { STRAIGHT, PREMULTIPLIED, CHANNEL_PACKED, NONE }


var interpolation: int = InterpolationType.LINEAR
var projection: int = ProjectionType.FLAT
var box_blend: float = 0.0
var extension: int = ExtensionType.REPEAT
var color_space: int = ColorSpaceType.SRGB
var alpha_mode: int = AlphaModeType.STRAIGHT
var image_path: String = ""
var image_texture_uniform: GLSLResourceUniform = null


func setup() -> void:
	set_node_name("Texture Image")
	
	create_socket(InputSocket.new("Vector", GSLSocket.Type.VEC3, Vector3.ZERO))
	create_socket(OutputSocket.new("Color", GSLSocket.Type.VEC4))
	create_socket(OutputSocket.new("Alpha", GSLSocket.Type.FLOAT))
	
	request_inc("COORDS")
	request_inc("COLOR_CONVERSIONS")
	request_inc("STRUCT_TEX_IMG")
	request_inc("TEX_IMAGE")
	
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.OBJECT_NORMAL))
	
	image_texture_uniform = GLSLResourceUniform.new(
		GSLSocket.Type.SAMPLER_2D,
		"image_texture",
		image_path,
		null,
		true,
		get_image_texture_hint()
	)
	request_resource_uniform(image_texture_uniform)
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"interpolation",
			interpolation,
			GLSLUniform.Hint.ENUM,
			["Linear", "Closest", "Cubic"]
		)
	)
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"projection",
			projection,
			GLSLUniform.Hint.ENUM,
			["Flat", "Box", "Sphere", "Tube"]
		)
	)
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.FLOAT,
			"box_blend",
			box_blend,
			GLSLUniform.Hint.RANGE,
			[0, 1, 0.01]
		)
	)
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"extension",
			extension,
			GLSLUniform.Hint.ENUM,
			["Repeat", "Extend", "Clip", "Mirror"]
		)
	)
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"color_space",
			color_space,
			GLSLUniform.Hint.ENUM,
			["sRGB", "Non-Color"]
		)
	)
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"alpha_mode",
			alpha_mode,
			GLSLUniform.Hint.ENUM,
			["Straight", "Premultiplied", "ChannelPacked", "None"]
		)
	)
	
	var color_connected := GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		build_fragment_code("{vector}", "{local_var}")
	)
	color_connected.bind.output_socket_index = 0
	color_connected.bind.output_active = true
	color_connected.bind.input_socket_index = 0
	request_template(color_connected)

	var alpha_connected := GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		build_fragment_alpha_code("{vector}", "{local_var}")
	)
	alpha_connected.bind.output_socket_index = 1
	alpha_connected.bind.output_active = true
	alpha_connected.bind.input_socket_index = 0
	request_template(alpha_connected)

	var color_fallback := GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		build_fragment_code("vec3(UV, 0.0)", "output_%s_color" % unique_id)
	)
	color_fallback.bind.output_socket_index = 0
	color_fallback.bind.output_active = true
	color_fallback.bind.input_socket_index = 0
	color_fallback.bind.input_active = false
	request_template(color_fallback)

	var alpha_fallback := GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		build_fragment_alpha_code("vec3(UV, 0.0)", "output_%s_alpha" % unique_id)
	)
	alpha_fallback.bind.output_socket_index = 1
	alpha_fallback.bind.output_active = true
	alpha_fallback.bind.input_socket_index = 0
	alpha_fallback.bind.input_active = false
	request_template(alpha_fallback)


func build_fragment_code(coord_expr: String, output_expr: String) -> String:
	return """
	// {node}: {uid}
	Tex_img_params params_{uid};
	params_{uid}.interpolation = {interpolation};
	params_{uid}.projection = {projection};
	params_{uid}.box_blend = {box_blend};
	params_{uid}.extension = {extension};
	params_{uid}.color_space = {color_space};
	params_{uid}.alpha_mode = {alpha_mode};
	
	vec4 tex_{uid} = _sample_image(
		vec3(%s),
		{sv_object_normal} * ROT_X(-90.0),
		{image_texture},
		params_{uid}
	);
	
	vec4 %s = tex_{uid};
	""" % [coord_expr, output_expr]


func build_fragment_alpha_code(coord_expr: String, output_expr: String) -> String:
	return """
	// {node}: {uid}
	Tex_img_params params_{uid};
	params_{uid}.interpolation = {interpolation};
	params_{uid}.projection = {projection};
	params_{uid}.box_blend = {box_blend};
	params_{uid}.extension = {extension};
	params_{uid}.color_space = {color_space};
	params_{uid}.alpha_mode = {alpha_mode};
	
	vec4 tex_{uid} = _sample_image(
		vec3(%s),
		{sv_object_normal} * ROT_X(-90.0),
		{image_texture},
		params_{uid}
	);
	
	float %s = tex_{uid}.a;
	""" % [coord_expr, output_expr]


func get_prefixed_name(param_name: String) -> String:
	return "u_%s_%s" % [unique_id.replace("-", "_"), param_name]


func set_image_path(value) -> void:
	image_path = "" if value == null else String(value)
	if image_texture_uniform != null:
		image_texture_uniform.source_path = image_path


func get_image_texture_hint() -> int:
	if color_space == ColorSpaceType.SRGB:
		return GLSLUniform.Hint.SOURCE_COLOR
	return GLSLUniform.Hint.NONE


func set_uniform_override(name: String, value) -> void:
	match name:
		"interpolation":
			interpolation = int(value)
		"projection":
			projection = int(value)
		"box_blend":
			box_blend = float(value)
		"extension":
			extension = int(value)
		"color_space":
			color_space = int(value)
		"alpha_mode":
			alpha_mode = int(value)
	
	if image_texture_uniform != null:
		image_texture_uniform.hint = get_image_texture_hint()
	
	super.set_uniform_override(name, value)

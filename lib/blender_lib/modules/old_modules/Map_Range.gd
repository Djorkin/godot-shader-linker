@tool
extends GLSLModule


enum DataType { FLOAT, VECTOR }
enum Mode { LINEAR, STEPPED, SMOOTHSTEP, SMOOTHERSTEP }

var data_type: int = DataType.FLOAT
var mode: int = Mode.LINEAR
var clamp: bool = true


func setup() -> void:
	set_node_name("Map Range")
	
	var is_vec := int(data_type) == DataType.VECTOR
	
	if is_vec:
		create_socket(InputSocket.new("Vector", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
		create_socket(InputSocket.new("From Min", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
		create_socket(InputSocket.new("From Max", GSLSocket.Type.VEC3, Vector3(1.0, 1.0, 1.0)))
		create_socket(InputSocket.new("To Min", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0)))
		create_socket(InputSocket.new("To Max", GSLSocket.Type.VEC3, Vector3(1.0, 1.0, 1.0)))
	else:
		create_socket(InputSocket.new("Value", GSLSocket.Type.FLOAT, 0.0))
		create_socket(InputSocket.new("From Min", GSLSocket.Type.FLOAT, 0.0))
		create_socket(InputSocket.new("From Max", GSLSocket.Type.FLOAT, 1.0))
		create_socket(InputSocket.new("To Min", GSLSocket.Type.FLOAT, 0.0))
		create_socket(InputSocket.new("To Max", GSLSocket.Type.FLOAT, 1.0))
	
	if int(mode) == Mode.STEPPED:
		if is_vec:
			create_socket(InputSocket.new("Steps", GSLSocket.Type.VEC3, Vector3(4.0, 4.0, 4.0)))
		else:
			create_socket(InputSocket.new("Steps", GSLSocket.Type.FLOAT, 4.0))
	
	create_socket(OutputSocket.new("Result", GSLSocket.Type.VEC3 if is_vec else GSLSocket.Type.FLOAT))
	
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"data_type",
			data_type,
			GLSLUniform.Hint.ENUM,
			["Float", "Vector"]
		)
	)
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"mode",
			mode,
			GLSLUniform.Hint.ENUM,
			["Linear", "Stepped", "Smoothstep", "Smootherstep"]
		)
	)
	request_uniform(GLSLUniform.new(GSLSocket.Type.BOOL, "clamp", clamp))
	
	var result_expr := _get_result_expr()
	
	if is_vec:
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	vec3 denom_{uid} = ({from_max}) - ({from_min});
	vec3 denom_safe_{uid} = sign(denom_{uid}) * max(abs(denom_{uid}), vec3(1e-8));
	vec3 t_{uid} = (({vector}) - ({from_min})) / denom_safe_{uid};
	vec3 t_used_{uid} = {clamp} ? clamp(t_{uid}, vec3(0.0), vec3(1.0)) : t_{uid};
	vec3 {local_var} = %s;
	""" % result_expr
			).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
		)
	else:
		request_template(
			GLSLCodeTemplate.new(
				GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	float denom_{uid} = ({from_max}) - ({from_min});
	float denom_safe_{uid} = sign(denom_{uid}) * max(abs(denom_{uid}), 1e-8);
	float t_{uid} = (({value}) - ({from_min})) / denom_safe_{uid};
	float t_used_{uid} = {clamp} ? clamp(t_{uid}, 0.0, 1.0) : t_{uid};
	float {local_var} = %s;
	"""% result_expr
			).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
		)


func _get_result_expr() -> String:
	if int(data_type) == DataType.VECTOR:
		match int(mode):
			Mode.LINEAR:
				return "mix(({to_min}), ({to_max}), t_used_{uid})"
			Mode.STEPPED:
				return "mix(({to_min}), ({to_max}), (round(t_used_{uid} * (max(({steps}), vec3(1.0)) - vec3(1.0))) / max(max(({steps}), vec3(1.0)) - vec3(1.0), vec3(1.0))))"
			Mode.SMOOTHSTEP:
				return "mix(({to_min}), ({to_max}), smoothstep(vec3(0.0), vec3(1.0), t_used_{uid}))"
			_:
				return "mix(({to_min}), ({to_max}), (t_used_{uid} * t_used_{uid} * t_used_{uid} * (t_used_{uid} * (t_used_{uid} * 6.0 - 15.0) + 10.0)))"
	
	match int(mode):
		Mode.LINEAR:
			return "mix(({to_min}), ({to_max}), t_used_{uid})"
		Mode.STEPPED:
			return "mix(({to_min}), ({to_max}), (round(t_used_{uid} * (max(({steps}), 1.0) - 1.0)) / max(max(({steps}), 1.0) - 1.0, 1.0)))"
		Mode.SMOOTHSTEP:
			return "mix(({to_min}), ({to_max}), smoothstep(0.0, 1.0, t_used_{uid}))"
		_:
			return "mix(({to_min}), ({to_max}), (t_used_{uid} * t_used_{uid} * t_used_{uid} * (t_used_{uid} * (t_used_{uid} * 6.0 - 15.0) + 10.0)))"


func set_uniform_override(name: String, value) -> void:
	match name:
		"data_type":
			var new_data_type := int(value)
			if new_data_type != data_type:
				data_type = new_data_type
				need_rebuild()
		"mode":
			var new_mode := int(value)
			if new_mode != mode:
				mode = new_mode
				need_rebuild()
		"clamp":
			clamp = bool(value)
	
	super.set_uniform_override(name, value)


func rebuild() -> void:
	super.rebuild()

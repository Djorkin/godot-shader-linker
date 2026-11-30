@tool
extends GLSLModule


enum NormalMapType {
	TANGENT_SPACE,
	OBJECT_SPACE,
	WORLD_SPACE,
	BLENDER_OBJECT_SPACE,
	BLENDER_WORLD_SPACE
}

var normal_map_type: int = NormalMapType.TANGENT_SPACE


func setup() -> void:
	set_node_name("NormalMap")
	
	create_socket(
		InputSocket.new("Strength", GSLSocket.Type.FLOAT, 1.0)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 10, 0.01])
	)
	create_socket(InputSocket.new("Color", GSLSocket.Type.VEC4, Vector4(0.5, 0.5, 1.0, 1.0)))
	create_socket(OutputSocket.new("Normal", GSLSocket.Type.VEC3))
	
	request_inc("NORMAL_MAP")
	request_uniform(
		GLSLUniform.new(
			GSLSocket.Type.INT,
			"normal_map_type",
			normal_map_type,
			GLSLUniform.Hint.ENUM,
			[
				"Tangent Space",
				"Object Space",
				"World Space",
				"Blender Object Space",
				"Blender World Space"
			]
		)
	)
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}: {uid}
	vec3 {local_var} = get_normal_map(
		{color}.rgb,
		{strength},
		NORMAL,
		TANGENT
	);
	""").bind_to_socket(-1, true, 0))

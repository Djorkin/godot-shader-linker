@tool
extends NodeShading


func setup() -> void:
	set_node_name("Texture Coordinate")
	
	create_socket(OutputSocket.new("Generated", Socket.Type.VEC3)) # 0
	create_socket(OutputSocket.new("Normal", Socket.Type.VEC3)) # 1
	create_socket(OutputSocket.new("UV", Socket.Type.VEC3)) # 2
	create_socket(OutputSocket.new("Object", Socket.Type.VEC3)) # 3
	create_socket(OutputSocket.new("Camera", Socket.Type.VEC3)) # 4
	create_socket(OutputSocket.new("Window", Socket.Type.VEC3)) # 5
	create_socket(OutputSocket.new("Reflection", Socket.Type.VEC3)) # 6
	
	request_inc("COORDS")
	request_inc("TEX_COORD")
	request_define(
		GLSLDefineRequest.new("NEED_AABB").bind_to_socket(0, -1, true)
	)
	
	request_instance_uniform(
		GLSLInstanceUniformRequest.new(GLSLInstanceUniforms.InstanceUniform.BBOX_MIN).bind_to_socket(0, -1, true)
	)
	request_instance_uniform(
		GLSLInstanceUniformRequest.new(GLSLInstanceUniforms.InstanceUniform.BBOX_MAX).bind_to_socket(0, -1, true)
	)
	request_shared_var(
		GLSLSharedVarRequest.new(GLSLSharedVars.Var.GENERATED)
			.bind_to_socket(0, -1, true)
			.export_output_socket(0)
	)
	request_shared_var(
		GLSLSharedVarRequest.new(
			-1,
			GLSLSharedVar.new("sv_normal", Socket.Type.VEC3, GLSLCodeTemplate.Stage.VERTEX)
		)
			.bind_to_socket(1, -1, true)
			.export_output_socket(1)
	)
	request_shared_var(
		GLSLSharedVarRequest.new(GLSLSharedVars.Var.OBJECT)
			.bind_to_socket(3, -1, true)
			.export_output_socket(3)
	)
	request_shared_var(
		GLSLSharedVarRequest.new(GLSLSharedVars.Var.VIEW_POS)
			.bind_to_socket(4, -1, true)
	)
	request_shared_var(
		GLSLSharedVarRequest.new(GLSLSharedVars.Var.WORLD_POS)
			.bind_to_socket(6, -1, true)
	)
	request_shared_var(
		GLSLSharedVarRequest.new(GLSLSharedVars.Var.WORLD_NORMAL)
			.bind_to_socket(6, -1, true)
	)

	# Generated is provided by shared var (sv_generated).

	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.VERTEX,
	"""
	// {node}
	{local_var} = normalize(NORMAL * ROT_X(-90.0));
	"""
		).bind_to_socket(1, -1, true)
	)

	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}
	vec3 {local_var} = get_uv(UV);
	"""
		).bind_to_socket(2, -1, true)
	)

	# Object is provided by shared var (sv_object).

	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}
	vec3 {local_var} = {sv_view_pos} * ROT_Y(180.0);
	"""
		).bind_to_socket(4, -1, true)
	)

	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}
	vec3 {local_var} = get_window(SCREEN_UV);
	"""
		).bind_to_socket(5, -1, true)
	)

	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
	"""
	// {node}
	vec3 {local_var} = get_reflection(VIEW_MATRIX, {sv_world_pos}, {sv_world_normal});
	"""
		).bind_to_socket(6, -1, true)
	)

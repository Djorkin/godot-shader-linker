# SPDX-FileCopyrightText: 2025-2026 D.Jorkin
# SPDX-License-Identifier: GPL-3.0-or-later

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

	request_instance_uniform(ShaderSpec.InstanceUniform.BBOX)
	request_var(ShaderSpec.SharedVar.VIEW_POS)
	request_var(ShaderSpec.SharedVar.WORLD_POS)
	request_var(ShaderSpec.SharedVar.WORLD_NORMAL)

	request_template(GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.VERTEX,
		0,
		-1,
		true,
		"""
		// {node}
		vec3 {local_var} = get_generated(VERTEX);
		"""
	))

	request_template(GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.VERTEX,
		1,
		-1,
		true,
		"""
		// {node}
		vec3 {local_var} = normalize(NORMAL * ROT_X(-90.0));
		"""
	))

	request_template(GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		2,
		-1,
		true,
		"""
		// {node}
		vec3 {local_var} = get_uv(UV);
		"""
	))

	request_template(GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.VERTEX,
		3,
		-1,
		true,
		"""
		// {node}
		vec3 {local_var} = get_object(VERTEX);
		"""
	))

	request_template(GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		4,
		-1,
		true,
		"""
		// {node}
		vec3 {local_var} = {sv_view_pos} * ROT_Y(180.0);
		"""
	))

	request_template(GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		5,
		-1,
		true,
		"""
		// {node}
		vec3 {local_var} = get_window(SCREEN_UV);
		"""
	))

	request_template(GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		6,
		-1,
		true,
		"""
		// {node}
		vec3 {local_var} = get_reflection(VIEW_MATRIX, {sv_world_pos}, {sv_world_normal});
		"""
	))

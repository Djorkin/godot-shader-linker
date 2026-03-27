# SPDX-FileCopyrightText: 2025-2026 D.Jorkin
# SPDX-License-Identifier: GPL-3.0-or-later
@tool
extends NodeShading

enum MappingType { POINT, TEXTURE, VECTOR, NORMAL}
var mapping_type: int = MappingType.POINT


func setup() -> void:
	set_node_name("Mapping")
	create_socket(InputSocket.new("Vector", Socket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new("Location", Socket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new("Rotation", Socket.Type.VEC3, Vector3.ZERO))
	create_socket(InputSocket.new("Scale", Socket.Type.VEC3, Vector3.ONE))
	create_socket(OutputSocket.new("Vector", Socket.Type.VEC3)) #0 <- out index
	
	request_uniform(GLSLUniform.new(Socket.Type.INT, "mapping_type", mapping_type, GLSLUniform.Hint.ENUM, ["Point","Texture","Vector","Normal"]))
	
	request_inc("MAPPING")
	
	var template_connected := """
	// {node}: {uid}
	vec3 {local_var} = apply_mapping(
		{mapping_type},
		{vector},
		{location},
		{rotation},
		{scale}
	);
	"""

	var template_unlinked_rotation := """
	// {node}: {uid}
	vec3 {local_var} = apply_mapping(
		{mapping_type},
		{vector},
		{location},
		radians({rotation}),
		{scale}
	);
	"""

	request_template(GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		0,
		2,
		true,
		template_connected
	))

	request_template(GLSLCodeTemplate.new(
		GLSLCodeTemplate.Stage.FRAGMENT,
		0,
		2,
		false,
		template_unlinked_rotation
	))

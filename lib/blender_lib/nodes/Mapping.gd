# SPDX-FileCopyrightText: 2025-2026 D.Jorkin
# SPDX-License-Identifier: GPL-3.0-or-later
@tool
extends NodeShading

enum MappingType { POINT, TEXTURE, VECTOR, NORMAL }

var mapping_type: int = MappingType.POINT


func _init() -> void:
	super._init()
	node_name = "Mapping"
	
	input_sockets = [
		InputSocket.new("Vector", SocketCompatibility.SocketType.VEC3, Vector3.ZERO),
		InputSocket.new("Location", SocketCompatibility.SocketType.VEC3, Vector3.ZERO),
		InputSocket.new("Rotation", SocketCompatibility.SocketType.VEC3, Vector3.ZERO),
		InputSocket.new("Scale", SocketCompatibility.SocketType.VEC3, Vector3.ONE)
	]
	output_sockets = [
		OutputSocket.new("Vector", SocketCompatibility.SocketType.VEC3)
	]


func get_include_files() -> Array[String]:
	return [super.inc("MAPPING")]


func get_uniform_definitions() -> Dictionary:
	var uniforms = {}
	uniforms["mapping_type"] = [ShaderSpec.ShaderType.INT, mapping_type, ShaderSpec.UniformHint.ENUM, ["Point","Texture","Vector","Normal"]]
	
	for socket in get_input_sockets():
		if socket.name == "Type":
			continue
		if not socket.source:
			uniforms[socket.name.to_lower()] = socket.to_uniform()
	return uniforms


func get_code_blocks() -> Dictionary:
	var active: Array[String] = get_active_output_sockets()
	
	if not "Vector" in active:
		return {}
	
	var outputs = get_output_vars()
	var inputs = get_input_args()
	
	var rotation_arg: String
	var in_socks = get_input_sockets()
	if in_socks.size() > 2 and in_socks[2].source:
		rotation_arg = inputs[2]
	else:
		rotation_arg = "radians(%s)" % inputs[2]
	
	return {
		"fragment_%s" % unique_id: {
			"stage": "fragment",
			"code": generate_code_block(

"fragment",
"""
// {module}: {uid}
vec3 {local_var} = apply_mapping(
	{type},
	{vector},
	{location},
	{rotation},
	{scale}
);
""",
				{
					"uid": unique_id,
					"module": node_name,
					"output": outputs["Vector"],
					"local_var": outputs["Vector"],
					"type": get_prefixed_name("mapping_type"),
					"vector": inputs[0],   
					"location": inputs[1],     
					"rotation": rotation_arg,    
					"scale": inputs[3]         
				}
			)
		}
	}

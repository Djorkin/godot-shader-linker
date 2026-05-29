@tool 
@abstract
class_name Socket
extends RefCounted


var socket_name: String
var type: Socket.Type
var socket_semantic: Socket.Semantic


enum Type {
	BOOL,
	BVEC2,
	BVEC3,
	BVEC4,
	INT,
	IVEC2,
	IVEC3,
	IVEC4,
	UINT,
	UVEC2,
	UVEC3,
	UVEC4,
	FLOAT,
	VEC2,
	VEC3,
	VEC4,
	MAT2,
	MAT3,
	MAT4,
	SAMPLER_2D,
	ISAMPLER_2D,
	USAMPLER_2D,
	SAMPLER_2D_ARRAY,
	ISAMPLER_2D_ARRAY,
	USAMPLER_2D_ARRAY,
	SAMPLER_3D,
	ISAMPLER_3D,
	USAMPLER_3D,
	SAMPLER_CUBE,
	SAMPLER_CUBE_ARRAY,
	SAMPLER_EXTERNAL_OES,
	SHADER
}

enum Semantic{
	NONE,
	COLOR, 
	NORMAL
}


func get_type_name() -> String:
	return SocketCompatibility.TYPE_TO_GLSL.get(type, "")

func get_declaration(var_name: String) -> String:
	return "%s %s" % [get_type_name(), var_name]

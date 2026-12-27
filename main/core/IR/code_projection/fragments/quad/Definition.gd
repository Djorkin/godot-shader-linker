@tool
@abstract
class_name GSLDefinition
extends GSLFragment


var name: StringName
var type: Type
var semantic: Semantic
var value: Variant



func replace_value(_value: Variant) -> void:
	value = _value

func get_name() -> StringName:
	return name

func get_code_name() -> String:
	return "%s_%s" % [String(name).to_snake_case(), owner_node_id]

func get_type() -> int:
	return type

func get_type_name() -> String:
	return SocketCompatibility.TYPE_TO_GLSL.get(type, "")

func get_semantic() -> int:
	return semantic


enum Type {
	VOID,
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


enum Semantic {
	NONE,
	COLOR,
	NORMAL,
}

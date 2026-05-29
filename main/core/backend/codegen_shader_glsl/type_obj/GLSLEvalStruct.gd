@tool
extends RefCounted
class_name GLSLEvalStruct

enum Dependency {
	NONE,
	GENERATED,
	OBJECT,
	CAMERA,
	SCREEN_UV,
	WORLD_POS,
	WORLD_NORMAL
}

var type: Socket.Type
var glsl_function_name: String
var dependencies: Array[Dependency]


func _init(_type: Socket.Type, _dependencies: Array[Dependency] = [], _glsl_function_name: String = "") -> void:
	type = _type
	dependencies = _dependencies
	glsl_function_name = _glsl_function_name

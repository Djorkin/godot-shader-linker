@tool
extends GSLDefinition
class_name GLSLBuiltin


static var VERTEX: GLSLBuiltin:
	get:
		return GLSLBuiltin.new(Type.VEC3, &"VERTEX")

static var NORMAL: GLSLBuiltin:
	get:
		return GLSLBuiltin.new(Type.VEC3, &"NORMAL")

static var UV: GLSLBuiltin:
	get:
		return GLSLBuiltin.new(Type.VEC2, &"UV")

static var SCREEN_UV: GLSLBuiltin:
	get:
		return GLSLBuiltin.new(Type.VEC2, &"SCREEN_UV")

static var MODEL_MATRIX: GLSLBuiltin:
	get:
		return GLSLBuiltin.new(Type.MAT4, &"MODEL_MATRIX")

static var VIEW_MATRIX: GLSLBuiltin:
	get:
		return GLSLBuiltin.new(Type.MAT4, &"VIEW_MATRIX")

static var MODEL_NORMAL_MATRIX: GLSLBuiltin:
	get:
		return GLSLBuiltin.new(Type.MAT3, &"MODEL_NORMAL_MATRIX")


func _init(_type: Type, _name: StringName) -> void:
	type = _type
	name = _name


func get_code_name() -> String:
	return String(name)


func convert_into_declaration() -> String:
	return ""


func convert_into_evaluation() -> String:
	return get_code_name()

@tool
extends GSLDefinition
class_name GLSLBuiltin


func _init(_type: Type, _name: StringName) -> void:
	type = _type
	name = _name


func get_code_name() -> String:
	return name


func convert_into_evaluation(_operands: PackedStringArray) -> String:
	return get_code_name()

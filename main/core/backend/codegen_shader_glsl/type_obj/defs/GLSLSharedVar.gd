@tool
class_name GLSLSharedVar
extends GSLDefinition




func _init(_type: Type, _name: StringName) -> void:
	type = _type
	name = _name


func get_code_name() -> String:
	var key := String(name)
	return key if key.begins_with("sv_") else "sv_" + key.to_snake_case()


func convert_into_declaration() -> String:
	return "varying %s %s;" % [get_type_name(), get_code_name()]


func convert_into_evaluation(_operands: PackedStringArray) -> String:
	return get_code_name()

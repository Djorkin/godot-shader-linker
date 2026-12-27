@tool
extends GSLDefinition
class_name DefArgument


func _init(_type: GSLDefinition.Type, _name: StringName) -> void:
	type = _type
	name = _name


func convert_into_declaration() -> String:
	return "%s %s" % [get_type_name(), name]


func convert_into_evaluation(_operands: PackedStringArray) -> String:
	return name

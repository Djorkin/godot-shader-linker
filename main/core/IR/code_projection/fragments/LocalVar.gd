@tool
extends GSLDefinition
class_name GSLLocalVar



func _init(_type: GSLDefinition.Type, _name: StringName,) -> void:
	name = _name
	type = _type


func convert_into_declaration() -> String:
	return "%s %s" % [SocketCompatibility.TYPE_TO_GLSL.get(type, ""), convert_into_evaluation(PackedStringArray())]


func convert_into_evaluation(_operands: PackedStringArray) -> String:
	return "out_" + get_code_name()

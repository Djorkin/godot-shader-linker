@tool 
extends GSLDefinition
class_name GLSLConstant



func _init(_type: GSLDefinition.Type, _name: String, _value: String) -> void:
	type = _type
	name = _name
	value = _value


func convert_into_declaration() -> String:
	var type_name: String = SocketCompatibility.TYPE_TO_GLSL.get(type, "")
	return "const %s %s = %s" % [type_name, get_code_name(), value]


func convert_into_evaluation(_operands: PackedStringArray) -> String:
	return get_code_name()

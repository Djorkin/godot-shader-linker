@tool
extends GLSLUniform
class_name GLSLInstanceUniform


var index: int


func _init(_type: Type, _name: StringName, _index: int) -> void:
	super(_type, _name)
	index = _index


func get_code_name() -> String:
	return String(name)


func convert_into_declaration() -> String:
	return "instance uniform %s %s : instance_index(%d);" % [get_type_name(), get_code_name(), index]


func get_hash_key() -> Variant:
	return [type, name, index]

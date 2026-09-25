@tool
extends GSLDefinition
class_name GLSLInstanceUniform


var type: Type
var index: int


func _init(_type: Type, _name: String, _index: int) -> void:
	super()
	type = _type
	name = _name
	index = _index


func get_hash_key() -> Variant:
	return [type, name, index]

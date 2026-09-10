@tool
extends GSLDefinition
class_name GLSLInstanceUniform


var type: Socket.Type
var name: String
var index: int


func _init(_type: Socket.Type, _name: String, _index: int) -> void:
	super()
	type = _type
	name = _name
	index = _index


func get_hash_key() -> Variant:
	return [type, name, index]

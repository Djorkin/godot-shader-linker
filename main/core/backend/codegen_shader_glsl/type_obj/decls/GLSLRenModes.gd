@tool
extends GSLDefinition
class_name GLSLRenderMode


var name: String

func get_hash_key() -> Variant:
	return name

func _init(_name: String) -> void:
	name = _name

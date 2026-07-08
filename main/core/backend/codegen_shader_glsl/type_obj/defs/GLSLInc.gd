@tool
extends GSLDefinition
class_name GLSLInc


var path: String

func get_hash_key() -> Variant:
	return path


func _init(_path: String) -> void:
	path = _path

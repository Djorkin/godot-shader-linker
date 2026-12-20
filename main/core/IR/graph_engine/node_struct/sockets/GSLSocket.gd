@tool 
@abstract
class_name GSLSocket
extends GSLRef


var def: GSLDefinition = null


func _init(_def: GSLDefinition) -> void:
	def = _def
	source = _def


func get_name() -> StringName:
	return def.name


func get_type() -> int:
	return def.get_type() 


func get_semantic() -> int:
	return def.get_semantic()


func replace_socket_value(value: Variant) -> void:
	source.replace_value(value)


func when_unlinked_(frag: GSLFragment) -> GSLFragment:
	source = frag
	return self

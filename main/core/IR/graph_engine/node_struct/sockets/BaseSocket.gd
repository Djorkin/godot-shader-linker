@tool 
@abstract
class_name Socket
extends GSLFragment # Расширение от фрагмента ложно
# Но это сознательное техническое решение, что бы GSLRef мог иметь типизированный интерфейс 


var source: GSLDefinition = null
var is_connected: bool = false
var display_name: String = ""


func _init(_source: GSLDefinition) -> void:
	source = _source


func get_name() -> StringName:
	return source.name


func get_type() -> int:
	return source.get_type() 


func get_semantic() -> int:
	return source.get_semantic()

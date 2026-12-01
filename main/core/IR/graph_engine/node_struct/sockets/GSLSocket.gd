@tool 
@abstract
class_name GSLSocket
extends GSLFragment # Расширение от фрагмента ложно
# Но это сознательное техническое решение, что бы GSLRef мог иметь типизированный интерфейс 


var source: GSLDefinition = null
var display_name: String = ""


func _init(_source: GSLDefinition) -> void:
	source = _source


func get_name() -> StringName:
	return source.name


func get_type() -> int:
	return source.get_type() 


func get_semantic() -> int:
	return source.get_semantic()


func replace_socket_value(value: Variant) -> void:
	source.replace_value(value)
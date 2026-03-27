@tool
class_name InputSocket
extends Socket


var default: Variant


func _init(
	_socket_name: String, 
	_type: Socket.Type, 
	_default: Variant = null,
	_socket_semantic: Socket.Semantic = Socket.Semantic.NONE
	) -> void:
	
	socket_name = _socket_name
	type = _type
	socket_semantic = _socket_semantic
	default = _default



func to_uniform() -> Dictionary:
	return {"type": get_type_name(), "default": default}

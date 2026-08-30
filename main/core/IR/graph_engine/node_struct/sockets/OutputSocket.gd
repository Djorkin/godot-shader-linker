@tool
class_name OutputSocket
extends Socket





func _init(
	_socket_name: StringName, 
	_type: Socket.Type, 
	_socket_semantic: Socket.Semantic = Socket.Semantic.NONE
	) -> void:
	
	socket_name = _socket_name
	type = _type
	socket_semantic = _socket_semantic

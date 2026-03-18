@tool
class_name OutputSocket
extends RefCounted

var socket_name: String
var type: SocketCompatibility.SocketType
var socket_semantic: SocketCompatibility.SocketSemantic



func _init(
	_socket_name: String, 
	_type: SocketCompatibility.SocketType, 
	_socket_semantic: SocketCompatibility.SocketSemantic = SocketCompatibility.SocketSemantic.NONE
	) -> void:
	
	socket_name = _socket_name
	type = _type
	socket_semantic = _socket_semantic

func get_type_name() -> String:
	return SocketCompatibility.TYPE_NAMES.get(type, "vec3")

func get_declaration(var_name: String) -> String:
	return "%s %s" % [get_type_name(), var_name]

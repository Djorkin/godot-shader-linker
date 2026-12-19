@tool
extends RefCounted
class_name GSLNodeInterface

var sockets: Array[GSLSocket] = []

var input_sockets: Array[InputSocket] = []
var output_sockets: Array[OutputSocket] = []

var input_by_name: Dictionary[StringName, InputSocket] = {}
var output_by_name: Dictionary[StringName, OutputSocket] = {}


func _init(_sockets: Array[GSLSocket]) -> void:
	
	sockets.assign(_sockets)
	
	for socket in _sockets:
		
		if socket is InputSocket:
			input_sockets.append(socket)
			input_by_name[socket.get_name()] = socket
		
		elif socket is OutputSocket:
			output_sockets.append(socket)
			output_by_name[socket.get_name()] = socket


func get_sockets() -> Array[GSLSocket]:
	return sockets


func get_input_socket_by_name(name: StringName) -> InputSocket:
	return input_by_name.get(name)


func get_output_socket_by_name(name: StringName) -> OutputSocket:
	return output_by_name.get(name)


func get_input_socket_by_index(index: int) -> InputSocket:
	return input_sockets[index]


func get_output_socket_by_index(index: int) -> OutputSocket:
	return output_sockets[index]


func get_input_sockets() -> Array[InputSocket]:
	return input_sockets


func get_output_sockets() -> Array[OutputSocket]:
	return output_sockets

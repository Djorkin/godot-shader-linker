@tool
extends Edge
class_name SocketLink


var source_socket : int
var target_socket : int


func _init(
	_source_node_id : String, 
	_source_socket_id : int, 
	_target_node_id : String, 
	_target_socket_id : int
	) -> void:
	
	source_id = _source_node_id
	target_id = _target_node_id
	source_socket = _source_socket_id
	target_socket = _target_socket_id

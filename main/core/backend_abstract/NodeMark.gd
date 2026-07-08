@tool
class_name NodeMark
extends RefCounted

var node_id: String
var key: String
var dir: String


func bind_id_node(node: BaseNode) -> void:
	node_id = node.unique_id


func set_dir(_dir: RefSocket.Direction) -> void:
	match _dir:
		RefSocket.Direction.INPUT:
			dir = "input"
		RefSocket.Direction.OUTPUT:
			dir = "output"

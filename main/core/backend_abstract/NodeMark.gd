@tool
class_name NodeMark
extends RefCounted

var node_id: String
var key: String
var dir: String


func bind_id_node(node: BaseNode) -> void:
	node_id = node.unique_id


func set_dir(_dir: int) -> void:
	match _dir:
		RefSource.Direction.INPUT:
			dir = "input"
		RefSource.Direction.OUTPUT:
			dir = "output"

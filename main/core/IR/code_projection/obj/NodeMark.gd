@tool
class_name NodeMark
extends RefCounted

var node_id: String
var name_id: String
var dir: String



func set_dir(_dir: int) -> void:
	match _dir:
		RefSource.Direction.INPUT:
			dir = "input"
		RefSource.Direction.OUTPUT:
			dir = "output"

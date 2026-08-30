@tool
class_name NodeMark
extends RefCounted

var node_id: StringName
var name_id: StringName
var dir: StringName



func set_dir(_dir: int) -> void:
	match _dir:
		RefSource.Direction.INPUT:
			dir = &"input"
		RefSource.Direction.OUTPUT:
			dir = &"output"

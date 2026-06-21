@tool
class_name NodeMark
extends RefCounted

var node_id: String
var key: String


func _init(_node_id: String, _key: String) -> void:
	node_id = _node_id
	key = _key

@tool
class_name RefShared
extends RefSource

var shared_name: String


func _init(_shared_name: String) -> void:
	mark.key = _shared_name
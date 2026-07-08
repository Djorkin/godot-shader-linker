@tool
class_name RefSocket
extends RefSource

enum Direction {INPUT, OUTPUT}


func _init(_direction: Direction, _socket_name: String) -> void:
	mark.set_dir(_direction)
	mark.key = _socket_name

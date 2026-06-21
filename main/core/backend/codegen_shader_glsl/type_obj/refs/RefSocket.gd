@tool
class_name RefSocket
extends RefSource

enum Direction {
	INPUT,
	OUTPUT
}

var socket_index: int
var dir: Direction


func _init(_direction: Direction, _socket_index: int) -> void:
	dir = _direction
	socket_index = _socket_index

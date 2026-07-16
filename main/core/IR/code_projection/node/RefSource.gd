@tool
class_name RefSource
extends ProgramEntity

enum Direction {NONE, INPUT, OUTPUT}

var source: GSLDefinition


func set_source(_source: GSLDefinition) -> void:
	source = _source


func _init(_socket_name: String, _direction: int = Direction.NONE) -> void:
	mark.set_dir(_direction)
	mark.key = _socket_name

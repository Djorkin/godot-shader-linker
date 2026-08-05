@tool
class_name RefSource
extends ModuleFragment

enum Direction {NONE, INPUT, OUTPUT}

var source: GSLDefinition

var name: String

func set_source(_source: GSLDefinition) -> void:
	source = _source


func _init(_name: String, _direction: int = Direction.NONE) -> void:
	mark.set_dir(_direction)
	name = _name

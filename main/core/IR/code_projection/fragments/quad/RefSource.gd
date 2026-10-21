@tool
class_name GSLRef
extends GSLFragment

var source: GSLFragment


func _init(_source: GSLFragment) -> void:
	super()
	source = _source


func convert_into_evaluation() -> String:
	return source.convert_into_evaluation()

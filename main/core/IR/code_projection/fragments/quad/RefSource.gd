@tool
class_name GSLRef
extends GSLFragment

var source: GSLDefinition


func _init(_source: GSLDefinition) -> void:
	source = _source


func with_children(_children: Array[GSLFragment]) -> GSLFragment:
	return source


func convert_into_evaluation() -> String:
	return source.convert_into_evaluation()

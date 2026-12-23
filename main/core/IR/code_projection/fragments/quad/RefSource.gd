@tool
class_name GSLRef
extends GSLFragment

var source: GSLFragment
var evaluation: GSLEvaluation


func _init(_source: GSLFragment, _evaluation: GSLEvaluation = null) -> void:
	source = _source
	evaluation = _evaluation


func convert_into_evaluation() -> String:
	return source.convert_into_evaluation()

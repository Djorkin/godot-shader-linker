@tool
class_name GSLRef
extends GSLFragment

var source: GSLFragment


func _init(_source: GSLFragment) -> void:
	source = _source


func convert_into_evaluation() -> String:
	return source.convert_into_evaluation()


func when_unlinked_(expression: GSLFragment) -> GSLOperation:
	if source is not InputSocket or expression == null:
		push_error("when_unlinked_ requires an input socket reference and a fallback expression")
		return null
	
	return OpWhenUnlinked.new(self, expression)

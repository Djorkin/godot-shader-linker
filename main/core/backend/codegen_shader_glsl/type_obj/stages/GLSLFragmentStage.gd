@tool
class_name GLSLFragmentStage
extends GSLStage

var fragment_func: OpFunc = OpFunc.new("void", "fragment", [], [])


func capture(capture_pool) -> void:
	pass

func add(fragment: GSLFragment) -> void:
	pass


@tool
class_name GLSLShared
extends GSLRef


func _init(variable: GLSLSharedVar, init: GSLEvaluation) -> void:
	super(variable, init)


func ref() -> GSLRef:
	return GSLRef.new(source, evaluation)

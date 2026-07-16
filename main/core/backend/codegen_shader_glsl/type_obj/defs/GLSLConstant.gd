@tool 
extends GSLDefinition
class_name GLSLConstant


var value: String


func _init(_value) -> void:
	value = str(_value)

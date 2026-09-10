@tool 
extends GSLDirective
class_name GLSLConstant


var value: String


func _init(_value) -> void:
	super()
	value = str(_value)

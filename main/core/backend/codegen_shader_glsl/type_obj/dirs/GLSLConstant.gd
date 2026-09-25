@tool 
extends GSLDirective
class_name GLSLConstant


var value: String


func _init(_value) -> void:
	super()
	value = str(_value)


func convert_into_declaration() -> String:
	return "const %s = %s;" % [get_id(), value]


func convert_into_evaluation() -> String:
	return "%s" % [value]
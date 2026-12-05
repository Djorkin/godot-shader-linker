@tool
class_name GSLNodeSelector
extends RefCounted


var key: StringName
var default_value: int
var options: Array[SelectorOption]
var value: int


func _init(param_key: StringName, initial_value: int, variants: Array[SelectorOption]) -> void:
	key = param_key
	default_value = initial_value
	options = variants
	value = default_value


func resolve(params: Dictionary) -> GDScript:
	var requested: Variant = params.get(key, params.get(String(key).to_snake_case(), default_value))
	var default_script: GDScript
	value = default_value
	
	for option in options:
		if option.value == default_value:
			default_script = option.node_script
		
		# Числа из JSON могут прийти как float.
		if (requested is int or requested is float) and requested == option.value:
			value = option.value
			return option.node_script
	
	return default_script

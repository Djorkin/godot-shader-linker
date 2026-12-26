@tool 
@abstract
class_name GSLBlock
extends RefCounted

var program: GSLProgram
var decl: Array[GSLFragment] = []
var evals: Array[GSLFragment] = []


@abstract
func capture(pool: Array[GSLFragment]) -> void


func get_declarations() -> Array[GSLFragment]:
	return decl


func get_evaluations() -> Array[GSLFragment]:
	return evals


func add_declaration(declaration: GSLFragment) -> void: 
	decl.append(declaration)


func add_evaluation(evaluate: GSLFragment) -> void: 
	evals.append(evaluate)


func format_evaluation(frag: GSLFragment) -> String:
	return expression(frag)


func expression(fragment: GSLFragment, substitutions: Dictionary = {}) -> String:
	var value := program.resolve(fragment)
	value = substitutions.get(value, value)
	var operands := PackedStringArray()
	
	for operand in value.get_operands():
		operands.append(expression(operand, substitutions))
	
	return value.convert_into_evaluation(operands)

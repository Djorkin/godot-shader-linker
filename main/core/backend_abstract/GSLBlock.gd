@tool 
@abstract
class_name GSLBlock
extends RefCounted

var decl: Array[GSLFragment] = []
var evals: Array[GSLFragment] = []


@abstract
func capture(pool: Array[GSLFragment]) -> void


func get_block() -> GSLBlock:
	return self


func get_declarations() -> Array[GSLFragment]:
	return decl


func get_evaluations() -> Array[GSLFragment]:
	return evals


func add_declaration(declaration: GSLFragment) -> void: 
	decl.append(declaration)


func add_evaluation(evaluate: GSLFragment) -> void: 
	evals.append(evaluate)

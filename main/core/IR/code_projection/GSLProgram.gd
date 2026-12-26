@tool
class_name GSLProgram
extends RefCounted


var roots: Array[GSLFragment] = []
var bindings: Dictionary[GSLSocket, GSLFragment] = {}
var active_outputs: Dictionary[OutputSocket, bool] = {}
var active_inputs: Dictionary[InputSocket, bool] = {}


func resolve(fragment: GSLFragment) -> GSLFragment:
	while fragment is GSLSocket:
		fragment = bindings[fragment as GSLSocket]
	
	return fragment.source if fragment is GSLRef else fragment


func linearize(body: GSLEvaluation) -> Array[GSLFragment]:
	var result: Array[GSLFragment] = []
	collect(body, result)
	
	return result


func is_active(body: GSLEvaluation) -> bool:
	for socket in body.bound_outputs:
		if active_outputs.has(socket):
			return true
	
	for socket in body.bound_inputs:
		if active_inputs.has(socket):
			return true
	
	return body.bound_outputs.is_empty() and body.bound_inputs.is_empty()


func collect(body: GSLEvaluation, result: Array[GSLFragment]) -> void:
	if not is_active(body):
		return
	
	for item in body.frags:
		var fragment := resolve(item)
		
		if fragment is GSLEvaluation:
			collect(fragment, result)
		else:
			result.append(fragment)


func walk(fragment: GSLFragment, visit: Callable) -> void:
	fragment = resolve(fragment)
	visit.call(fragment)
	
	var children := linearize(fragment) if fragment is GSLEvaluation else fragment.get_children()
	
	for child in children:
		walk(child, visit)


func walk_operands(fragment: GSLFragment, visit: Callable) -> void:
	fragment = resolve(fragment)
	visit.call(fragment)
	
	for operand in fragment.get_operands():
		walk_operands(operand, visit)

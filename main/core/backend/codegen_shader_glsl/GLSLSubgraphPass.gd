@tool
extends RefCounted
class_name GLSLSubgraphPass

var program: GSLProgram
var needed: Dictionary[GSLFragment, bool] = {}


func extract(pir: GSLProgram) -> void:
	program = pir
	var stages: Array[GLSLFunc] = []
	var moved := {}
	for root in program.roots:
		if root is GLSLFunc and root.name == &"fragment":
			stages.append(root)
		elif root is GLSLSubgraphFunc:
			var body := dependencies(root.input, stages)
			for stage in body:
				moved[stage] = true
			root.build_body(program, body)
	
	if moved.is_empty():
		return
	
	# Keep producers used by another branch of fragment().
	needed.clear()
	stages.reverse()
	for stage in stages:
		if not moved.has(stage) or writes_needed(stage):
			moved.erase(stage)
			require_operands(stage)
	program.roots = program.roots.filter(func(root): return not moved.has(root))


func dependencies(input: InputSocket, stages: Array[GLSLFunc]) -> Array[GLSLFunc]:
	needed.clear()
	program.walk_operands(input, require_local)
	var body: Array[GLSLFunc] = []
	for i in range(stages.size() - 1, -1, -1):
		if writes_needed(stages[i]):
			body.append(stages[i])
			require_operands(stages[i])
	body.reverse()
	return body


func writes_needed(stage: GLSLFunc) -> bool:
	for op in program.linearize(stage.body):
		if op is OpAssign and needed.has(program.resolve(op.lv)):
			return true
		# Calls such as Color Ramp write directly to output sockets.
		if op is RefCall:
			for arg in op.args:
				if arg is OutputSocket and needed.has(program.resolve(arg)):
					return true
	return false


func require_operands(stage: GLSLFunc) -> void:
	for op in program.linearize(stage.body):
		program.walk_operands(op, require_local)


func require_local(operand: GSLFragment) -> void:
	if operand is GSLLocalVar:
		needed[operand] = true

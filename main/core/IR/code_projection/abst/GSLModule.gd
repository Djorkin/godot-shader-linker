@tool
@abstract
class_name GSLModule
extends GSLNode


var registered_definitions: Dictionary[StringName, GSLDefinition] = {}

var eval_graph := GSLVertexDAGGraph.new()


func get_eval_graph() -> GSLVertexDAGGraph:
	return eval_graph


func assign_(a: GSLFragment, b: GSLFragment) -> OpAssign:
	var assign_op := OpAssign.new(a, b)
	return assign_op 


func call_(name: StringName) -> OpCall:
	var call_op := OpCall.new(name)
	return call_op


func in_socket_(name: StringName) -> GSLRef:
	return GSLRef.new(input_definitions.get(name))


func out_socket_(name: StringName) -> GSLRef:
	return GSLRef.new(output_definitions.get(name))


func register_fragment_(frag: GSLFragment) -> void:
	registered_definitions[frag.name] = frag
	if frag is GSLOperation: 
		frag.recurse(add_vertex)


func param_(name: StringName) -> GSLRef:
	return GSLRef.new(registered_definitions.get(name))


func add_vertex(frag: GSLFragment) -> void:
	eval_graph.add_vertex(frag)

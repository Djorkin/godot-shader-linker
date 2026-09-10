@tool
extends GSLOperation
class_name OpCall


var function_name: String
var args: Array[GSLFragment] = []


func _init(_name: String) -> void:
	super()
	function_name = _name


func bind_args(_args) -> OpCall:
	if _args is Array:
		for item in _args:
			if item is GSLFragment:
				args.append(item)
			else:
				push_error("OpCall.bind_args: expected GSLFragment")
		return self
	
	if _args is GSLFragment:
		args = [_args]
		return self
	
	push_error("OpCall.bind_args: bad arg type")
	return self


func get_children() -> Array[GSLFragment]:
	return args


func build_edges(graph: GenericGraph) -> void:
	for arg in args:
		graph.add_edge(Edge.new(arg.get_id(), get_id()))

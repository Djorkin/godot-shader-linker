@tool 
extends GSLOperation
class_name OpFunc



var args: Array[GSLFragment]
var name: String
var body: Array[GSLFragment]


func _init(_name: String = "", _args: Array[GSLFragment] = [], _body: Array[GSLFragment] = []) -> void:
	super()
	name = _name
	args = _args
	body = _body


func get_children() -> Array[GSLFragment]:
	var result := []
	
	result.append_array(args)
	result.append_array(body)
	
	return result


func build_edges(graph: GenericGraph) -> void:
	for arg in args:
		graph.add_edge(Edge.new(arg.get_id(), get_id()))
	
	for body_fragment in body:
		graph.add_edge(Edge.new(get_id(), body_fragment.get_id()))

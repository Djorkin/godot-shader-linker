@tool
extends GSLOperation
class_name OpCall


var function_name: String
var args: Array[GSLFragment] = []


func _init(_name: String) -> void:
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
	for arg in get_children():
		graph.add_edge(Edge.new(arg.get_id(), get_id()))


func convert_into_evaluation() -> String:
	var arg_strings: Array[String] = []
	
	for arg in get_children():
		arg_strings.append(arg.convert_into_evaluation())
	
	var args_str := String(", ").join(arg_strings)
	return "%s(%s)" % [function_name, args_str]


func get_dependencies() -> Array[GSLFragment]:
	return get_children()


func with_children(children: Array[GSLFragment]) -> GSLOperation:
	return copy_identity_to(OpCall.new(function_name).bind_args(children))


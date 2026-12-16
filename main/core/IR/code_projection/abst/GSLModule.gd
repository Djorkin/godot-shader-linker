@tool
@abstract
class_name GSLModule
extends GSLNode


@abstract
func eval_graph() -> Array[GSLFragment]


func graph_(...fragments: Array) -> Array[GSLFragment]:
	var result: Array[GSLFragment] = []
	result.assign(fragments)
	return result


func ensure_setup_eval_graph() -> void: 
	if not _is_setup_done_eval_graph:
		ensure_setup_interface()
		
		for fragment in eval_graph():
			add_vertex(fragment)
		
		_is_setup_done_eval_graph = true

func rebuild():
	super()
	_is_setup_done_eval_graph = false 
	ensure_setup_eval_graph()


#region DSL

func assign_(a: GSLFragment, b: GSLFragment) -> OpAssign:
	return OpAssign.new(a, b) 


func call_(def_name: Variant, args: Array[GSLFragment] = []) -> OpCall:
	var call_op: OpCall = OpCall.new("null_call", [])
	
	if def_name is GSLDefinition:
		call_op = OpCall.new(def_name.get_name(), args)
		return call_op
	
	if def_name is String:
		call_op = OpCall.new(def_name, args)
		return call_op
	
	return call_op


func in_socket_(key: Variant) -> GSLRef:
	var socket: InputSocket = null
	
	if key is StringName:
		socket = get_input_socket_by_name(key)
		return socket
	
	if key is int and key >= 0 and key < get_input_sockets().size():
		socket = get_input_socket_by_index(key)
		return socket
	
	push_error("Invalid input socket key")
	
	return socket


func out_socket_(key: Variant) -> GSLRef:
	var socket: OutputSocket = null
	
	if key is StringName:
		socket = get_output_socket_by_name(key)
		return socket
	
	if key is int and key >= 0 and key < get_output_sockets().size():
		socket = get_output_socket_by_index(key)
		return socket
	
	push_error("Invalid output socket key")
	
	return socket


func local_var_(type: GSLDefinition.Type, name: StringName,) -> GSLLocalVar:
	return GSLLocalVar.new(type, name)


func args_(...args: Array) -> Array[GSLFragment]:
	var result: Array[GSLFragment] = []
	result.assign(args)
	return result


func body_(...frags: Array) -> Array[GSLFragment]:
	var result: Array[GSLFragment] = []
	result.assign(frags)
	return result

#endregion

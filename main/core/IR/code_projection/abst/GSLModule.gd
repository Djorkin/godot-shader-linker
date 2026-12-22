@tool
@abstract
class_name GSLModule
extends GSLNode

var module_evaluation: GSLEvaluation

@abstract
func evaluation() -> GSLEvaluation


func setup_evaluation() -> void:
	if module_evaluation != null:
		return
	
	if node_interface == null:
		logger.log_error("Call setup_interface() before setup_evaluation() for node %s" % get_id())
		return
	
	module_evaluation = evaluation()
	
	for socket in node_interface.get_output_sockets():
		if socket.source == null:
			socket.source = local_var_(socket.type, socket.name)
	
	for socket in node_interface.get_sockets():
		if socket.source != null:
			stamp(socket.source)
	
	for frag in module_evaluation.get_fragments():
		stamp(frag)


func eval_(...frags: Array) -> GSLEvaluation:
	return GSLEvaluation.new(frags)


func shared_(key: StringName, ...frags: Array) -> GSLEvaluation:
	if key == &"":
		logger.log_error("Missing shared key in node %s" % get_id())
		return eval_()
	
	var result := GSLEvaluation.new(frags)
	result.shared_key = key
	return result


func on_output_(outputs: Variant, ...frags: Array) -> GSLEvaluation:
	var keys: Array = outputs if outputs is Array else [outputs]
	if keys.is_empty():
		logger.log_error("Missing output for on_output_ in node %s" % get_id())
		return eval_()
	
	var indices: Array[int] = []
	var sockets := node_interface.get_output_sockets()
	
	for key in keys:
		var index := -1
		if key is int:
			index = key
		elif key is StringName or key is String:
			index = sockets.find(node_interface.get_output_socket_by_name(key))
		elif key is OutputSocket:
			index = sockets.find(key)
		
		if index < 0 or index >= sockets.size():
			logger.log_error("Invalid output %s in node %s" % [key, get_id()])
			return eval_()
		
		indices.append(index)
	
	return GSLEvaluation.new(frags, indices)

#region DSL

# Сейчас контракт слишком обобщенный
# Допустимость операндов нужно будет проверять в процессе семантического анализа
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


func in_socket_(key: Variant) -> InputSocket:
	var socket: InputSocket = null
	
	if key is StringName:
		socket = node_interface.get_input_socket_by_name(key)
		return socket
	
	if key is int and key >= 0 and key < node_interface.get_input_sockets().size():
		socket = node_interface.get_input_socket_by_index(key)
		return socket
	
	logger.log_error("Invalid input socket key")
	
	return socket


func out_socket_(key: Variant) -> OutputSocket:
	var socket: OutputSocket = null
	
	if key is StringName:
		socket = node_interface.get_output_socket_by_name(key)
		return socket
	
	if key is int and key >= 0 and key < node_interface.get_output_sockets().size():
		socket = node_interface.get_output_socket_by_index(key)
		return socket
	
	logger.log_error("Invalid output socket key")
	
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


func rebuild() -> void:
	module_evaluation = null
	super()

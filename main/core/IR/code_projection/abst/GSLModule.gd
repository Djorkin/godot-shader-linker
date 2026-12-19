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
	
	for frag in module_evaluation.get_fragments():
		stamp(frag)


func eval_(...frags: Array) -> GSLEvaluation:
	var result: Array[GSLFragment] = []
	
	for frag in frags:
		if frag is GSLEvaluation:
			result.append_array(frag.get_fragments())
		elif frag is GSLFragment:
			result.append(frag)
		else:
			logger.log_error("Invalid evaluation argument")
	
	return GSLEvaluation.new(result)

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

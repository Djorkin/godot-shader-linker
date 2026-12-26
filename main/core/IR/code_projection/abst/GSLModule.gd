@tool
@abstract
class_name GSLModule
extends GSLNode

var module_evaluation: GSLEvaluation

@abstract
func evaluation() -> GSLEvaluation


func setup_sources() -> void:
	pass


func setup_evaluation() -> void:
	if module_evaluation != null:
		return
	
	if node_interface == null:
		logger.log_error("Call setup_interface() before setup_evaluation() for node %s" % get_id())
		return
	
	setup_sources()
	
	for socket in node_interface.get_output_sockets():
		if socket.source == null:
			socket.source = local_var_(socket.type, socket.name)
	
	module_evaluation = evaluation()
	
	for socket in node_interface.get_sockets():
		if socket.source != null:
			stamp(socket.source)
	
	stamp(module_evaluation)


func eval_(...frags: Array) -> GSLEvaluation:
	return GSLEvaluation.new(frags)


func on_output_(outputs: Array[OutputSocket], ...frags: Array) -> GSLEvaluation:
	return GSLEvaluation.new(frags, outputs)


func on_input_(inputs: Array[InputSocket], ...frags: Array) -> GSLEvaluation:
	var body := GSLEvaluation.new(frags)
	body.bound_inputs = inputs
	return body


#region DSL

# Сейчас некоторые контракты слишком обобщенные
# Допустимость операндов нужно будет проверять в процессе семантического анализа

func assign_(a: GSLFragment, b: GSLFragment) -> OpAssign:
	return OpAssign.new(a, b) 

func access_(operand: GSLFragment, member: StringName) -> OpAccess:
	return OpAccess.new(operand, member)


func txtin_(string: String) -> GSLTxtIn:
	return GSLTxtIn.new(string)


func add_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.ADD, b)


func sub_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.SUBTRACT, b)


func mul_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.MULTIPLY, b)


func div_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.DIVIDE, b)


func eq_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.EQUAL, b)


func ne_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.NOT_EQUAL, b)


func gt_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.GREATER, b)


func lt_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.LESS, b)


func ge_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.GREATER_EQUAL, b)


func le_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.LESS_EQUAL, b)


func and_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.AND, b)


func or_(a: GSLFragment, b: GSLFragment) -> OpBinary:
	return OpBinary.new(a, OpBinary.Operator.OR, b)


func arg_(type: GSLDefinition.Type, name: StringName) -> DefArgument:
	return DefArgument.new(type, name)


func return_(value: GSLFragment) -> OpReturn:
	return OpReturn.new(value)


func ref_(def: GSLDefinition) -> GSLRef:
	return GSLRef.new(def)


func call_(target: GSLFragment, args: Array[GSLFragment] = []) -> RefCall:
	return RefCall.new(target, args)


func in_socket_(key: StringName) -> InputSocket:
	return node_interface.get_input_socket_by_name(key)


func out_socket_(key: StringName) -> OutputSocket:
	return node_interface.get_output_socket_by_name(key)


func local_var_(type: GSLDefinition.Type, name: StringName,) -> GSLLocalVar:
	return GSLLocalVar.new(type, name)

#endregion


func rebuild() -> void:
	module_evaluation = null
	super()

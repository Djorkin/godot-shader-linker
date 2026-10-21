@tool
@abstract
class_name GSLModule
extends GSLNode

var frag_counter: int = 0
var registered_defs: Dictionary[StringName, GSLDefinition] = {}

var ref_by_socket: Dictionary[Socket, GSLRef] = {}
var ref_by_definition: Dictionary[GSLDefinition, GSLRef] = {}

var local_graph := GSLVertexGraph.new()
var eval_roots: Array[GSLOperation] = []


func create_socket(socket: Socket) -> void:
	super(socket)
	stamp(socket)
	stamp(socket.source)
	registered_defs[socket.source.get_name()] = socket.source


func get_eval_graph() -> GSLVertexGraph:
	return local_graph


func get_eval_roots() -> Array[GSLOperation]:
	return eval_roots


func assign_(a: GSLFragment, b: GSLFragment) -> OpAssign:
	var assign_op := OpAssign.new(a, b)
	return assign_op 


func call_(name: StringName) -> OpCall:
	var call_op := OpCall.new(name)
	return call_op


func get_or_create_socket_ref(socket: Socket) -> GSLRef:
	if ref_by_socket.has(socket):
		return ref_by_socket[socket]
	
	var ref := GSLRef.new(socket)
	ref_by_socket[socket] = ref
	
	return ref


func in_socket_(key: Variant) -> GSLRef:
	var socket: InputSocket = null
	
	if key is StringName:
		socket = get_input_socket_by_name(key)
		return get_or_create_socket_ref(socket)
	
	if key is int and key >= 0 and key < get_input_sockets().size():
		socket = get_input_socket_by_index(key)
		return get_or_create_socket_ref(socket)
	
	push_error("Invalid input socket key")
	
	return get_or_create_socket_ref(socket)


func out_socket_(key: Variant) -> GSLRef:
	var socket: OutputSocket = null
	
	if key is StringName:
		socket = get_output_socket_by_name(key)
		return get_or_create_socket_ref(socket)
	
	if key is int and key >= 0 and key < get_output_sockets().size():
		socket = get_output_socket_by_index(key)
		return get_or_create_socket_ref(socket)
	
	push_error("Invalid output socket key")
	
	return get_or_create_socket_ref(socket)	


func register_fragment_(frag: GSLFragment) -> void:
	if frag is GSLDefinition:
		stamp(frag)
		registered_defs[frag.name] = frag
		return
	
	if frag is GSLOperation: 
		frag.recurse(add_vertex)
		return
	
	add_vertex(frag)


func param_(name: StringName) -> GSLRef:
	var definition := registered_defs.get(name)
	
	if ref_by_definition.has(definition):
		return ref_by_definition[definition]
	
	var ref := GSLRef.new(definition)
	ref_by_definition[definition] = ref
	
	return ref


func local_var_(type: GSLDefinition.Type, name: StringName,) -> GSLVar:
	return GSLVar.new(type, name)


func add_vertex(frag: GSLFragment) -> void:
	stamp(frag)
	
	if local_graph.vertex_set.has(frag.get_id()):
		return
	
	local_graph.add_vertex(frag)


# Штамповка: модуль ставит на фрагмент владельца и ID, один раз
func stamp(frag: GSLFragment) -> void:
	if frag.get_id() != "":
		return
	
	frag.set_owner_node_id(get_id())
	frag_counter += 1
	frag.set_id("%s/%d" % [get_id(), frag_counter])

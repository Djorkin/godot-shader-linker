@tool 
extends RefCounted
class_name ProgramAssembler

var logger: GSLLogger = GSLLogger.get_logger()


func assemble(gir: GSLSocketGraph) -> Array[GSLFragment]:
	var pir: Array[GSLFragment] = []
	var interfaces: Array[GSLFragment] = []
	var evals: Array[GSLFragment] = []
	
	apply_gir_dependency(gir)
	
	for node: GSLNode in gir.execution_order():
		interfaces.append_array(node.node_interface.get_sockets())
		node.setup_evaluation()
		evals.append_array(node.module_evaluation.get_fragments())
	
	pir.append_array(interfaces)
	pir.append_array(evals)
	
	return reveal(pir)


func apply_gir_dependency(node_graph: GSLSocketGraph) -> void:
	for link in node_graph.links:
		var source_node: GSLModule = node_graph.get_node(link.source_id)
		var target_node: GSLModule = node_graph.get_node(link.target_id)
		var source_socket: OutputSocket = source_node.node_interface.get_output_sockets()[link.source_socket]
		var target_socket: InputSocket = target_node.node_interface.get_input_sockets()[link.target_socket]
		
		target_socket.source = source_socket.source


func reveal(pool: Array[GSLFragment]) -> Array[GSLFragment]:
	var reveal_pool: Array[GSLFragment] = []
	
	for frag in pool:
		reveal_pool.append(resolve(frag))
	
	return reveal_pool


func resolve(frag: GSLFragment) -> GSLFragment:
	if frag is GSLRef:
		return reveal_reference(frag)
	
	var children: Array[GSLFragment] = []
	
	for child in frag.get_children():
		children.append(resolve(child))
	
	return frag.with_children(children)


func reveal_reference(ref: GSLRef) -> GSLFragment:
	if ref.source is GSLRef:
		return resolve(ref.source)
	
	return ref.source

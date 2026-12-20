@tool 
extends RefCounted
class_name ProgramAssembler

var logger: GSLLogger = GSLLogger.get_logger()


func assemble(gir: GSLSocketGraph) -> Array[GSLFragment]:
	var pir: Array[GSLFragment] = []
	
	for node: GSLNode in gir.execution_order():
		node.setup_evaluation()
		pir.append_array(node.module_evaluation.get_fragments())
	
	apply_gir_dependency(gir)
	
	return reveal(pir)


func apply_gir_dependency(node_graph: GSLSocketGraph) -> void:
	for link in node_graph.links:
		var source_node: GSLModule = node_graph.get_node(link.source_id)
		var target_node: GSLModule = node_graph.get_node(link.target_id)
		var source_socket: OutputSocket = source_node.node_interface.get_output_sockets()[link.source_socket]
		var target_socket: InputSocket = target_node.node_interface.get_input_sockets()[link.target_socket]
		
		var from_type := source_socket.get_type()
		var to_type := target_socket.get_type()
		
		if from_type == to_type:
			target_socket.source = source_socket.source
			continue
		
		var conversion := OpConvert.new(source_socket.source, from_type, to_type, source_socket.get_semantic())
		target_node.stamp(conversion)
		target_socket.source = conversion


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
	if ref.source is GSLRef or ref.source is GSLOperation:
		return resolve(ref.source)
	
	return ref.source

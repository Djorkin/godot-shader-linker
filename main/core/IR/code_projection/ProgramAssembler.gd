@tool 
extends RefCounted
class_name ProgramAssembler

var logger: GSLLogger = GSLLogger.get_logger()


enum Capture { VISITING, DONE }


func assemble(gir: GSLSocketGraph) -> Array[GSLFragment]:
	var pir: Array[GSLFragment] = []
	var states := {}
	var nodes := gir.execution_order()
	
	for node: GSLModule in nodes:
		node.setup_evaluation()
	
	apply_gir_dependency(gir)
	
	for node: GSLModule in nodes:
		if not collect_evaluation(node.module_evaluation, node, gir, pir, states):
			return []
	
	return pir


func collect_evaluation(
	evaluation: GSLEvaluation,
	node: GSLNode,
	graph: GSLSocketGraph,
	pir: Array[GSLFragment],
	states: Dictionary,
	as_dependency: bool = false
) -> bool:
	var active := evaluation.output_indices.is_empty()
	
	for index in evaluation.output_indices:
		if graph.is_output_active(node, index):
			active = true
			break
	
	if not active:
		return true
	
	var key: Variant = evaluation.shared_key if evaluation.shared_key != &"" else evaluation
	if states.get(key) == Capture.VISITING:
		logger.log_error("Cyclic evaluation dependency in node %s" % node.get_id())
		return false
	if (as_dependency or evaluation.shared_key != &"") and states.has(key):
		return true
	
	states[key] = Capture.VISITING
	for item in evaluation.evals:
		if item is GSLEvaluation:
			if not collect_evaluation(item, node, graph, pir, states):
				return false
		else:
			node.stamp(item)
			var fragment := resolve(item, node, graph, pir, states)
			if fragment == null:
				return false
			pir.append(fragment)
	
	states[key] = Capture.DONE
	return true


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


func resolve(
	frag: GSLFragment,
	node: GSLNode = null,
	graph: GSLSocketGraph = null,
	pir: Array[GSLFragment] = [],
	states: Dictionary = {}
) -> GSLFragment:
	if frag is GSLRef:
		if frag.source == null:
			logger.log_error("Missing reference source in node %s" % frag.owner_node_id)
			return null
		if states.has(frag):
			logger.log_error("Cyclic reference in node %s" % frag.owner_node_id)
			return null
		
		states[frag] = Capture.VISITING
		if frag.evaluation != null and graph != null:
			var owner := graph.get_node(frag.owner_node_id) if frag.owner_node_id != "" else node
			if not collect_evaluation(frag.evaluation, owner, graph, pir, states, true):
				return null
		
		var source: GSLFragment = frag.source
		if source is GSLRef or source is GSLOperation:
			source = resolve(source, node, graph, pir, states)
		states.erase(frag)
		return source
	
	var children: Array[GSLFragment] = []
	for child in frag.get_children():
		var resolved := resolve(child, node, graph, pir, states)
		if resolved == null:
			return null
		children.append(resolved)
	
	return frag.with_children(children)

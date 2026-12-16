@tool 
extends RefCounted
class_name ProgramAssembler

var logger: GSLLogger = GSLLogger.get_logger()


func assemble(gir: GSLSocketGraph) -> Array[Vertex]:
	var pir := GSLGraph.new()
	var roots := collect_fragments_and_roots(gir, pir)
	var link_table := connect_gir_links(gir, pir)
	
	build_edges(pir)
	#pir.debug_edges("Program Graph")
	
	var fragments := linearize_graph(pir, roots)
	
	return run_stage(GSLRefStage.new(link_table), fragments)


func collect_fragments_and_roots(gir: GSLSocketGraph, pir: GSLGraph) -> Array[Vertex]:
	var roots: Array[Vertex] = []
	
	for node in gir.execution_order():
		node.ensure_setup_eval_graph()
		
		for fragment in node.get_eval_fragments():
			pir.add_vertex(fragment)
		
		roots.append_array(node.get_eval_roots())
	
	return roots


func connect_gir_links(node_graph: GSLSocketGraph, program_graph: GSLGraph) -> Dictionary[InputSocket, GSLDefinition]:
	var link_table: Dictionary[InputSocket, GSLDefinition] = {}
	
	for link in node_graph.links:
		var source_node: GSLModule = node_graph.get_node(link.source_id)
		var target_node: GSLModule = node_graph.get_node(link.target_id)
		var source_socket := source_node.get_output_sockets()[link.source_socket]
		var target_socket := target_node.get_input_sockets()[link.target_socket]
		
		link_table[target_socket] = source_socket.source
		
		var source_ref: GSLRef = source_node.soc_to_ref.get(source_socket)
		var target_ref: GSLRef = target_node.soc_to_ref.get(target_socket)
		
		add_dependency_edge(program_graph, source_ref, target_ref)
	
	return link_table


func build_edges(graph: GSLGraph) -> void:
	for vertex in graph.vertex_set.values():
		if vertex is not GSLFragment:
			continue
		
		for dependency in vertex.get_dependencies():
			graph.add_edge(Edge.new(dependency.get_id(), vertex.get_id()))
		
		# Тут исключение перепроверь его!
		#if vertex is OpAssign and vertex.lv is GSLRef and vertex.lv.source is OutputSocket:
			#add_dependency_edge(graph, vertex, vertex.lv)


func add_dependency_edge(program_graph: GSLGraph, source: Vertex, target: Vertex) -> void:
	if source == null or target == null:
		return
	
	program_graph.add_edge(Edge.new(source.get_id(), target.get_id()))


func linearize_graph(graph: GSLGraph, roots: Array[Vertex]) -> Array[Vertex]:
	var fragments: Array[Vertex] = []
	var ordered_pool: Array[Vertex] = graph.execution_order_vertex()
	
	for fragment in ordered_pool:
		if fragment is not GSLOperation or roots.has(fragment):
			fragments.append(fragment)
	
	debug_pir(ordered_pool)
	return fragments


func run_stage(stage: GSLStage, fragments_pool: Array[Vertex]) -> Array[Vertex]:
	#logger.log_debug("stage(%s)" % [stage.get_script().get_global_name()])
	return stage.transform(fragments_pool)


func debug_pir(pir: Array[Vertex]) -> void:
	pass
	#logger.log_debug("debug_pir:" )
	#
	#for fragment in pir:
		#
		#logger.log_debug("owner_node_id(%s) fragment(%s (%s))" 
			#% [
				#fragment.owner_node_id, 
				#fragment.get_script().get_global_name(),
				#fragment.id,
			#]
		#)

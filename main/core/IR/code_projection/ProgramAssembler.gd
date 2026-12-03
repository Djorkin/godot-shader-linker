@tool 
extends RefCounted
class_name ProgramAssembler

var logger: GSLLogger = GSLLogger.get_logger()


func assemble(gir: GSLSocketGraph) -> Array[Vertex]:
	var pir: GSLGraph = build_program_graph(gir)
	var roots: Array[Vertex] = get_roots_from_graph(gir)
	var link_table: Dictionary[InputSocket, GSLDefinition] = build_link_table(gir)
	var fragments: Array[Vertex] = linearize_graph(pir, roots)
	var stage: GSLStage = GSLRefStage.new(link_table)
	
	return run_stage(stage, fragments)


func build_program_graph(node_graph: GSLSocketGraph) -> GSLGraph:
	var local_graphs: Array[GSLGraph] = build_eval_graphs(node_graph)
	var program_graph: GSLGraph = collect(local_graphs)
	
	add_link_edges(node_graph, program_graph)
	build_edges(program_graph)
	program_graph.debug_edges("Program Graph")
	
	return program_graph


func linearize_graph(graph: GSLGraph, roots: Array[Vertex]) -> Array[Vertex]:
	var fragments: Array[Vertex] = []
	var ordered_pool: Array[Vertex] = graph.execution_order_vertex()
	
	for fragment in ordered_pool:
		if fragment is not GSLOperation:
			fragments.append(fragment)
		
		if roots.has(fragment):
			fragments.append(fragment)
	
	debug_pir(ordered_pool)
	return fragments


func run_stage(stage: GSLStage, fragments_pool: Array[Vertex]) -> Array[Vertex]:
	var pool := fragments_pool
	
	logger.log_debug("stage(%s)" % [stage.get_script().get_global_name()])
	
	pool = stage.transform(pool)
	
	return pool


func collect(graphs: Array[GSLGraph]) -> GSLGraph:
	var program_graph := GSLGraph.new()
	
	for local_graph in graphs:
		for vertex in local_graph.vertex_set.values():
			program_graph.add_vertex(vertex)
	
	return program_graph


func build_eval_graphs(node_graph: GSLSocketGraph) -> Array[GSLGraph]:
	var local_graphs: Array[GSLGraph] = []
	
	for node in node_graph.execution_order():
		node.ensure_setup_eval_graph()
		local_graphs.append(node.get_eval_graph())
	
	return local_graphs


func get_roots_from_graph(node_graph: GSLSocketGraph) -> Array[Vertex]: 
	var roots: Array[Vertex] = []
	
	for node in node_graph.execution_order(): 
		roots.append_array(node.get_eval_roots())
	
	return roots


func build_link_table(node_graph: GSLSocketGraph) -> Dictionary[InputSocket, GSLDefinition]:
	var link_table: Dictionary[InputSocket, GSLDefinition] = {}
	
	for link in node_graph.links:
		link_table[get_target_socket(node_graph, link)] = get_source_socket(node_graph, link).source
	
	return link_table


func add_link_edges(node_graph: GSLSocketGraph, program_graph: GSLGraph) -> void:
	for link in node_graph.links:
		var source_node: GSLModule = node_graph.get_node(link.source_id)
		var target_node: GSLModule = node_graph.get_node(link.target_id)
		
		var source_ref: GSLRef = source_node.ref_by_socket.get(get_source_socket(node_graph, link))
		var target_ref: GSLRef = target_node.ref_by_socket.get(get_target_socket(node_graph, link))
		
		add_dependency_edge(program_graph, source_ref, target_ref)


func get_source_socket(node_graph: GSLSocketGraph, link: SocketLink) -> OutputSocket:
	return node_graph.get_node(link.source_id).get_output_sockets()[link.source_socket]


func get_target_socket(node_graph: GSLSocketGraph, link: SocketLink) -> InputSocket:
	return node_graph.get_node(link.target_id).get_input_sockets()[link.target_socket]


func add_dependency_edge(program_graph: GSLGraph, source: Vertex, target: Vertex) -> void:
	if source == null or target == null:
		return
	
	program_graph.add_edge(Edge.new(source.get_id(), target.get_id()))


func build_edges(graph: GSLGraph) -> void:
	for vertex in graph.vertex_set.values():
		if vertex is not GSLFragment:
			continue
		
		for dependency in vertex.get_dependencies():
			graph.add_edge(Edge.new(dependency.get_id(), vertex.get_id()))
		
		# Тут исключение перепроверь его!
		if vertex is OpAssign and vertex.lv is GSLRef and vertex.lv.source is OutputSocket:
			add_dependency_edge(graph, vertex, vertex.lv)


func debug_pir(pir: Array[Vertex]) -> void:
	logger.log_debug("debug_pir:" )
	
	for fragment in pir:
		
		logger.log_debug("owner_node_id(%s) fragment(%s (%s))" 
			% [
				fragment.owner_node_id, 
				fragment.get_script().get_global_name(),
				fragment.id,
			]
		)

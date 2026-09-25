@tool 
extends RefCounted
class_name ProgramAssembler


var logger: GslLogger = GslLogger.get_logger()

var stages: Array[GSLStage] = [
	GSLRefStage.new(),
	GSLDefStage.new(),
]

var blocks: Array[GSLBlock] = [
	IncBlock.new(),
	UniformBlock.new(),
	FragmentBlock.new()
]

var blocker := GSLFragmentBlocker.new()


func assemble(node_graph: GSLSocketGraph) -> Array[GSLBlock]:
	var program_graph : GSLVertexGraph = add_vertex_to_graph_from_order(node_graph)
	
	replace_defs_by_links_and_add_depency(node_graph, program_graph)
	build_edges(program_graph)
	program_graph.debug_edges("Program Graph")
	
	var ordered_pool : Array[Vertex] = program_graph.execution_order_vertex()
	debug_pir(ordered_pool)
	
	var roots: Array[Vertex] = get_roots_from_graph(node_graph)
	var ordered_roots: Array[Vertex] = []
	
	for fragment in ordered_pool:
		if fragment is not GSLOperation:
			ordered_roots.append(fragment)
		
		if roots.has(fragment):
			ordered_roots.append(fragment)
	
	ordered_roots = run_stage_passes(ordered_roots)
	
	var pir_blocks: Array[GSLBlock] = blocker.build_blocks(blocks, ordered_roots)
	
	return pir_blocks


func run_stage_passes(fragments_pool: Array[Vertex]) -> Array[Vertex]:
	var pool: Array[Vertex] = fragments_pool
	
	for stage in stages:
		logger.log_debug("\nProgramAssembler -> run_stage_passes: stage(%s)" 
			% [stage.get_script().get_global_name()])
		pool = stage.transform(pool)
		
	
	return pool


#func find_stage_from_parent(fragment_type: Script) -> GSLStage:
#	var current := fragment_type
#	
#	while current != null:
#		if stages.has(current):
#			return stages[current]
#		
#		current = current.get_base_script()
#	
#	return null


func add_vertex_to_graph_from_order(node_graph: GSLSocketGraph) -> GSLVertexGraph:
	var program_graph := GSLVertexGraph.new()
	
	for node in node_graph.execution_order():
		var eval_graph : GSLVertexGraph = node.get_eval_graph()
		
		for vertex in eval_graph.vertex_set.values():
			program_graph.add_vertex(vertex)
		
		eval_graph.debug_vertices("Eval Graph")
	
	return program_graph


func get_roots_from_graph(node_graph: GSLSocketGraph) -> Array[Vertex]: 
	var roots: Array[Vertex] = []
	
	for node in node_graph.execution_order(): 
		roots.append_array(node.get_eval_roots())
	
	return roots


func replace_defs_by_links_and_add_depency(node_graph: GSLSocketGraph, program_graph: GSLVertexGraph) -> void:
	for link in node_graph.links:
		var source_node: GSLNode = node_graph.get_node(link.source_id)
		var target_node: GSLNode = node_graph.get_node(link.target_id)
		
		var source_socket: OutputSocket = source_node.get_output_sockets()[link.source_socket]
		var target_socket: InputSocket = target_node.get_input_sockets()[link.target_socket]
		
		target_socket.source = source_socket.source
		
		var source_ref: GSLRef = source_node.ref_by_socket.get(source_socket)
		var target_ref: GSLRef = target_node.ref_by_socket.get(target_socket)
		
		program_graph.add_edge(Edge.new(source_ref.get_id(), target_ref.get_id()))


func debug_pir(pir: Array[Vertex]) -> void:
	logger.log_debug("\nProgramAssembler -> debug_pir:\n" )
	
	for fragment in pir:
		
		logger.log_debug("owner_node_id(%s) fragment(%s (%s))" 
			% [
				fragment.owner_node_id, 
				fragment.get_script().get_global_name(),
				fragment.id,
			]
		)


func build_edges(graph: GSLVertexGraph) -> void:
	for vertex in graph.vertex_set.values():
		if vertex is not GSLFragment:
			continue
		
		for dependency in vertex.get_dependencies():
			graph.add_edge(Edge.new(dependency.get_id(), vertex.get_id()))

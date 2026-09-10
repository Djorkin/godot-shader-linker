@tool 
extends RefCounted
class_name ProgramAssembler

var logger: GslLogger = GslLogger.get_logger()

func assemble(node_graph: GSLSocketDAGGraph) -> GSLVertexDAGGraph:
	var program_graph := GSLVertexDAGGraph.new()
	var refs_by_source := {}
	
	for node in node_graph.execution_order():
		var eval_graph : GSLVertexDAGGraph = node.get_eval_graph()
		
		for vertex in eval_graph.vertex_set.values():
			vertex.set_owner_node_id(node.get_id())
			program_graph.add_vertex(vertex)
			if vertex is GSLRef:
				refs_by_source[vertex.source] = vertex
		
		debug_edges_and_vertices(eval_graph)
	
	for link in node_graph.links:
		var source_node := node_graph.get_node(link.source_id)
		var target_node := node_graph.get_node(link.target_id)
		
		var source_socket := source_node.get_output_sockets()[link.source_socket]
		var target_socket := target_node.get_input_sockets()[link.target_socket]
		
		var source_ref: GSLRef = refs_by_source[source_socket]
		var target_ref: GSLRef = refs_by_source[target_socket]
		
		target_ref.source = source_ref
	
	build_edges(program_graph)
	program_graph.topo_sort()
	
	debug_edges_and_vertices(program_graph)
	
	return program_graph


func debug_edges_and_vertices(graph: GSLVertexDAGGraph) -> void:
	logger.log_debug("\nProgramAssembler -> debug_edges_and_vertices: graph(%s) \n" 
		% [graph.get_script().get_global_name()])
	
	for edge in graph.edges:
		logger.log_debug("owner_node_id(%s) edge(%s (%s) -> %s (%s))" 
			% [
				graph.vertex_set[edge.source_id].owner_node_id, 
				graph.vertex_set[edge.source_id].get_script().get_global_name(), 
				edge.source_id,
				graph.vertex_set[edge.target_id].get_script().get_global_name(),
				edge.target_id,
			]
			)
	
	for vertex in graph.vertex_set.values():
		logger.log_debug("owner_node_id(%s) vertex(%s (%s))" 
			% [vertex.owner_node_id, vertex.get_script().get_global_name(), vertex.id])



func build_edges(eval_graph: GSLVertexDAGGraph) -> void:
	for vertex in eval_graph.vertex_set.values():
		vertex.build_edges(eval_graph)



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
#

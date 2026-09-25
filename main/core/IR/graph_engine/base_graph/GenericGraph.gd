@tool
@abstract
class_name GenericGraph
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()

var vertex_set: Dictionary[String, Vertex] = {}
var edges: Array[Edge] = []

var outgoing := {} # forward edges
var incoming := {} # reverse edges


func add_vertex(vertex: Vertex) -> void:
	if vertex == null:
		logger.log_error("GenericGraph -> add_vertex: vertex is null")
		return
	
	var id := vertex.get_id()
	
	if id == "" or vertex_set.has(id):
		logger.log_error("GenericGraph -> add_vertex: vertex(%s) id is empty or already exists" % [vertex.get_script().get_global_name()])
		return
	
	vertex_set[id] = vertex
	outgoing[id] = []
	incoming[id] = []


func get_vertex(vertex_id: String) -> Vertex:
	return vertex_set.get(vertex_id, null)


func add_edge(edge: Edge) -> void:
	if edge == null:
		logger.log_error("GenericGraph -> add_edge: edge is null")
		return
	
	var from_id := edge.source_id
	var to_id := edge.target_id
	
	if not vertex_set.has(from_id) or not vertex_set.has(to_id):
		logger.log_error("GenericGraph -> add_edge: source(%s) or target(%s) vertex not found" % [from_id, to_id])
		return
	
	if to_id in outgoing[from_id]:
		return
	
	edges.append(edge)
	outgoing[from_id].append(to_id)
	incoming[to_id].append(from_id)


func get_outgoing_ids(id: String) -> Array[String]:
	var raw: Array = outgoing.get(id, [])
	var result: Array[String] = []
	
	for value in raw:
		result.append(String(value))
	
	return result


func get_incoming_ids(id: String) -> Array[String]:
	var raw: Array = incoming.get(id, [])
	var result: Array[String] = []
	
	for value in raw:
		result.append(String(value))
	
	return result


# Topological sort (Kahn's algorithm)
func topo_sort_subset(keep_ids: Dictionary) -> Array[String]:
	var indeg: Dictionary = {}
	var queue: Array[String] = []
	
	var sorted_ids := vertex_set.keys().duplicate()
	sorted_ids.sort()
	
	for id in sorted_ids:
		if not keep_ids.has(id): 
			continue
		
		var count: int = 0
		
		for prev_id in get_incoming_ids(id):
			if keep_ids.has(prev_id):
				count += 1
		
		indeg[id] = count
		if count == 0:
			queue.append(id)
	
	var order: Array[String] = []
	var i: int = 0
	
	while i < queue.size():
		var id: String = queue[i]
		i += 1
		order.append(id)
		
		for target_id in get_outgoing_ids(id):
			if not keep_ids.has(target_id): 
				continue
			
			indeg[target_id] = int(indeg[target_id]) - 1
			
			if int(indeg[target_id]) == 0:
				queue.append(target_id)
	
	if order.size() != indeg.size():
		logger.log_warning("GenericGraph: cycle detected - ordered=%d expected=%d" % [order.size(), indeg.size()])
	
	return order


func topo_sort() -> Array[String]:
	var keep: Dictionary = {}
	
	for id in vertex_set.keys():
		keep[id] = true
	
	return topo_sort_subset(keep)


func execution_order_vertex() -> Array[Vertex]:
	var order_ids := topo_sort()
	var out: Array[Vertex] = []
	
	for id in order_ids:
		var vertex := get_vertex(id)
		
		if vertex != null and vertex is Vertex:
			out.append(vertex)
	
	return out


func clear_edges() -> void:
	edges.clear()
	for id in vertex_set.keys():
		outgoing[id] = []
		incoming[id] = []


func debug_vertices(name: String = "") -> void:
	logger.log_debug("\n debug_vertices: graph(%s) \n" % [name])
	
	for vertex in vertex_set.values():
		logger.log_debug("owner_node_id(%s) vertex(%s (%s))" 
			% [vertex.owner_node_id, vertex.get_script().get_global_name(), vertex.id])


func debug_edges(name: String = "") -> void:
	logger.log_debug("\n debug_edges: graph(%s) \n" % [name])
	
	if edges.size() == 0:
		logger.log_debug("No edges in graph")
		return
	
	for edge in edges:
		logger.log_debug("owner_node_id(%s) edge(%s (%s) -> %s (%s))" 
			% [
				vertex_set[edge.source_id].owner_node_id, 
				vertex_set[edge.source_id].get_script().get_global_name(), 
				edge.source_id,
				vertex_set[edge.target_id].get_script().get_global_name(),
				edge.target_id,
			]
			)



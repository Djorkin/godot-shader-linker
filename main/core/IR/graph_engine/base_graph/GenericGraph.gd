@tool
@abstract
class_name GenericGraph
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()

var nodes: Dictionary[String, Vertex] = {}
var edges: Array[Edge] = []

var outgoing := {} # forward edges
var incoming := {} # reverse edges


func add_node(node: Vertex) -> void:
	if node == null:
		return
	
	var id := node.get_id()
	
	if id == "" or nodes.has(id):
		return
	
	nodes[id] = node
	outgoing[id] = []
	incoming[id] = []


func add_edge(edge: Edge) -> void:
	if edge == null:
		return
	
	var from_id := edge.source_id
	var to_id := edge.target_id
	
	if not nodes.has(from_id) or not nodes.has(to_id):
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
	
	var sorted_ids := nodes.keys().duplicate()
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
	
	for id in nodes.keys():
		keep[id] = true
	
	return topo_sort_subset(keep)


func clear_edges() -> void:
	edges.clear()
	for id in nodes.keys():
		outgoing[id] = []
		incoming[id] = []

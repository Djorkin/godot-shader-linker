@tool
class_name GSLGraph
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()

var nodes_by_node_id := {} # node_id -> GSLGraphNode
var node_id_by_node := {} # GSLGraphNode -> node_id
var nodes: Array[GSLGraphNode] = [] # points

var source_by_target := {} # 1:1 mapping !!!
var targets_by_source := {} # 1:N mapping
var links: Array[SocketLink] = [] # edges

var node_ids: Array[String] = [] # list
var outgoing := {} # forward edges
var incoming := {} # reverse edges

var deps_dirty: bool = true


func add_node(node_id: String, node: GSLGraphNode) -> void:
	if node_id == "": 
		return
	
	nodes_by_node_id[node_id] = node
	node_id_by_node[node] = node_id
	
	if not nodes.has(node):
		nodes.append(node)
	
	deps_dirty = true


func get_node(node_id: String) -> GSLGraphNode:
	return nodes_by_node_id.get(node_id, null)


func add_link(link: SocketLink) -> void:
	if link == null:
		return
	
	var source_key: String = socket_key(link.source_node_id, link.source_socket)
	var target_key: String = socket_key(link.target_node_id, link.target_socket)
	
	if source_by_target.has(target_key):
		logger.log_warning("GSLGraph: multiple sources for input: %s" % [target_key])
	
	source_by_target[target_key] = source_key
	
	if not targets_by_source.has(source_key):
		targets_by_source[source_key] = []
	
	targets_by_source[source_key].append(target_key)
	
	links.append(link)
	deps_dirty = true


func socket_key(node_id: String, socket_index: int) -> String:
	return "%s:%d" % [node_id, socket_index]


func set_links(new_links: Array[SocketLink]) -> void:
	links.clear()
	source_by_target.clear()
	targets_by_source.clear()
	
	for item in new_links:
		add_link(item)
	
	deps_dirty = true


func ensure_dependency_graph() -> void:
	if not deps_dirty: 
		return
	
	node_ids.clear()
	outgoing.clear()
	incoming.clear()
	
	for key in nodes_by_node_id.keys():
		node_ids.append(key)
	node_ids.sort()
	
	for id in node_ids:
		outgoing[id] = []
		incoming[id] = []
	
	for link in links:
		if link == null: 
			continue
		
		var source_id: String = link.source_node_id
		var target_id: String = link.target_node_id
		
		if source_id == "" or target_id == "": 
			continue
		if not outgoing.has(source_id) or not incoming.has(target_id): 
			continue
		
		var out_arr: Array = outgoing.get(source_id, [])
		if not out_arr.has(target_id):
			out_arr.append(target_id)
			outgoing[source_id] = out_arr
		
		var in_arr: Array = incoming.get(target_id, [])
		if not in_arr.has(source_id):
			in_arr.append(source_id)
			incoming[target_id] = in_arr
	
	deps_dirty = false


func get_upstream_ids(root_id: String) -> Array[String]:
	ensure_dependency_graph()
	
	if not nodes_by_node_id.has(root_id):
		return []
	
	var visited: Dictionary = {}
	var queue: Array[String] = []
	
	queue.append(root_id)
	visited[root_id] = true
	
	var i: int = 0
	while i < queue.size():
		var id: String = queue[i]
		i += 1
		
		for prev_id in get_incoming_ids(id):
			if not visited.has(prev_id):
				visited[prev_id] = true
				queue.append(prev_id)
	
	var result: Array[String] = []
	
	for id in visited.keys():
		result.append(id)
	
	return result


# Topological sort (Kahn's algorithm)
func topo_sort_subset(keep_ids: Dictionary) -> Array[String]:
	ensure_dependency_graph()
	
	var indeg: Dictionary = {}
	var queue: Array[String] = []
	
	for id in node_ids:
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
		logger.log_warning("GSLGraph: cycle detected - ordered=%d expected=%d" % [order.size(), indeg.size()])
	
	return order


func execution_order() -> Array[GSLGraphNode]:
	ensure_dependency_graph()
	
	var order_ids: Array[String] = topo_sort()
	var out: Array[GSLGraphNode] = []
	
	for id in order_ids:
		var node: GSLGraphNode = get_node(id)
		if node != null:
			out.append(node)
	
	return out


func upstream_nodes(root: GSLGraphNode) -> Array[GSLGraphNode]:
	if root == null: 
		return []
	
	var root_id: String = node_id_by_node.get(root, "")
	var ids: Array[String] = get_upstream_ids(root_id)
	var keep: Dictionary = {}
	
	for id in ids:
		keep[id] = true
	
	var order_ids: Array[String] = topo_sort_subset(keep)
	var out: Array[GSLGraphNode] = []
	
	for id in order_ids:
		var node: GSLGraphNode = get_node(id)
		
		if node != null:
			out.append(node)
	
	return out


func upstream_subgraph(root: GSLGraphNode) -> GSLGraph:
	if root == null:
		return GSLGraph.new()
	
	var ids: Array[String] = []
	
	for node in upstream_nodes(root):
		var id := node_id_by_node.get(node, "")
		if id != "":
			ids.append(id)
	
	return make_subgraph(ids)


func dependencies_of(root: GSLGraphNode) -> Array[GSLGraphNode]:
	var result := upstream_nodes(root)
	result.erase(root)
	return result


func make_subgraph(keep_ids: Array[String]) -> GSLGraph:
	var result: GSLGraph = GSLGraph.new()
	var keep: Dictionary = {}
	
	for id in keep_ids:
		keep[id] = true
	
	for node in nodes:
		if node == null: 
			continue
		
		var node_id: String = node_id_by_node.get(node, "")
		
		if keep.has(node_id):
			result.add_node(node_id, node)
	
	var filtered_links: Array[SocketLink] = []
	
	for link in links:
		if link == null: 
			continue
		
		var source_id: String = link.source_node_id
		var target_id: String = link.target_node_id
		
		if keep.has(source_id) and keep.has(target_id):
			filtered_links.append(link)
	
	result.set_links(filtered_links)
	
	return result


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


func topo_sort() -> Array[String]:
	ensure_dependency_graph()
	var keep: Dictionary = {}
	
	for id in node_ids:
		keep[id] = true
	
	return topo_sort_subset(keep)


func get_root_nodes() -> Array[GSLGraphNode]:
	var roots: Array[GSLGraphNode] = []
	
	for node in nodes:
		if node != null and node.is_root_node():
			roots.append(node)
	
	return roots


#region interactions

func is_input_active(node: GSLGraphNode, input_index: int) -> bool:
	return has_connection(node, input_index, true)


func is_output_active(node: GSLGraphNode, output_index: int) -> bool:
	return has_connection(node, output_index, false)


func get_node_id(node: GSLGraphNode) -> String:
	return node_id_by_node.get(node, "")


func get_input_socket(node: GSLGraphNode, input_index: int) -> InputSocket:
	var sockets: Array[InputSocket] = node.get_input_sockets()
	
	if input_index < 0 or input_index >= sockets.size():
		return null
	
	return sockets[input_index]


func get_input_source_link(node: GSLGraphNode, input_index: int) -> Dictionary:
	var node_id: String = node_id_by_node.get(node, "")
	if node_id == "":
		return {}
	
	var target_key := socket_key(node_id, input_index)
	var source_key: String = source_by_target.get(target_key, "")
	if source_key == "":
		return {}
	
	return parse_socket_key(source_key)


func get_output_socket_name_by_index(node: GSLGraphNode, output_index: int) -> String:
	var output_sockets: Array[OutputSocket] = node.get_output_sockets()
	if output_index < 0 or output_index >= output_sockets.size():
		return ""
	
	return output_sockets[output_index].socket_name


func has_connection(node: GSLGraphNode, socket_index: int, is_input: bool) -> bool:
	var node_id := get_node_id(node)
	if node_id == "":
		return false
	
	var key := socket_key(node_id, socket_index)
	
	if is_input:
		return source_by_target.has(key)
	
	return targets_by_source.has(key)


func select_active_root(root_node_id: String = "") -> GSLGraphNode:
	var root_nodes: Array[GSLGraphNode] = get_root_nodes()
	
	if root_nodes.is_empty():
		return null
	
	if root_node_id != "":
		var explicit_root: GSLGraphNode = get_node(root_node_id)
		
		if explicit_root == null:
			return null
		
		if not explicit_root.is_root_node():
			return null
		
		return explicit_root
	
	if root_nodes.size() == 1:
		return root_nodes[0]
	
	return null


func parse_socket_key(socket_key: String) -> Dictionary:
	var parts := socket_key.rsplit(":", false, 1)
	
	if parts.size() != 2:
		return {}
	
	if not parts[1].is_valid_int():
		return {}
	
	return {"node_id": parts[0], "socket_index": parts[1].to_int()}

#endregion

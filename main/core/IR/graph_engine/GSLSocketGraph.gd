@tool
class_name GSLSocketGraph
extends GSLGraph

var links: Array[SocketLink] = []

var source_by_target: Dictionary[String, String] = {}  # 1:1 mapping !!!
var targets_by_source: Dictionary[String, Array] = {}  # 1:N mapping


func get_node(node_id: String) -> GSLNode:
	return vertex_set.get(node_id, null)


func add_node(vertex: Vertex) -> void:
	super.add_vertex(vertex)


func add_link(link: SocketLink) -> void:
	if link == null:
		return
	
	var source_key := socket_key(link.source_id, link.source_socket)
	var target_key := socket_key(link.target_id, link.target_socket)
	
	if source_by_target.has(target_key):
		logger.log_warning("GSLSocketGraph: multiple sources for input: %s" % [target_key])
		return
	
	source_by_target[target_key] = source_key
	
	if not targets_by_source.has(source_key):
		targets_by_source[source_key] = []
	
	targets_by_source[source_key].append(target_key)
	
	links.append(link)
	super.add_edge(link)


func socket_key(node_id: String, socket_index: int) -> String:
	return "%s:%d" % [node_id, socket_index]


func set_links(new_links: Array[SocketLink]) -> void:
	links.clear()
	source_by_target.clear()
	targets_by_source.clear()
	super.clear_edges()
	
	for item in new_links:
		add_link(item)


func execution_order() -> Array[GSLNode]:
	var order_ids := topo_sort()
	var out: Array[GSLNode] = []
	
	for id in order_ids:
		var node := get_node(id)
		
		if node != null and node is GSLNode:
			out.append(node)
	
	return out


func get_upstream_ids(root_id: String) -> Array[String]:
	var visited: Dictionary = {}
	var queue: Array[String] = [root_id]
	visited[root_id] = true
	
	var i := 0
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


func upstream_nodes(root: GSLNode) -> Array[GSLNode]:
	if root == null:
		return []
	
	var root_id := root.get_id()
	
	if root_id == "":
		return []
	
	var ids := get_upstream_ids(root_id)
	var keep := {}
	
	for id in ids:
		keep[id] = true
	
	var order_ids := topo_sort_subset(keep)
	var out: Array[GSLNode] = []
	
	for id in order_ids:
		var node := get_node(id)
		if node != null:
			out.append(node)
	
	return out


func dependencies_of(root: GSLNode) -> Array[GSLNode]:
	var result := upstream_nodes(root)
	result.erase(root)
	
	return result


func make_subgraph(keep_ids: Array[String]) -> GSLSocketGraph:
	var result := GSLSocketGraph.new()
	var keep := {}
	
	for id in keep_ids:
		keep[id] = true
	
	for node: GSLNode in vertex_set.values():
		if node == null:
			continue
		
		var node_id := node.get_id()
		
		if keep.has(node_id):
			result.add_node(node)
	
	var filtered_links: Array[SocketLink] = []
	
	for link: SocketLink in links:
		if link == null:
			continue
		
		if keep.has(link.source_id) and keep.has(link.target_id):
			filtered_links.append(link)
	
	result.set_links(filtered_links)
	
	return result


func has_connection(node: GSLNode, socket_index: int, is_input: bool) -> bool:
	var node_id := node.get_id()
	
	if node_id == "":
		return false
	
	var key := socket_key(node_id, socket_index)
	
	if is_input:
		return source_by_target.has(key)
	
	return targets_by_source.has(key)


func parse_socket_key(socket_key: String) -> Dictionary:
	var parts := socket_key.rsplit(":", false, 1)
	
	if parts.size() != 2:
		return {}
	
	if not parts[1].is_valid_int():
		return {}
	
	return {"node_id": parts[0], "socket_index": parts[1].to_int()}


func get_root_nodes() -> Array[GSLNode]:
	var roots: Array[GSLNode] = []
	
	for node in vertex_set.values():
		if node != null and node.is_root_node():
			roots.append(node)
	
	return roots


func is_input_active(node: GSLNode, input_index: int) -> bool:
	return has_connection(node, input_index, true)


func is_output_active(node: GSLNode, output_index: int) -> bool:
	return has_connection(node, output_index, false)


func get_input_socket(node: GSLNode, input_index: int) -> InputSocket:
	var sockets: Array[InputSocket] = node.node_interface.get_input_sockets()
	
	if input_index < 0 or input_index >= sockets.size():
		return null
	
	return sockets[input_index]


func get_input_source_link(node: GSLNode, input_index: int) -> Dictionary:
	var node_id: String = node.get_id()
	
	if node_id == "":
		return {}
	
	var target_key := socket_key(node_id, input_index)
	var source_key: String = source_by_target.get(target_key, "")
	
	if source_key == "":
		return {}
	
	return parse_socket_key(source_key)


func get_output_socket_name_by_index(node: GSLNode, output_index: int) -> String:
	var output_sockets: Array[OutputSocket] = node.node_interface.get_output_sockets()
	
	if output_index < 0 or output_index >= output_sockets.size():
		return ""
	
	return output_sockets[output_index].get_name()


func select_active_root(root_node_id: String = "") -> GSLNode:
	var root_nodes: Array[GSLNode] = get_root_nodes()
	
	if root_nodes.is_empty():
		return null
	
	if root_node_id != "":
		var explicit_root: GSLNode = get_node(root_node_id)
		
		if explicit_root == null:
			return null
		
		if not explicit_root.is_root_node():
			return null
		
		return explicit_root
	
	if root_nodes.size() == 1:
		return root_nodes[0]
	
	return null


func upstream_subgraph(root: GSLNode) -> GSLSocketGraph:
	if root == null:
		return GSLSocketGraph.new()
	
	var ids: Array[String] = []
	
	for node in upstream_nodes(root):
		var id := node.get_id()
		if id != "":
			ids.append(id)
	
	return make_subgraph(ids)

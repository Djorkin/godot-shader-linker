@tool
class_name GSLSocketGraph
extends GSLGraph

var links: Array[SocketLink] = []

var source_by_target: Dictionary[InputSocket, OutputSocket] = {} # 1:1 !!!
var targets_by_source: Dictionary[OutputSocket, Array] = {} # 1:N


func get_node(node_id: String) -> GSLNode:
	return vertex_set.get(node_id, null)


func add_node(node: GSLNode) -> void:
	super.add_vertex(node)


func add_link(link: SocketLink) -> void:
	if link == null:
		return
	
	var source_node := get_node(link.source_id)
	var target_node := get_node(link.target_id)
	
	if source_node == null or target_node == null:
		logger.log_warning("GSLSocketGraph: missing node for link")
		return
	
	var outputs := source_node.node_interface.get_output_sockets()
	var inputs := target_node.node_interface.get_input_sockets()
	
	if link.source_socket < 0 or link.source_socket >= outputs.size():
		logger.log_warning("GSLSocketGraph: invalid output index %d on node %s" % [link.source_socket, link.source_id])
		return
	
	if link.target_socket < 0 or link.target_socket >= inputs.size():
		logger.log_warning("GSLSocketGraph: invalid input index %d on node %s" % [link.target_socket, link.target_id])
		return
	
	var source := outputs[link.source_socket]
	var target := inputs[link.target_socket]
	
	if source_by_target.has(target):
		logger.log_warning("GSLSocketGraph: multiple sources for input %s on node %s" % [target.name, link.target_id])
		return
	
	source_by_target[target] = source
	
	if not targets_by_source.has(source):
		targets_by_source[source] = []
	
	targets_by_source[source].append(target)
	
	links.append(link)
	super.add_edge(link)


func set_links(new_links: Array[SocketLink]) -> void:
	links = []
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


func get_root_nodes() -> Array[GSLNode]:
	var roots: Array[GSLNode] = []
	
	for node in vertex_set.values():
		if node != null and node.is_root_node():
			roots.append(node)
	
	return roots


func is_input_active(socket: InputSocket) -> bool:
	return source_by_target.has(socket)


func is_output_active(socket: OutputSocket) -> bool:
	return targets_by_source.has(socket)


func get_input_socket(node: GSLNode, input_index: int) -> InputSocket:
	var sockets: Array[InputSocket] = node.node_interface.get_input_sockets()
	
	if input_index < 0 or input_index >= sockets.size():
		return null
	
	return sockets[input_index]


func upstream_subgraph(root: GSLNode) -> GSLSocketGraph:
	if root == null:
		return GSLSocketGraph.new()
	
	var ids: Array[String] = []
	
	for node in upstream_nodes(root):
		var id := node.get_id()
		if id != "":
			ids.append(id)
	
	return make_subgraph(ids)

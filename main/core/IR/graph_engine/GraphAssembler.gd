@tool
class_name GraphAssembler
extends RefCounted

var logger: GSLLogger = GSLLogger.get_logger()


var pending_rebuild_nodes: Array[GSLNode] = []
var node_id_transport := {}
var node_counter: int = 0


func assemble(data: Dictionary, registry: LibraryRegistry = null) -> GSLSocketGraph:
	var graph := GSLSocketGraph.new()
	
	create_nodes(graph, data["nodes"], registry)
	
	logger.log_debug("Nodes:" + GSLLogger.pretty_debug(data["nodes"]) + "\n")
	logger.log_debug("Links:\n" + GSLLogger.pretty_debug(data["links"]) + "\n")
	
	connect_links(graph, data["links"])
	regenerate_graph(graph)
	
	logger.log_debug("transport nodes: %s" % str(node_id_transport))
	
	return graph


func regenerate_graph(graph: GSLSocketGraph) -> void: 
	if pending_rebuild_nodes == []:
		return
	
	for node in pending_rebuild_nodes: 
		node.rebuild()
	
	var updated_links: Array[SocketLink] = []
	
	for link in graph.links:
		var source_node: GSLNode = graph.get_node(link.source_id)
		var target_node: GSLNode = graph.get_node(link.target_id)
		
		var output_sockets: Array[OutputSocket] = source_node.node_interface.get_output_sockets()
		var input_sockets: Array[InputSocket] = target_node.node_interface.get_input_sockets()
		
		if link.source_socket < 0 or link.source_socket >= output_sockets.size():
			log_and_skip(link, "drop link %s[%d] -> %s[%d], invalid source socket index")
			continue
		
		if link.target_socket < 0 or link.target_socket >= input_sockets.size():
			log_and_skip(link, "drop link %s[%d] -> %s[%d], invalid target socket index")
			continue
		
		var from_type = output_sockets[link.source_socket].get_type()
		var to_type = input_sockets[link.target_socket].get_type()
		
		if not SocketCompatibility.is_compatible(from_type, to_type):
			log_and_skip(link, "drop link %s[%d] -> %s[%d], incompatible types: %s -> %s", [from_type, to_type])
			continue
		
		updated_links.append(link)
	
	graph.set_links(updated_links)
	pending_rebuild_nodes.clear()


func create_nodes(graph: GSLSocketGraph, data_nodes: Array, registry: LibraryRegistry) -> void:
	for node_dict in data_nodes:
		if typeof(node_dict) != TYPE_DICTIONARY:
			continue
		
		var transport_id: String = str(node_dict.get("id", ""))
		
		if transport_id == "" or not node_dict.has("class"):
			continue
		
		var node := create_node(registry, node_dict["class"], node_dict.get("params", {}))
		
		if node == null:
			continue
		
		node_id_transport[transport_id] = node.id
		
		node.connect("request_rebuild", Callable(self, "add_pending_rebuild_nodes"))
		graph.add_node(node)


func create_node(registry: LibraryRegistry, class_node: String, params: Dictionary = {}) -> GSLNode:
	if registry == null:
		logger.log_error("GraphAssembler: missing registry for %s" % class_node)
		return null
	
	var script_node: GDScript = registry.get_node_script(class_node)
	if script_node == null:
		return null
	
	var node: GSLNode = script_node.new()
	
	node_counter += 1
	node.set_id("%d" % node_counter)
	node.setup_interface(params)
	apply_params(node, params)
	
	return node


func add_pending_rebuild_nodes(node: GSLNode) -> void:
	if pending_rebuild_nodes.has(node):
		return
	
	pending_rebuild_nodes.append(node)


func apply_params(node: GSLNode, params: Dictionary) -> void:
	for socket in node.node_interface.get_input_sockets():
		var key := String(socket.get_name()).to_lower().replace(" ", "_")
		if params.has(key):
			socket.replace_socket_value(params[key])


func connect_links(graph: GSLSocketGraph, links) -> void:
	for item in links:
		if typeof(item) == TYPE_STRING:
			var parts := (item as String).split(",")
			
			if parts.size() < 4: 
				continue
			
			var source_runtime_id := node_id_transport.get(parts[0], "")
			var target_runtime_id := node_id_transport.get(parts[2], "")
			
			if source_runtime_id == "" or target_runtime_id == "":
				continue
			
			var link := SocketLink.new(source_runtime_id, int(parts[1]), target_runtime_id, int(parts[3]))
			
			graph.add_link(link)


func log_and_skip(link: SocketLink, reason: String, extra_args: Array = []) -> void:
	var base_args = [link.source_id, link.source_socket, link.target_id, link.target_socket]
	logger.log_warning(reason % (base_args + extra_args))

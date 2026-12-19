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
	
	apply_all_params(graph, data["nodes"])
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
		
		if transport_id == "": 
			continue
		
		var node: GSLNode = instantiate_node(node_dict, registry)
		
		if node == null:
			continue
		
		node_id_transport[transport_id] = node.id
		
		node.connect("request_rebuild", Callable(self, "add_pending_rebuild_nodes"))
		graph.add_node(node)


func instantiate_node(node_dict: Dictionary, registry: LibraryRegistry) -> GSLNode:
	var node: GSLNode = null
	#logger.log_(str(node_dict))
	#if node_dict.has("lib_id") and node_dict.has("node_id"):
		#node = registry.create_node(
			#String(node_dict.get("lib_id", "")),
			#String(node_dict.get("node_id", ""))
		#)
	
	# TEMP: Old transport payloads still use "class" instead of "lib_id/node_id".
	if node == null and node_dict.has("class"):
		node = create_node(registry, String(node_dict.get("class", "")), node_dict.get("params", {}))
	
	return node


func create_node(registry: LibraryRegistry, class_node: String, params: Dictionary = {}) -> GSLNode:
	if registry == null:
		logger.log_error("GraphAssembler: missing registry for %s" % class_node)
		return null
	
	var script_node: GDScript = registry.get_node_script(class_node)
	if script_node == null:
		return null
	
	var node: GSLNode = script_node.new()
	var node_selector := node.select()
	
	if node_selector != null:
		var variant_script := node_selector.resolve(params)
		if variant_script == null:
			logger.log_error("GraphAssembler: no variant for selector %s" % node_selector.key)
			return null
		
		if variant_script != script_node:
			node = variant_script.new()
		node.node_selector = node_selector
	
	node_counter += 1
	node.set_id("%d" % node_counter)
	node.setup_interface()
	
	return node


func add_pending_rebuild_nodes(node: GSLNode) -> void:
	if pending_rebuild_nodes.has(node):
		return
	
	pending_rebuild_nodes.append(node)


func apply_all_params(graph: GSLSocketGraph, nodes: Array) -> void:
	for node_dict in nodes:
		if typeof(node_dict) != TYPE_DICTIONARY:
			continue
		
		var transport_id: String = str(node_dict.get("id", ""))
		var runtime_id: String = node_id_transport.get(transport_id, "")
		
		var node: GSLNode = graph.get_node(runtime_id)
		
		if node == null: 
			continue
		
		var params: Dictionary = {}
		if node_dict.has("params"):
			params = node_dict["params"]
		
		apply_params(node, params)


func apply_params(node: GSLNode, params: Dictionary) -> void:
	for pname in params.keys():
		var key: String = String(pname)
		var value = params[pname]
		
		key = remap_param_name(node, key)
		
		if handle_special_cases(node, key, value): 
			continue
		if should_ignore_param(node, key): 
			continue
		
		apply_param(node, key, value)



#region pending deletion

func remap_param_name(node: GSLNode, key: String) -> String:
	if key == "emission_color":
		return "emission"
	
	if key == "use_clamp":
		return "clamp_result"
	
	if key == "data_type" and String(node.node_name) == "Mix":
		return "mix_data_type"
	
	if key == "blend_type" and String(node.node_name) == "Mix":
		return "mix_blend_type"
	
	return key


func handle_special_cases(node: GSLNode, key: String, value) -> bool:
	if key == "bl_operation":
		return true
	
	return false


func should_ignore_param(node: GSLNode, key: String) -> bool:
	if String(node.node_name) == "Material Output":
		if key == "displacement" or key == "thickness":
			return true
	
	return false

#endregion

func apply_param(node: GSLNode, key: String, value) -> void:
	var input_key := key.to_lower().replace(" ", "_")
	
	for socket in node.node_interface.get_input_sockets():
		if String(socket.get_name()).to_lower().replace(" ", "_") == input_key:
			socket.replace_socket_value(value)
			return



func connect_links(graph: GSLSocketGraph, links) -> void:
	for item in links:
		if typeof(item) == TYPE_STRING:
			# TEMP MAPPING: Blender link CSV uses from/to naming. Internally we use source/target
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

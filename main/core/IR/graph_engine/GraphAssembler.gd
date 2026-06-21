@tool
class_name GraphAssembler
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()


var pending_rebuild_nodes: Array[BaseNode] = []


func assemble(data: Dictionary, registry: LibraryRegistry = null) -> Graph:
	var graph := Graph.new()
	
	create_nodes(graph, data["nodes"], registry)
	apply_all_params(graph, data["nodes"])
	connect_links(graph, data["links"])
	regenerate_graph(graph)
	
	return graph


func regenerate_graph(graph: Graph) -> void: 
	if pending_rebuild_nodes == []:
		return
	
	for node in pending_rebuild_nodes: 
		node.rebuild()
	
	var updated_links: Array[SocketLink] = []
	
	for link in graph.links:
		var source_node: BaseNode = graph.get_node(link.source_node_id)
		var target_node: BaseNode = graph.get_node(link.target_node_id)
		var output_sockets := source_node.get_output_sockets()
		var input_sockets := target_node.get_input_sockets()
		
		if link.source_socket < 0 or link.source_socket >= output_sockets.size():
			log_and_skip(link, "drop link %s[%d] -> %s[%d], invalid source socket index")
			continue
		
		if link.target_socket < 0 or link.target_socket >= input_sockets.size():
			log_and_skip(link, "drop link %s[%d] -> %s[%d], invalid target socket index")
			continue
		
		var from_type = output_sockets[link.source_socket].type
		var to_type = input_sockets[link.target_socket].type
		if not SocketCompatibility.is_compatible(from_type, to_type): 
			log_and_skip(link, "drop link %s[%d] -> %s[%d], incompatible types: %s -> %s", [from_type, to_type])
			continue
		
		updated_links.append(link)
	
	graph.set_links(updated_links)
	graph.ensure_dependency_graph()
	pending_rebuild_nodes.clear()


func create_nodes(graph: Graph, nodes, registry: LibraryRegistry) -> void:
	for node_dict in nodes:
		if typeof(node_dict) != TYPE_DICTIONARY: 
			continue
		
		var node_id: String = str(node_dict.get("id", ""))
		if node_id == "": 
			continue
		
		var node: BaseNode = instantiate_node(node_dict, registry)
		if node == null: 
			continue
		
		node.connect("request_rebuild", Callable(self, "add_pending_rebuild_nodes"))
		graph.add_node(node_id, node)


func instantiate_node(node_dict: Dictionary, registry: LibraryRegistry) -> BaseNode:
	var node: BaseNode = null
	
	if node_dict.has("lib_id") and node_dict.has("node_id"):
		node = registry.create_node(
			String(node_dict.get("lib_id", "")),
			String(node_dict.get("node_id", ""))
		)
	
	# TEMP legacy fallback:
	# Old transport payloads still use "class" instead of "lib_id/node_id".
	if node == null and node_dict.has("class"):
		node = registry.create_legacy_node(String(node_dict.get("class", "")))
	
	if node != null:
		node.set_registry(registry) # инъекция регистрации
		node.ensure_setup() # инициализация после регистрации
	
	return node


func add_pending_rebuild_nodes(node: BaseNode) -> void:
	if pending_rebuild_nodes.has(node):
		return
	
	pending_rebuild_nodes.append(node)


func apply_all_params(graph: Graph, nodes) -> void:
	for node_dict in nodes:
		if typeof(node_dict) != TYPE_DICTIONARY: 
			continue
		
		var node_id: String = str(node_dict.get("id", ""))
		var node: BaseNode = graph.get_node(node_id)
		
		if node == null: 
			continue
		
		var params: Dictionary = {}
		if node_dict.has("params") and typeof(node_dict["params"]) == TYPE_DICTIONARY:
			params = node_dict["params"]
		
		apply_params(node, params)


func apply_params(node: BaseNode, params: Dictionary) -> void:
	for pname in params.keys():
		var key: String = String(pname)
		var value = params[pname]
		
		key = remap_param_name(node, key)
		
		if handle_special_cases(node, key, value): 
			continue
		if should_ignore_param(node, key): 
			continue
		
		apply_param(node, key, value)

#region dirty_legacy
func remap_param_name(node: BaseNode, key: String) -> String:
	if key == "emission_color":
		return "emission"
	
	if key == "use_clamp":
		return "clamp_result"
	
	if key == "data_type" and String(node.node_name) == "Mix":
		return "mix_data_type"
	
	if key == "blend_type" and String(node.node_name) == "Mix":
		return "mix_blend_type"
	
	return key


func handle_special_cases(node: BaseNode, key: String, value) -> bool:
	if key == "bl_operation":
		return true
	
	return false


func should_ignore_param(node: BaseNode, key: String) -> bool:
	if String(node.node_name) == "Material Output":
		if key == "displacement" or key == "thickness":
			return true
	
	return false
#endregion

func apply_param(node: BaseNode, key: String, value) -> void:
	if node.has_method("set_%s" % key):
		node.call("set_%s" % key, value)
		return
	
	#logger.log_debug("apply_param: %s, %s, %s, %s" % [node.node_name, key, value, typeof(value)])
	node.set_uniform_override(key, value)


func connect_links(graph: Graph, links) -> void:
	for item in links:
		if typeof(item) == TYPE_STRING:
			# TEMP MAPPING: Blender link CSV uses from/to naming. Internally we use source/target
			var parts := (item as String).split(",")
			if parts.size() < 4: 
				continue
			
			var link = (SocketLink.new(parts[0],int(parts[1]), parts[2],int(parts[3])))
			graph.add_link(link)



func log_and_skip(link: SocketLink, reason: String, extra_args: Array = []) -> void:
	var base_args = [link.source_node_id, link.source_socket, link.target_node_id, link.target_socket]
	logger.log_warning(reason % (base_args + extra_args))


## Пока что не используем поиск по имени
#func resolve_input_socket_index(module: BaseModule, socket_name: String) -> int:
	#var name: String = socket_name.strip_edges()
	#if name == "":
		#return -1
	#var sockets := module.get_input_sockets()
	#for i in range(sockets.size()):
		#if sockets[i] and String(sockets[i].name) == name:
			#return i
	#return -1
#
## Пока что не используем поиск по имени
#func resolve_output_socket_index(module: BaseModule, socket_name: String) -> int:
	#var name: String = socket_name.strip_edges()
	#if name == "":
		#return -1
	#var sockets := module.get_output_sockets()
	#for i in range(sockets.size()):
		#if sockets[i] and String(sockets[i].name) == name:
			#return i
	#return -1

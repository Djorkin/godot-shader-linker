@tool
class_name GraphAssembler
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()
var Linker_inst: Linker = Linker.new()


var pending_uniform_resources: Dictionary = {}


func assemble(data: Dictionary, registry: LibraryRegistry = null) -> GraphBuildResult:
	var result := GraphBuildResult.new()
	if not validate(data):
		result.graph = ModuleGraph.new()
		return result
	
	var graph: ModuleGraph = ModuleGraph.new()
	result.graph = graph
	pending_uniform_resources.clear()
	
	create_modules(graph, data["nodes"], registry)
	apply_all_params(graph, data["nodes"])
	connect_links(graph, data["links"])

	result.uniform_resource_paths = pending_uniform_resources.duplicate(true)
	return result


func validate(data: Dictionary) -> bool:
	if not (data.has("nodes") and data.has("links")):
		logger.log_error("GraphAssembler: missing nodes/links")
		return false
	return true


func create_modules(graph: ModuleGraph, nodes, registry: LibraryRegistry) -> void:
	for node_dict in nodes:
		if typeof(node_dict) != TYPE_DICTIONARY:
			continue
	
		var node_id: String = str(node_dict.get("id", ""))
		if node_id == "":
			continue
	
		var module: BaseModule = instantiate_module(node_dict, registry)
		if module == null:
			continue
	
		graph.add_module(node_id, module)


func apply_all_params(graph: ModuleGraph, nodes) -> void:
	for node_dict in nodes:
		if typeof(node_dict) != TYPE_DICTIONARY:
			continue
	
		var node_id: String = str(node_dict.get("id", ""))
		var module: BaseModule = graph.get_module(node_id)
	
		if module == null:
			continue
	
		var params: Dictionary = {}
		if node_dict.has("params") and typeof(node_dict["params"]) == TYPE_DICTIONARY:
			params = node_dict["params"]
	
		apply_params(module, params)


func connect_links(graph: ModuleGraph, links) -> void:
	graph.set_links(links)

	for link_item in graph.links:
		link_pair(graph, link_item)


func instantiate_module(node_dict: Dictionary, registry: LibraryRegistry) -> BaseModule:
	var module: BaseModule = null
	
	if node_dict.has("lib_id") and node_dict.has("node_id"):
		module = registry.create_node(
			String(node_dict.get("lib_id", "")),
			String(node_dict.get("node_id", ""))
		)
	else:
		var node_type: String = node_dict.get("type", node_dict.get("class", ""))
		module = registry.create(node_type)
	
	if module != null:
		module.set_registry(registry)
	
	return module


func link_pair(graph: ModuleGraph, link_item: Dictionary) -> void:
	var from_id: String = str(link_item.get("from_node", ""))
	var to_id: String = str(link_item.get("to_node", ""))
	
	var from_socket: int = int(link_item.get("from_socket", 0))
	var to_socket: int = int(link_item.get("to_socket", 0))
	
	var a: BaseModule = graph.get_module(from_id)
	var b: BaseModule = graph.get_module(to_id)
	
	if a == null or b == null:
		return
	
	#if link_item.has("from_socket_name"):
		#from_socket = resolve_output_socket_index(a, String(link_item.get("from_socket_name", "")))
	#
	#if link_item.has("to_socket_name"):
		#to_socket = resolve_input_socket_index(b, String(link_item.get("to_socket_name", "")))
	
	if from_socket < 0 or to_socket < 0:
		return
	
	Linker_inst.link_modules(a, from_socket, b, to_socket)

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


func apply_params(module: BaseModule, params: Dictionary) -> void:
	for pname in params.keys():
		var key: String = String(pname)
		var value = params[pname]
	
		key = remap_param_name(module, key)
	
		if handle_special_cases(module, key, value):
			continue
	
		if should_ignore_param(module, key):
			continue
	
		apply_param(module, key, value)


func remap_param_name(module: BaseModule, key: String) -> String:
	if key == "emission_color":
		return "emission"
	
	if key == "use_clamp":
		return "clamp_result"
	
	if key == "data_type" and String(module.module_name) == "Mix":
		return "mix_data_type"
	
	if key == "blend_type" and String(module.module_name) == "Mix":
		return "mix_blend_type"
	
	return key


func handle_special_cases(module: BaseModule, key: String, value) -> bool:
	if key == "image_path" and module is TextureImageModule:
		var uniform_name = module.get_prefixed_name("image_texture")
	
		if value != null:
			pending_uniform_resources[uniform_name] = String(value)
	
		return true
	
	if key == "bl_operation":
		return true
	
	return false


func should_ignore_param(module: BaseModule, key: String) -> bool:
	if String(module.module_name) == "Material Output":
		if key == "displacement" or key == "thickness":
			return true
	
	return false


func apply_param(module: BaseModule, key: String, value) -> void:
	if module.has_method("set_%s" % key):
		module.call("set_%s" % key, value)
		return
	
	var udefs: Dictionary = module.get_uniform_definitions()
	var normalized: String = key.to_lower().replace(" ", "_").replace("-", "_")
	
	if udefs.has(key):
		module.set_uniform_override(key, value)
		return
	
	if udefs.has(normalized):
		module.set_uniform_override(normalized, value)
		return
	
	module.set_uniform_override(normalized, value)

@tool
class_name GraphAssembler
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()
var Linker_inst: Linker = Linker.new()


var pending_uniform_resources: Dictionary = {}


func assemble(data: Dictionary, registry: LibraryRegistry = null) -> ModuleGraph:
	if not (data.has("nodes") and data.has("links")):
		logger.log_error("GraphAssembler: missing nodes/links")
		return ModuleGraph.new()

	var Graph_inst: ModuleGraph = ModuleGraph.new()
	pending_uniform_resources.clear()

	for node_dict in data["nodes"]:
		if typeof(node_dict) != TYPE_DICTIONARY:
			continue
		var node_id := str(node_dict.get("id", ""))
		if node_id == "":
			continue
		var module: BaseModule = null
		if node_dict.has("lib_id") and node_dict.has("node_id"):
			module = registry.create_node(String(node_dict.get("lib_id", "")), String(node_dict.get("node_id", "")))
			if module != null:
				module.set_registry(registry)
		else:
			var node_type: String = node_dict.get("type", node_dict.get("class", ""))
			module = registry.create(node_type)
			if module != null:
				module.set_registry(registry)
		
		if module == null:
			continue
		Graph_inst.add_module(node_id, module)

	# Apply params
	for node_dict in data["nodes"]:
		if typeof(node_dict) != TYPE_DICTIONARY:
			continue
		var node_id := str(node_dict.get("id", ""))
		var module: BaseModule = Graph_inst.get_module(node_id)
		if module == null:
			continue
		var params := {}
		if node_dict.has("params") and typeof(node_dict["params"]) == TYPE_DICTIONARY:
			params = node_dict["params"]
		apply_params(module, params)

	# Link sockets based on links
	Graph_inst.set_links(data["links"])

	for link_item in Graph_inst.links:
		var from_id := str(link_item.get("from_node", ""))
		var to_id := str(link_item.get("to_node", ""))
		var from_socket := int(link_item.get("from_socket", 0))
		var to_socket := int(link_item.get("to_socket", 0))

		var a: BaseModule = Graph_inst.get_module(from_id)
		var b: BaseModule = Graph_inst.get_module(to_id)
		if a == null or b == null:
			continue

		if link_item.has("from_socket_name"):
			from_socket = resolve_output_socket_index(a, String(link_item.get("from_socket_name", "")))
		if link_item.has("to_socket_name"):
			to_socket = resolve_input_socket_index(b, String(link_item.get("to_socket_name", "")))
		if from_socket < 0 or to_socket < 0:
			continue
		
		Linker_inst.link_modules(a, from_socket, b, to_socket)

	Graph_inst.uniform_resource_paths = pending_uniform_resources.duplicate(true)
	return Graph_inst


func resolve_input_socket_index(module: BaseModule, socket_name: String) -> int:
	var name := socket_name.strip_edges()
	if name == "":
		return -1
	var sockets := module.get_input_sockets()
	for i in range(sockets.size()):
		if sockets[i] and String(sockets[i].name) == name:
			return i
	return -1


func resolve_output_socket_index(module: BaseModule, socket_name: String) -> int:
	var name := socket_name.strip_edges()
	if name == "":
		return -1
	var sockets := module.get_output_sockets()
	for i in range(sockets.size()):
		if sockets[i] and String(sockets[i].name) == name:
			return i
	return -1


func apply_params(module: BaseModule, params: Dictionary) -> void:
	for pname in params.keys():
		var key := String(pname)
		var value = params[pname]

		# Known parameter remaps from Blender payload -> internal uniform names
		if key == "emission_color":
			key = "emission"
		elif key == "use_clamp":
			key = "clamp_result"
		elif key == "data_type" and String(module.module_name) == "Mix":
			key = "mix_data_type"
		elif key == "blend_type" and String(module.module_name) == "Mix":
			key = "mix_blend_type"

		# Known "resource binding" parameter (not a uniform)
		if key == "image_path" and module is TextureImageModule:
			# GraphAssembler should not touch ShaderBuilder, so we store it on ModuleGraph.
			# The pipeline will copy it to builder.uniform_resources.
			if module is BaseModule:
				var uniform_name = module.get_prefixed_name("image_texture")
				if value != null:
					pending_uniform_resources[uniform_name] = String(value)
			continue

		# Ignore payload-only params that aren't used by our Output node implementation
		if String(module.module_name) == "Material Output" and (key == "displacement" or key == "thickness"):
			continue
		
		# Ignore Blender-only descriptive op name (we use numeric 'operation')
		if key == "bl_operation":
			continue

		# Prefer explicit setters
		if module.has_method("set_%s" % key):
			module.call("set_%s" % key, value)
			continue

		# Uniform override by exact key or normalized key
		var udefs: Dictionary = module.get_uniform_definitions()
		var lk := key.to_lower().replace(" ", "_").replace("-", "_")
		if udefs.has(key):
			module.set_uniform_override(key, value)
			continue
		if udefs.has(lk):
			module.set_uniform_override(lk, value)
			continue

		# Fallback: store as override without warning.
		# Many nodes implement set_uniform_override(...) to normalize Blender naming,
		# and some nodes accept extra params even if they aren't exposed as uniforms.
		module.set_uniform_override(lk, value)
		continue

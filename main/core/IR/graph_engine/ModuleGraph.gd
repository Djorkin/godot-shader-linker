@tool
class_name ModuleGraph
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()

var modules_by_node_id: Dictionary = {}
var node_id_by_module: Dictionary = {}

var modules: Array[BaseModule] = []
var links: Array[Dictionary] = []


func add_module(node_id: String, module: BaseModule) -> void:
	if node_id == "" or module == null:
		return
	modules_by_node_id[node_id] = module
	node_id_by_module[module] = node_id
	if not modules.has(module):
		modules.append(module)


func get_module(node_id: String) -> BaseModule:
	return modules_by_node_id.get(node_id, null)


func set_links(new_links: Array) -> void:
	links.clear()
	for item in new_links:
		if typeof(item) == TYPE_DICTIONARY:
			links.append(item)
		elif typeof(item) == TYPE_STRING:
			var parts = (item as String).split(",")
			if parts.size() < 4:
				continue
			links.append({
				"from_node": parts[0],
				"from_socket": int(parts[1]),
				"to_node": parts[2],
				"to_socket": int(parts[3]),
			})


func dependency_graph() -> GraphData:
	var data := GraphData.new()
	for module in modules:
		if module == null:
			continue
		var id := String(module.unique_id)
		if id == "":
			continue
		if data.nodes_by_id.has(id):
			continue
		data.nodes_by_id[id] = module
		data.node_ids.append(id)

	for id in data.node_ids:
		data.outgoing[id] = []
		data.incoming[id] = []

	for edge in links:
		if typeof(edge) != TYPE_DICTIONARY:
			continue
		var from_node := String(edge.get("from_node", ""))
		var to_node := String(edge.get("to_node", ""))
		if from_node == "" or to_node == "":
			continue
		var from_module: BaseModule = modules_by_node_id.get(from_node, null)
		var to_module: BaseModule = modules_by_node_id.get(to_node, null)
		if from_module == null or to_module == null:
			continue
		var from_id := String(from_module.unique_id)
		var to_id := String(to_module.unique_id)
		if from_id == "" or to_id == "":
			continue
		if not data.nodes_by_id.has(from_id) or not data.nodes_by_id.has(to_id):
			continue
		data.add_edge(from_id, to_id, {"type": "link"})
	return data


func execution_order() -> Array[BaseModule]:
	var graph := dependency_graph()
	if graph == null:
		return modules.duplicate()
	var order_ids: Array[String] = graph.topo_sort()
	var out: Array[BaseModule] = []
	for id in order_ids:
		var module: BaseModule = graph.get_node(id)
		if module != null:
			out.append(module)
	return out


func upstream_modules(root: BaseModule, include_root: bool = true) -> Array[BaseModule]:
	if root == null:
		return []
	var graph := dependency_graph()
	var root_id := String(root.unique_id)
	var ids: Array[String] = graph.get_upstream_ids(root_id, include_root)
	var sub := graph.make_subgraph(ids)
	var order_ids: Array[String] = sub.topo_sort()
	var out: Array[BaseModule] = []
	for id in order_ids:
		var module: BaseModule = graph.get_node(id)
		if module != null:
			out.append(module)
	return out


func upstream_subgraph(root: BaseModule, include_root: bool = true) -> ModuleGraph:
	var result := ModuleGraph.new()
	if root == null:
		return result
	var mods := upstream_modules(root, include_root)
	var keep_node_ids: Dictionary = {}
	for m in mods:
		var node_id := String(node_id_by_module.get(m, ""))
		if node_id != "":
			keep_node_ids[node_id] = true
			result.add_module(node_id, m)

	var filtered_links: Array = []
	for edge in links:
		var from_node := String(edge.get("from_node", ""))
		var to_node := String(edge.get("to_node", ""))
		if keep_node_ids.has(from_node) and keep_node_ids.has(to_node):
			filtered_links.append(edge)
	result.set_links(filtered_links)
	return result

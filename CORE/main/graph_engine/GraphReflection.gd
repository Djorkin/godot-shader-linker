@tool
extends RefCounted
class_name GraphReflection

var logger: GslLogger = GslLogger.get_logger()

func build(modules: Array[BaseModule]) -> GraphData:
	var data: GraphData = GraphData.new()

	for module in modules:
		var base_module: BaseModule = module
		var id := String(base_module.unique_id)
		if id == "":
			continue
		if data.nodes_by_id.has(id):
			continue
		data.nodes_by_id[id] = base_module
		data.node_ids.append(id)

	for id in data.node_ids:
		data.outgoing[id] = []
		data.incoming[id] = []

	for module in modules:
		if not (module is BaseModule):
			continue
		var base_module: BaseModule = module
		var to_id := String(base_module.unique_id)
		if to_id == "" or not data.nodes_by_id.has(to_id):
			continue
		add_dependency_edges(data, base_module, to_id)

	return data

func get_execution_order(modules: Array[BaseModule]) -> Array[BaseModule]:
	var graph = build(modules)
	if graph == null:
		logger.log_error("GraphReflection -> returned null graph")
		return modules.duplicate()

	var cycles: Array = graph.find_cycles()
	if not cycles.is_empty():
		logger.log_error("Cycle dependency detected!")
		for cycle in cycles:
			logger.log_error("Cycle: %s" % [cycle])

	var order_ids: Array[String] = graph.topo_sort()
	var order: Array[BaseModule] = []
	for id in order_ids:
		var module: BaseModule = graph.get_node(id)
		if module != null:
			order.append(module)
	return order

func get_upstream_modules(modules: Array[BaseModule], root_module: BaseModule, include_root: bool = true) -> Array[BaseModule]:
	var graph: GraphData = build(modules)
	if graph == null or root_module == null:
		return []
	var root_id := String(root_module.unique_id)
	var ids: Array[String] = graph.get_upstream_ids(root_id, include_root)
	var sub: GraphData = graph.make_subgraph(ids)
	var order_ids: Array[String] = sub.topo_sort()
	var out: Array[BaseModule] = []
	for id in order_ids:
		var module: BaseModule = graph.get_node(id)
		if module != null:
			out.append(module)
	return out

func get_downstream_modules(modules: Array[BaseModule], root_module: BaseModule, include_root: bool = true) -> Array[BaseModule]:
	var graph: GraphData = build(modules)
	if graph == null or root_module == null:
		return []
	var root_id := String(root_module.unique_id)
	var ids: Array[String] = graph.get_downstream_ids(root_id, include_root)
	var sub = graph.make_subgraph(ids)
	var order_ids: Array[String] = sub.topo_sort()
	var out: Array[BaseModule] = []
	for id in order_ids:
		var module: BaseModule = graph.get_node(id)
		if module != null:
			out.append(module)
	return out

func get_path_modules(modules: Array[BaseModule], from_module: BaseModule, to_module: BaseModule) -> Array[BaseModule]:
	var graph: GraphData = build(modules)
	if graph == null or from_module == null or to_module == null:
		return []
	var from_id := String(from_module.unique_id)
	var to_id := String(to_module.unique_id)
	var path_ids: Array[String] = graph.find_path_ids(from_id, to_id)
	var out: Array[BaseModule] = []
	for id in path_ids:
		var module: BaseModule = graph.get_node(id)
		if module != null:
			out.append(module)
	return out

func add_dependency_edges(data: GraphData, module: BaseModule, to_id: String) -> void:
	if not module.has_method("get_dependency"):
		return
	var deps: Array[BaseModule] = module.get_dependency()
	for dep in deps:
		if dep == null:
			continue
		var from_id := String(dep.unique_id)
		if from_id == "" or not data.nodes_by_id.has(from_id):
			continue
		data.add_edge(from_id, to_id, {"type": "dependency"})


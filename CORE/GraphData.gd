@tool
extends RefCounted
class_name GraphData

var nodes_by_id: Dictionary = {}
var node_ids: Array[String] = []
var edges: Array[Dictionary] = []
var outgoing: Dictionary = {}
var incoming: Dictionary = {}

func get_node(id: String):
	return nodes_by_id.get(id, null)

func get_node_label(id: String) -> String:
	var module: BaseModule = get_node(id)
	if module == null:
		return id
	return "%s [%s]" % [String(module.module_name), id]

func get_outgoing_ids(id: String) -> Array[String]:
	var raw = outgoing.get(id, [])
	var result: Array[String] = []
	for v in raw:
		result.append(String(v))
	return result

func get_incoming_ids(id: String) -> Array[String]:
	var raw = incoming.get(id, [])
	var result: Array[String] = []
	for v in raw:
		result.append(String(v))
	return result

func find_cycles() -> Array:
	var state: Dictionary = {}
	var stack: Array[String] = []
	var stack_pos: Dictionary = {}
	var cycles: Array = []
	for id in node_ids:
		if int(state.get(id, 0)) == 0:
			dfs_cycle(id, state, stack, stack_pos, cycles)
	return cycles

func has_cycle() -> bool:
	return not find_cycles().is_empty()

func get_in_connection_counts() -> Dictionary:
	var counts: Dictionary = {}
	for id in node_ids:
		counts[id] = int(get_incoming_ids(id).size())
	return counts

func get_out_connection_counts() -> Dictionary:
	var counts: Dictionary = {}
	for id in node_ids:
		counts[id] = int(get_outgoing_ids(id).size())
	return counts

func topo_sort() -> Array[String]:
	var indeg: Dictionary = {}
	for id in node_ids:
		indeg[id] = int(get_incoming_ids(id).size())
	var queue: Array[String] = []
	for id in node_ids:
		if int(indeg[id]) == 0:
			queue.append(id)
	var order: Array[String] = []
	while not queue.is_empty():
		var id = queue.pop_front()
		order.append(id)
		for to_id in get_outgoing_ids(id):
			indeg[to_id] = int(indeg[to_id]) - 1
			if int(indeg[to_id]) == 0:
				queue.append(to_id)
	return order

func get_unordered_ids() -> Array[String]:
	var order = topo_sort()
	var seen: Dictionary = {}
	for id in order:
		seen[id] = true
	var missing: Array[String] = []
	for id in node_ids:
		if not seen.has(id):
			missing.append(id)
	return missing

func get_upstream_ids(root_id: String, include_root: bool = true) -> Array[String]:
	var visited: Dictionary = {}
	var queue: Array[String] = []
	queue.append(root_id)
	visited[root_id] = true
	while not queue.is_empty():
		var id = queue.pop_front()
		for prev_id in get_incoming_ids(id):
			if not visited.has(prev_id):
				visited[prev_id] = true
				queue.append(prev_id)
	var result: Array[String] = []
	for id in visited.keys():
		if include_root or id != root_id:
			result.append(String(id))
	return result

func get_downstream_ids(root_id: String, include_root: bool = true) -> Array[String]:
	var visited: Dictionary = {}
	var queue: Array[String] = []
	queue.append(root_id)
	visited[root_id] = true
	while not queue.is_empty():
		var id = queue.pop_front()
		for next_id in get_outgoing_ids(id):
			if not visited.has(next_id):
				visited[next_id] = true
				queue.append(next_id)
	var result: Array[String] = []
	for id in visited.keys():
		if include_root or id != root_id:
			result.append(String(id))
	return result

func make_subgraph(ids: Array[String]) -> GraphData:
	var keep: Dictionary = {}
	for id in ids:
		keep[String(id)] = true

	var graph := GraphData.new()
	for id in node_ids:
		var sid := String(id)
		if keep.has(sid):
			graph.node_ids.append(sid)
			graph.nodes_by_id[sid] = nodes_by_id.get(sid, null)
			graph.outgoing[sid] = []
			graph.incoming[sid] = []

	for edge in edges:
		var from_id := String(edge.get("from", ""))
		var to_id := String(edge.get("to", ""))
		if keep.has(from_id) and keep.has(to_id):
			graph.add_edge(from_id, to_id, edge.get("meta", {}))

	return graph

func find_path_ids(from_id: String, to_id: String) -> Array[String]:
	if from_id == to_id:
		return [from_id]
	var prev: Dictionary = {}
	var visited: Dictionary = {}
	var queue: Array[String] = []
	queue.append(from_id)
	visited[from_id] = true
	while not queue.is_empty():
		var id = queue.pop_front()
		for next_id in get_outgoing_ids(id):
			if visited.has(next_id):
				continue
			visited[next_id] = true
			prev[next_id] = id
			if next_id == to_id:
				queue.clear()
				break
			queue.append(next_id)
	if not visited.has(to_id):
		return []
	var path: Array[String] = []
	var current_id := to_id
	while true:
		path.append(current_id)
		if current_id == from_id:
			break
		current_id = String(prev.get(current_id, ""))
	path.reverse()
	return path

func dfs_cycle(id: String, state: Dictionary, stack: Array[String], stack_pos: Dictionary, cycles: Array) -> void:
	state[id] = 1
	stack_pos[id] = stack.size()
	stack.append(id)
	for to_id in get_outgoing_ids(id):
		var state_value := int(state.get(to_id, 0))
		if state_value == 0:
			dfs_cycle(to_id, state, stack, stack_pos, cycles)
		elif state_value == 1:
			var start_pos := int(stack_pos.get(to_id, 0))
			var cycle: Array[String] = []
			for i in range(start_pos, stack.size()):
				cycle.append(stack[i])
			cycle.append(to_id)
			cycles.append(cycle)
	stack.pop_back()
	stack_pos.erase(id)
	state[id] = 2

func add_edge(from_id: String, to_id: String, meta: Dictionary = {}) -> void:
	var out_arr: Array[String] = get_outgoing_ids(from_id)
	var in_arr: Array[String] = get_incoming_ids(to_id)

	if not out_arr.has(to_id):
		out_arr.append(to_id)
	if not in_arr.has(from_id):
		in_arr.append(from_id)

	outgoing[from_id] = out_arr
	incoming[to_id] = in_arr

	edges.append({
		"from": from_id,
		"to": to_id,
		"meta": meta,
	})

func connection_lines(max_lines: int = 200) -> Array[String]:
	var lines: Array[String] = []
	var count := 0
	for edge in edges:
		if count >= max_lines:
			lines.append("... (%d more edges)" % [edges.size() - max_lines])
			break
		var from_id := String(edge.get("from", ""))
		var to_id := String(edge.get("to", ""))
		var meta: Dictionary = edge.get("meta", {})
		var typ := String(meta.get("type", ""))
		lines.append("%s -> %s (%s)" % [get_node_label(from_id), get_node_label(to_id), typ])
		count += 1
	return lines

@tool
extends RefCounted
class_name GraphContext

var graph: Graph = null 
var shared_collector: SharedSubCollector = null
var eval_calls: Dictionary = {}

# инъекция из Collector 
func set_shared_collector(_shared_collector: SharedSubCollector) -> void:
	shared_collector = _shared_collector

# инъекция из Collector 
func set_graph(_graph: Graph):
	graph = _graph


func is_input_active(node: BaseNode, input_index: int) -> bool:
	return has_connection(node, input_index, true)

func is_output_active(node: BaseNode, output_index: int) -> bool:
	return has_connection(node, output_index, false)


#region geters
func get_shading_nodes_from_execution_order() -> Array[NodeShading]:
	var shading_nodes: Array[NodeShading] = []
	if graph != null:
		var execution_order: Array[BaseNode] = graph.execution_order()
		for node in execution_order:
			if node is NodeShading:
				shading_nodes.append(node)
	
	return shading_nodes

func get_uniform_name(node: NodeShading, key: String) -> String:
	return build_symbol("u", node, key)

func get_output_var_name(node: NodeShading, output_name: String, prefix: String = "output") -> String:
	return build_symbol(prefix, node, normalize_key(output_name))

func get_node_id(node: BaseNode) -> String:
	return graph.node_id_by_node.get(node, "")

func get_input_socket(node: NodeShading, input_index: int) -> InputSocket:
	var sockets: Array[InputSocket] = node.get_input_sockets()
	
	if input_index < 0 or input_index >= sockets.size():
		return null
	
	return sockets[input_index]

func get_input_source_link(node: NodeShading, input_index: int) -> Dictionary:
	var node_id: String = graph.node_id_by_node.get(node, "")
	if node_id == "":
		return {}
	
	var target_key := graph.socket_key(node_id, input_index)
	var source_key: String = graph.source_by_target.get(target_key, "")
	if source_key == "":
		return {}
	
	return parse_socket_key(source_key)

func get_retarget_name(node_id: String, output_socket_index: int) -> String:
	if graph == null or node_id == "":
		return ""
	
	var key := graph.socket_key(node_id, output_socket_index)
	return shared_collector.retarget_map.get(key, "")

func get_output_socket_name_by_index(node: NodeShading, output_index: int) -> String:
	var output_sockets: Array[OutputSocket] = node.get_output_sockets()
	if output_index < 0 or output_index >= output_sockets.size():
		return ""
	
	return output_sockets[output_index].socket_name

func get_eval_call(node: NodeShading, input_index: int) -> String:
	var node_id := get_node_id(node)
	if node_id == "":
		return ""
	return eval_calls.get("%s:%d" % [node_id, input_index], "")

#endregion


#region builders
func build_input_expr(node: NodeShading, input_index: int, prefix: String = "output", skip_eval: bool = false):
	if not skip_eval:
		var eval_call = get_eval_call(node, input_index)
		if eval_call != "":
			return "%s(ctx, svCtx)" % eval_call
	
	var input_socket := get_input_socket(node, input_index)
	if input_socket == null:
		return ""
	
	var source := resolve_input_source(node, input_index, prefix)
	
	if source.is_empty():
		return build_uniform_expr(node, input_socket)
	
	return SocketCompatibility.convert_glsl(
		source.expr,
		source.type,
		input_socket.type,
		source.semantic)

func build_uniform_expr(node: NodeShading, socket: InputSocket) -> String:
	return get_uniform_name(node, normalize_key(socket.socket_name))

func build_symbol(prefix: String, node: NodeShading, key: String) -> String:
	return "%s_%s_%s" % [prefix, node.unique_id.replace("-", "_"), key]

#endregion


func register_eval_call(node: NodeShading, input_index: int, func_name: String) -> void:
	var node_id := get_node_id(node)
	if node_id == "":
		return
	eval_calls["%s:%d" % [node_id, input_index]] = func_name


func resolve_input_source(node: NodeShading, input_index: int, prefix: String = "output") -> Dictionary:
	var source_link := get_input_source_link(node, input_index)
	if source_link.is_empty():
		return {}
	
	var source_node: NodeShading = graph.get_node(source_link.node_id)
	if source_node == null:
		return {}
	
	var output_sockets: Array[OutputSocket] = source_node.get_output_sockets()
	var socket_index: int = source_link.socket_index
	
	if socket_index < 0 or socket_index >= output_sockets.size():
		return {}
	
	var output_socket: OutputSocket = output_sockets[socket_index]
	
	var expr := ""
	if shared_collector != null:
		expr = get_retarget_name(source_link.node_id, socket_index)
	
	if expr == "":
		expr = get_output_var_name(source_node, output_socket.socket_name, prefix)
	
	if expr == "":
		return {}
	
	return {
		"expr": expr,
		"type": output_socket.type,
		"semantic": output_socket.socket_semantic,
		"socket": output_socket,
		"node": source_node
	}


func has_connection(node: BaseNode, socket_index: int, is_input: bool) -> bool:
	var node_id := get_node_id(node)
	if node_id == "":
		return false
	
	var key := graph.socket_key(node_id, socket_index)
	
	if is_input:
		return graph.source_by_target.has(key)
	
	return graph.targets_by_source.has(key)


func normalize_key(name: String) -> String:
	return name.to_lower().replace(" ", "_")


func parse_socket_key(socket_key: String) -> Dictionary:
	var parts := socket_key.rsplit(":", false, 1)
	
	if parts.size() != 2:
		return {}
	
	if not parts[1].is_valid_int():
		return {}
	
	return {"node_id": parts[0], "socket_index": parts[1].to_int()}


func register_retarget(node: NodeShading, request: GLSLSharedVarRequest, _var: GLSLSharedVar) -> void:
	if graph == null or _var == null:
		return
	
	if request.source_output_socket_index < 0:
		return
	
	var node_id: String = graph.node_id_by_node.get(node, "")
	if node_id == "":
		return
	
	var key := graph.socket_key(node_id, request.source_output_socket_index)
	shared_collector.retarget_map[key] = _var.glsl_name


func is_bind_active(node: NodeShading, bind) -> bool:
	if bind == null:
		return true
	
	if bind.input_socket_index >= 0:
		if is_input_active(node, bind.input_socket_index) != bind.input_active:
			return false
	
	if bind.output_socket_index >= 0:
		if is_output_active(node, bind.output_socket_index) != bind.output_active:
			return false
	
	return true

@tool
extends RefCounted
class_name ShaderContext 

var graph: Graph = null 


# инъекция из Collector 
func set_graph(_graph: Graph):
	graph = _graph





func resolve_input_source(node: BaseNode, input_index: int, prefix: String = "output") -> Dictionary:
	var source_link := graph.get_input_source_link(node, input_index)
	if source_link.is_empty():
		return {}
	
	var source_node: BaseNode = graph.get_node(source_link.node_id)
	if source_node == null:
		return {}
	
	var output_sockets: Array[OutputSocket] = source_node.get_output_sockets()
	var socket_index: int = source_link.socket_index
	
	if socket_index < 0 or socket_index >= output_sockets.size():
		return {}
	
	var output_socket: OutputSocket = output_sockets[socket_index]
	
	var expr := ""
	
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


func is_bind_active(node: NodeShading, bind) -> bool:
	if bind == null:
		return true
	
	if bind.input_socket_index >= 0:
		if graph.is_input_active(node, bind.input_socket_index) != bind.input_active:
			return false
	
	if bind.output_socket_index >= 0:
		if graph.is_output_active(node, bind.output_socket_index) != bind.output_active:
			return false
	
	return true


func get_shading_nodes_from_execution_order() -> Array[NodeShading]:
	var shading_nodes: Array[NodeShading] = []
	if graph != null:
		var execution_order: Array[BaseNode] = graph.execution_order()
		for node in execution_order:
			if node is NodeShading:
				shading_nodes.append(node)
	
	return shading_nodes


func get_source_root(node: NodeShading, input_index: int) -> Dictionary:
	var src_link: Dictionary = graph.get_input_source_link(node, input_index)
	if src_link.is_empty():
		return {}
	
	var root_node: NodeShading = graph.get_node(src_link.node_id)
	if root_node == null:
		return {}
	
	return {"source_link": src_link, "root_node": root_node}


func collect_upstream_nodes(root_node: NodeShading) -> Array[NodeShading]:
	var upstream_order: Array[BaseNode] = graph.upstream_nodes(root_node)
	var shading_nodes: Array[NodeShading] = []
	
	for node in upstream_order:
		if node is NodeShading:
			shading_nodes.append(node)
	
	return shading_nodes


func get_uniform_name(node: NodeShading, key: String) -> String:
	return build_symbol("u", node, key)


func get_output_var_name(node: NodeShading, output_name: String, prefix: String = "output") -> String:
	return build_symbol(prefix, node, normalize_key(output_name))


func build_uniform_expr(node: NodeShading, socket: InputSocket) -> String:
	return get_uniform_name(node, normalize_key(socket.socket_name))


func build_symbol(prefix: String, node: NodeShading, key: String) -> String:
	return "%s_%s_%s" % [prefix, node.unique_id.replace("-", "_"), key]


func normalize_key(name: String) -> String:
	return name.to_lower().replace(" ", "_")

@tool
extends SubCollector
class_name CodeBlocksSubCollector


var added_function_hashes := {}  
var code_blocks: Array[GLSLCodeTemplate] = []
var graph: Graph = null 

# инъекция из Collector 
func set_graph(_graph: Graph):
	graph = _graph


func collect(node: NodeShading):
	for template in node.get_requested_templates():
		if not is_template_active(node, template): continue
	
		var args := build_template_args(node, template)
		var code := template.template.format(args).strip_edges()
	
		code_blocks.append(GLSLCodeTemplate.new(
			template.stage,
			template.output_socket_index,
			template.input_socket_index,
			template.active,
			code))



func apply(builder: ShaderBuilder) -> void:
	for block in code_blocks:
		var code = block.template
		var key = "%s:%s" % [block.stage, code.hash()]
		
		if added_function_hashes.has(key): continue
		added_function_hashes[key] = true
		
		builder.add_code(block)


func reset() -> void:
	code_blocks.clear()
	graph = null
	added_function_hashes.clear()


func is_input_active(node: BaseNode, input_index: int) -> bool:
	var node_id: String = graph.node_id_by_node.get(node, "")
	if node_id == "":
		return false
	
	var key := graph.socket_key(node_id, input_index)
	
	return graph.source_by_target.has(key)


func is_output_active(node: NodeShading, output_index: int) -> bool:
	var node_id: String = graph.node_id_by_node.get(node, "")
	if node_id == "":
		return false
	
	var key: String = graph.socket_key(node_id, output_index)
	return graph.targets_by_source.has(key)


func is_template_active(node: NodeShading, template: GLSLCodeTemplate) -> bool:
	if template.input_socket_index >= 0:
		return is_input_active(node, template.input_socket_index) == template.active

	if template.output_socket_index >= 0:
		return is_output_active(node, template.output_socket_index) == template.active

	return true


func build_template_args(node: NodeShading, template: GLSLCodeTemplate) -> Dictionary:
	var args: Dictionary = {
		"uid": node.unique_id,
		"node": node.node_name
	}

	# Для обычных output-driven нод даём local_var.
	# Для templates без output это поле просто не понадобится.
	if template.output_socket_index >= 0:
		var output_name := get_output_socket_name_by_index(node, template.output_socket_index)
		if output_name != "":
			args["local_var"] = get_output_var_name(node, output_name)

	# Все входы превращаем в выражения:
	# connected -> source expression
	# disconnected -> uniform fallback
	for i in range(node.get_input_sockets().size()):
		var input_socket: InputSocket = node.get_input_sockets()[i]
		var key := normalize_key(input_socket.socket_name)
		args[key] = build_input_expr(node, i)

	# Явные uniform-параметры ноды.
	for uniform in node.get_requested_uniforms():
		if uniform == null:
			continue

		var key := normalize_key(uniform.name)
		args[key] = get_uniform_name(node, key)

	return args



func build_input_expr(node: NodeShading, input_index: int): 
	var input_sockets: Array[InputSocket] = node.get_input_sockets()
	if input_index < 0 or input_index >= input_sockets.size():
		return ""

	var input_socket: InputSocket = input_sockets[input_index]
	var source_link := get_input_source_link(node, input_index)

	if source_link.is_empty():
		return get_uniform_name(node, normalize_key(input_socket.socket_name))

	var source_node: NodeShading = graph.get_node(source_link["node_id"])
	if source_node == null:
		return get_uniform_name(node, normalize_key(input_socket.socket_name))

	var source_socket_index: int = source_link["socket_index"]
	var source_sockets: Array[OutputSocket] = source_node.get_output_sockets()
	if source_socket_index < 0 or source_socket_index >= source_sockets.size():
		return get_uniform_name(node, normalize_key(input_socket.socket_name))

	var source_socket: OutputSocket = source_sockets[source_socket_index]
	var source_expr := get_output_var_name(source_node, source_socket.socket_name)
	if source_expr == "":
		return get_uniform_name(node, normalize_key(input_socket.socket_name))

	return SocketCompatibility.convert_glsl(
		source_expr,
		source_socket.type,
		input_socket.type,
		source_socket.socket_semantic
	)


func get_input_source_link(node: NodeShading, input_index: int) -> Dictionary:
	var node_id: String = graph.node_id_by_node.get(node, "")
	if node_id == "":
		return {}

	var target_key := graph.socket_key(node_id, input_index)
	var source_key: String = graph.source_by_target.get(target_key, "")
	if source_key == "":
		return {}

	return parse_socket_key(source_key)


func normalize_key(name: String) -> String:
	return name.to_lower().replace(" ", "_")

func get_uniform_name(node: NodeShading, key: String) -> String:
	return "u_%s_%s" % [node.unique_id.replace("-", "_"), key]

func get_output_var_name(node: NodeShading, output_name: String) -> String:
	var key := normalize_key(output_name)
	return "output_%s_%s" % [node.unique_id.replace("-", "_"), key]

func parse_socket_key(socket_key: String) -> Dictionary:
	var parts: PackedStringArray = socket_key.rsplit(":", false, 1)
	if parts.size() != 2:
		return {}
	
	return {
		"node_id": parts[0],
		"socket_index": int(parts[1])
	}

func get_output_socket_name_by_index(node: NodeShading, output_index: int) -> String:
	var output_sockets: Array[OutputSocket] = node.get_output_sockets()
	if output_index < 0 or output_index >= output_sockets.size():
		return ""

	return output_sockets[output_index].socket_name

@tool
class_name Collector

var SV_inst: SharedVaryings = SharedVaryings.new()
var EF_inst: EvalFunction = EvalFunction.new()
var IU_inst: InstanceUniforms = InstanceUniforms.new()

var requested_vars: Array = []



func configure(builder: ShaderBuilder, graph: Graph, shader_type : String = "spatial") -> void:
	builder.shader_type(shader_type)
	
	var nodes: Array[NodeShading] = get_shading_nodes(graph)

	IU_inst.apply(builder, nodes)
	configure_shared_varyings(builder, nodes)
	configure_includes(builder, nodes)
	
	var execution_order: Array[NodeShading] = get_shading_nodes_from_execution_order(graph)
	
	for node: NodeShading in execution_order:
		apply_node(builder, node)
	
	EF_inst.emit_all(builder, graph)


func get_shading_nodes_from_execution_order(graph: Graph) -> Array[NodeShading]:
	var shading_nodes: Array[NodeShading] = []
	if graph != null:
		var execution_order: Array[BaseNode] = graph.execution_order()
		for node in execution_order:
			if node is NodeShading:
				shading_nodes.append(node)
	
	return shading_nodes


func get_shading_nodes(graph: Graph) -> Array[NodeShading]: 
	var shading_nodes: Array[NodeShading] = []

	if graph != null:
		for node in graph.nodes:
			if node is NodeShading:
				shading_nodes.append(node)

	return shading_nodes


func configure_shared_varyings(builder: ShaderBuilder, nodes: Array[NodeShading]) -> void:
	requested_vars.clear()
	for node in nodes:
		if node.has_method("get_required_shared_varyings"):
			var arr = node.get_required_shared_varyings()
			if typeof(arr) == TYPE_ARRAY and arr.size() > 0:
				requested_vars.append_array(arr)
	
	# Локальная дедупликация ключей для общих переменных
	var unique: Dictionary = {}
	for v in requested_vars:
		unique[v] = true
	var unique_list: Array = unique.keys()
	
	if unique_list.size() > 0:
		SV_inst.request(unique_list)
		var global_code = SV_inst.build_global_declarations()
		if global_code != "":
			builder.add_code(global_code, "global")
		var vertex_code = SV_inst.build_vertex_code()
		if vertex_code != "":
			builder.add_code(vertex_code, "vertex")
		var fragment_code = SV_inst.build_fragment_code()
		if fragment_code != "":
			builder.add_code(fragment_code, "fragment")


func configure_includes(builder: ShaderBuilder, nodes: Array[NodeShading]) -> void:
	for node in nodes:
		for inc in node.get_include_files():
			builder.add_include(inc)


func apply_node(builder: ShaderBuilder, node: NodeShading) -> void:
	add_node_render_modes(builder, node)
	add_node_defines(builder, node)
	add_node_uniforms(builder, node)
	add_node_code_blocks(builder, node)


func add_node_render_modes(builder: ShaderBuilder, node: NodeShading) -> void:
	for mode in node.get_render_modes():
		builder.add_render_mode(mode)


func add_node_defines(builder: ShaderBuilder, node: NodeShading) -> void:
	for define_name in node.get_compile_defines():
		builder.add_define(define_name)


func add_node_uniforms(builder: ShaderBuilder, node: NodeShading) -> void:
	var inputs = node.get_uniform_definitions()

	for input_name in inputs:
		var input_def = inputs[input_name]

		if typeof(input_def) == TYPE_ARRAY:
			input_def = ShaderSpec.decode_uniform_spec(input_def)
		
		var unique_name = "u_%s_%s" % [node.unique_id.replace("-", "_"), input_name]
		var def_val = input_def.get("default", null)
		var override_val = null

		if node.has_method("get_uniform_override"):
			override_val = node.get_uniform_override(input_name)
		
		if override_val != null:
			def_val = override_val
		
		builder.add_uniform(
			input_def["type"],
			unique_name,
			def_val,
			input_def.get("hint", null),
			input_def.get("hint_params", null)
		)


func add_node_code_blocks(builder: ShaderBuilder, node: NodeShading) -> void:
	var code_blocks = node.get_code_blocks()

	for block_name in code_blocks:
		var block = code_blocks[block_name]
		builder.add_code(block["code"], block["stage"])

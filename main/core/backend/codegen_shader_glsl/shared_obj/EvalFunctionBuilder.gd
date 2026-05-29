@tool
extends RefCounted
class_name EvalFunctionBuilder


var graph_context: GraphContext


func _init(_graph_context: GraphContext) -> void:
	graph_context = _graph_context


func build(node: NodeShading, request: GLSLEvalRequest) -> GLSLCodeTemplate:
	var input_index: int = request.bind.input_socket_index
	
	var source_info := get_source_root(node, input_index)
	if source_info.is_empty():
		return null
	
	var shading_nodes := collect_upstream_nodes(source_info.root_node)
	var body_code := build_eval_body(shading_nodes)
	body_code = apply_varying_replacements(body_code, request.eval_struct.dependencies)
	var ret_expr := get_return_expression(node, input_index)
	var func_name := make_function_name(node, request.eval_struct.glsl_function_name)
	var glsl_type := SocketCompatibility.TYPE_TO_GLSL.get(request.eval_struct.type, "float")
	var code := build_function_code(func_name, glsl_type, body_code, ret_expr)
	graph_context.register_eval_call(node, input_index, func_name)
	
	return get_eval_template(code)


func get_source_root(node: NodeShading, input_index: int) -> Dictionary:
	var src_link := graph_context.get_input_source_link(node, input_index)
	if src_link.is_empty():
		return {}
	
	var root_node: NodeShading = graph_context.graph.get_node(src_link.node_id)
	if root_node == null:
		return {}
	
	return {"source_link": src_link, "root_node": root_node}


func collect_upstream_nodes(root_node: NodeShading) -> Array[NodeShading]:
	var upstream_order: Array[BaseNode] = graph_context.graph.upstream_nodes(root_node, true)
	var shading_nodes: Array[NodeShading] = []
	
	for node in upstream_order:
		if node is NodeShading:
			shading_nodes.append(node)
	
	return shading_nodes


func build_eval_body(shading_nodes: Array[NodeShading]) -> String:
	var args_builder := TemplateArgsBuilder.new(graph_context, "eval")
	var body_code := ""
	
	for node in shading_nodes:
		for template in node.get_requested_templates():
			if template.stage != GLSLCodeTemplate.Stage.FRAGMENT: continue
			if not graph_context.is_bind_active(node, template.bind): continue
			
			var args := args_builder.build_template_args(node, template, true)  # skip_eval=true
			body_code += template.template.format(args).strip_edges() + "\n"
	
	return body_code


func get_return_expression(node: NodeShading, input_index: int) -> String:
	return graph_context.build_input_expr(node, input_index, "output", true)


func make_function_name(node: NodeShading, prefix: String) -> String:
	if prefix == "":
		prefix = "eval"
	return "%s_%s" % [prefix, node.unique_id.replace("-", "_")]


func build_function_code(func_name: String, glsl_type: String, body: String, ret_expr: String) -> String:
	var template := """
{type} {name}(EvalCtx ctx, TransformCtx svCtx) {
{body}
    return ({ret});
}
"""
	return template.format({
		"type": glsl_type,
		"name": func_name,
		"body": body.indent("    "),
		"ret": ret_expr
	}).strip_edges()


func get_eval_template(code: String) -> GLSLCodeTemplate:
	return GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FUNCTIONS, code)


func apply_varying_replacements(code: String, deps: Array[GLSLEvalStruct.Dependency]) -> String:
	var repl := {}
	for dep in deps:
		match dep:
			GLSLEvalStruct.Dependency.GENERATED:
				repl["sv_generated"] = "ctx.generated"
			GLSLEvalStruct.Dependency.OBJECT:
				repl["sv_object"] = "ctx.object"
				repl["v_object"] = "ctx.object"
			GLSLEvalStruct.Dependency.CAMERA:
				repl["sv_view_pos"] = "ctx.camera"
			GLSLEvalStruct.Dependency.SCREEN_UV:
				repl["SCREEN_UV"] = "ctx.screen_uv"
			GLSLEvalStruct.Dependency.WORLD_POS:
				repl["sv_world_pos"] = "ctx.world_pos"
			GLSLEvalStruct.Dependency.WORLD_NORMAL:
				repl["sv_world_normal"] = "ctx.world_normal"
	return replace_identifiers(code, repl)


func replace_identifiers(code: String, repl: Dictionary) -> String:
	var out := code
	for key in repl.keys():
		var pattern := "\\b" + String(key) + "\\b"
		var rx := RegEx.new()
		if rx.compile(pattern) == OK:
			out = rx.sub(out, String(repl[key]), true)
		else:
			out = out.replace(String(key), String(repl[key]))
	return out


func preregister(node: NodeShading, request: GLSLEvalRequest) -> void:
	if request == null or request.bind == null:
		return
	
	var input_index: int = request.bind.input_socket_index
	if input_index < 0:
		return
	
	var func_name := make_function_name(node, request.eval_struct.glsl_function_name)
	graph_context.register_eval_call(node, input_index, func_name)

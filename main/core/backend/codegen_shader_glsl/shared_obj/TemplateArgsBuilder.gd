@tool
extends RefCounted
class_name TemplateArgsBuilder


var graph_context: GraphContext = null
var prefix: String

func _init(_graph_context: GraphContext, _prefix: String) -> void:
	graph_context = _graph_context
	prefix = _prefix


func build_template_args(node: NodeShading, template: GLSLCodeTemplate, skip_eval: bool = false) -> Dictionary:
	var args: Dictionary = {
		"uid": node.unique_id,
		"node": node.node_name
	}
	
	var bind := template.bind
	
	build_output_arg(args, node, bind)
	build_input_args(args, node, skip_eval)
	build_uniform_args(args, node)
	build_resource_uniform_args(args, node)
	build_shared_args(args, node)
	build_eval_args(args, node, bind)
	
	return args


func build_output_arg(args: Dictionary, node: NodeShading, bind) -> void:
	if bind == null or bind.output_socket_index < 0:
		return
	
	var node_id: String = graph_context.graph.node_id_by_node.get(node, "")
	var retarget_name := ""
	
	if graph_context.shared_collector != null:
		retarget_name = graph_context.get_retarget_name(node_id, bind.output_socket_index)
	
	if retarget_name != "":
		args["local_var"] = retarget_name
		return
	
	var output_name := graph_context.get_output_socket_name_by_index(node, bind.output_socket_index)
	if output_name != "":
		args["local_var"] = graph_context.get_output_var_name(node, output_name, prefix)


func build_input_args(args: Dictionary, node: NodeShading, skip_eval: bool = false) -> void:
	var inputs = node.get_input_sockets()
	
	for i in range(inputs.size()):
		var input_socket: InputSocket = inputs[i]
		var key := graph_context.normalize_key(input_socket.socket_name)
		args[key] = graph_context.build_input_expr(node, i, prefix, skip_eval)


func build_uniform_args(args: Dictionary, node: NodeShading) -> void:
	for uniform in node.get_requested_uniforms():
		if uniform == null: continue
	
		var key := graph_context.normalize_key(uniform.name)
		args[key] = graph_context.get_uniform_name(node, key)


func build_resource_uniform_args(args: Dictionary, node: NodeShading) -> void:
	for uniform in node.get_requested_resource_uniforms():
		if uniform == null: continue
	
		var key := graph_context.normalize_key(uniform.name)
		args[key] = graph_context.get_uniform_name(node, key)


func build_shared_args(args: Dictionary, node: NodeShading) -> void:
	for request in node.get_requested_shared_vars():
		if request == null: continue
		var shared_var: GLSLSharedVar = request.shared_var
	
		if shared_var == null and request.s_var >= 0 and graph_context.shared_collector != null:
			shared_var = graph_context.shared_collector.shared_vars.get_var(request.s_var)
	
		if shared_var == null: continue
		args[shared_var.glsl_name] = shared_var.glsl_name


func build_eval_args(args: Dictionary, node: NodeShading, bind) -> void:
	if bind == null:
		return
	
	var input_index: int = bind.input_socket_index
	if input_index < 0:
		return
	
	var fname := graph_context.get_eval_call(node, input_index)
	if fname != "":
		args["fname"] = fname

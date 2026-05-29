@tool
class_name Collector

var logger := GslLogger.get_logger()

var sub_render_mode_collector: RenderModeSubCollector = RenderModeSubCollector.new()
var sub_def_collector: DefineSubCollector = DefineSubCollector.new()
var sub_inc_collector: IncludeSubCollector = IncludeSubCollector.new()
var sub_shared_collector: SharedSubCollector = SharedSubCollector.new()
var sub_inst_uni_collector: InstanceUniformSubCollector = InstanceUniformSubCollector.new()
var sub_uniform_collector: UniformSubCollector = UniformSubCollector.new()
var sub_code_blocks_collector: CodeBlocksSubCollector = CodeBlocksSubCollector.new()
var sub_resource_uniform_collector: ResourceUniformSubCollector = ResourceUniformSubCollector.new()
var sub_eval_collector: EvalSubCollector = EvalSubCollector.new()



func configure(builder: ShaderBuilder, graph: Graph, shader_type: String = "spatial") -> void:
	var phase1_sub_collectors: Array[SubCollector] = [
		sub_render_mode_collector,
		sub_def_collector,
		sub_inc_collector,
		sub_shared_collector,
		sub_inst_uni_collector,
		sub_uniform_collector,
		sub_resource_uniform_collector,
	]
	var graph_context: GraphContext = GraphContext.new()
	graph_context.set_graph(graph)
	graph_context.set_shared_collector(sub_shared_collector)
	
	var execution_order: Array[NodeShading] = graph_context.get_shading_nodes_from_execution_order()
	
	var phase2_sub_collectors: Array[SubCollector] = [sub_code_blocks_collector, sub_eval_collector]
	
	reset_sub_collectors(phase1_sub_collectors)
	preregister_eval_calls(execution_order, graph_context)
	reset_sub_collectors(phase2_sub_collectors)
	
	
	
	sub_code_blocks_collector.set_graph_context(graph_context)
	sub_def_collector.set_graph_context(graph_context)
	sub_shared_collector.set_graph_context(graph_context)
	sub_inst_uni_collector.set_graph_context(graph_context)
	sub_eval_collector.set_graph_context(graph_context)
	
	builder.shader_type(shader_type)
	
	
	
	collect_and_apply(phase1_sub_collectors, execution_order, builder)
	collect_and_apply(phase2_sub_collectors, execution_order, builder)
	
	log_build_summary(shader_type, execution_order)


func reset_sub_collectors(sub_collectors: Array[SubCollector]) -> void:
	for sub_collector in sub_collectors:
		sub_collector.reset()


func collect_and_apply(sub_collectors: Array[SubCollector], execution_order: Array[NodeShading], builder: ShaderBuilder) -> void: 
	for node in execution_order:
		for sub_collector in sub_collectors:
			sub_collector.collect(node)
	
	for sub_collector in sub_collectors:
		sub_collector.apply(builder)


func preregister_eval_calls(execution_order: Array[NodeShading], graph_context: GraphContext) -> void:
	var eval_builder := EvalFunctionBuilder.new(graph_context)
	
	for node in execution_order:
		for request in node.get_requested_evals():
			eval_builder.preregister(node, request)


#region log
func log_node_report(node: NodeShading) -> void:
	var render_modes := node.get_requested_render_modes()
	var defines := node.get_requested_defines()
	var includes := node.get_requested_includes()
	var shared_vars := node.get_requested_shared_vars()
	var instance_uniforms := node.get_requested_instance_uniforms()
	var uniforms := node.get_requested_uniforms()
	var templates := node.get_requested_templates()
	
	logger.log_debug("\t Node report: %s" % node.node_name)
	logger.log_debug("\t sockets: in = %d, out = %d" % [node.get_input_sockets().size(),node.get_output_sockets().size()])
	logger.log_debug("\t\t render_modes (%d): %s" % [render_modes.size(), str(render_modes)])
	logger.log_debug("\t\t defines (%d): %s" % [defines.size(), str(defines)])
	logger.log_debug("\t\t includes (%d): %s" % [includes.size(), get_short_paths(includes)])
	logger.log_debug("\t\t shared_vars (%d): %s" % [shared_vars.size(), str(shared_vars)])
	logger.log_debug("\t\t instance_uniforms (%d): %s" % [instance_uniforms.size(), str(instance_uniforms)])
	logger.log_debug("\t\t uniforms (%d): %s" % [uniforms.size(), get_uniform_names(uniforms)])
	logger.log_debug("\t\t templates (%d)" % templates.size())


func log_build_summary(shader_type: String, execution_order: Array[NodeShading]) -> void:
	var node_names: Array[String] = []
	for node in execution_order:
		node_names.append(node.node_name)
	
	logger.log_info("\t Shader Summary:")
	logger.log_info("\t\t shader_type: %s" % shader_type)
	logger.log_info("\t\t nodes: %d" % execution_order.size())
	logger.log_info("\t\t execution_order: %s" % ", ".join(node_names))
	logger.log_info("\t\t render_modes: %d" % sub_render_mode_collector.get_block().size())
	logger.log_info("\t\t defines: %d" % sub_def_collector.get_block().size())
	logger.log_info("\t\t includes: %d" % sub_inc_collector.get_block().size())
	logger.log_info("\t\t shared_vars: %d" % sub_shared_collector.unique_shared_vars.size())
	logger.log_info("\t\t instance_uniforms: %d" % sub_inst_uni_collector.unique_instance_uniforms.size())
	logger.log_info("\t\t uniforms: %d" % sub_uniform_collector.uniform_block.size())
	logger.log_info("\t\t code_blocks: %d" % sub_code_blocks_collector.code_blocks.size())


func get_uniform_names(uniforms: Array[GLSLUniform]) -> String:
	var names: Array[String] = []
	
	for uniform in uniforms:
		if uniform == null: continue
		names.append(uniform.name)
	
	return str(names)


func get_short_paths(paths: Array[String]) -> String:
	var short_paths: Array[String] = []
	
	for path in paths:
		if path == "": continue
		short_paths.append(path.get_file())
	
	return str(short_paths)

#endregion

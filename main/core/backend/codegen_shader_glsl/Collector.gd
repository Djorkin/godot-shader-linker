@tool
class_name Collector

var logger := GslLogger.get_logger()


var EF_inst: EvalFunction = EvalFunction.new()


var sub_render_mode_collector: RenderModeSubCollector = RenderModeSubCollector.new()
var sub_def_collector: DefineSubCollector = DefineSubCollector.new()
var sub_inc_collector: IncludeSubCollector = IncludeSubCollector.new()
var sub_shared_collector: SharedSubCollector = SharedSubCollector.new()
var sub_inst_uni_collector: InstanceUniformSubCollector = InstanceUniformSubCollector.new()
var sub_uniform_collector: UniformSubCollector = UniformSubCollector.new()
var sub_code_blocks_collector: CodeBlocksSubCollector = CodeBlocksSubCollector.new()


func configure(builder: ShaderBuilder, graph: Graph, shader_type: String = "spatial") -> void:
	var sub_collectors: Array[SubCollector] = [
		sub_render_mode_collector,
		sub_def_collector,
		sub_inc_collector,
		sub_shared_collector,
		sub_inst_uni_collector,
		sub_uniform_collector,
		sub_code_blocks_collector
	]
	
	for sub_collector in sub_collectors:
		sub_collector.reset()

	sub_code_blocks_collector.set_graph(graph)
	builder.shader_type(shader_type)

	var execution_order: Array[NodeShading] = get_shading_nodes_from_execution_order(graph)

	#Если начнутся проблемы с производительностью распараллель это 
	for node in execution_order:
		logger.log_debug("	-> %s" % node.node_name)
		for sub_collector in sub_collectors:
			sub_collector.collect(node)
	
	for sub_collector in sub_collectors:
		sub_collector.apply(builder)

	#EF_inst.emit_all(builder, graph)


func get_shading_nodes_from_execution_order(graph: Graph) -> Array[NodeShading]:
	var shading_nodes: Array[NodeShading] = []
	if graph != null:
		var execution_order: Array[BaseNode] = graph.execution_order()
		for node in execution_order:
			if node is NodeShading:
				shading_nodes.append(node)

	return shading_nodes

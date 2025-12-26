@tool
class_name ShaderPipeline
extends RefCounted

signal builder_ready(builder)

var logger: GslLogger = GslLogger.get_logger()
var assembler: GraphAssembler = GraphAssembler.new()
var collector: Collector = Collector.new()
var builder: ShaderBuilder = ShaderBuilder.new()

func build_from_graph_data(data: Dictionary) -> ShaderBuilder:
	builder = ShaderBuilder.new()
	var graph: ModuleGraph = assembler.assemble(data)
	var modules: Array[BaseModule] = graph.modules
	builder.uniform_resources = graph.uniform_resource_paths.duplicate(true)

	collector.registered_modules.clear()
	for module in modules:
		if module != null:
			collector.register_module(module)
	collector.configure(builder)
	return builder

func data_transfer(data: Dictionary) -> void:
	var builder: ShaderBuilder = build_from_graph_data(data)
	if builder:
		builder_ready.emit(builder)



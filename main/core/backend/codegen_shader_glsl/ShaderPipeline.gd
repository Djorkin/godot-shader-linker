@tool
class_name ShaderPipeline
extends RefCounted

signal builder_ready(builder : ShaderBuilder)

var LR_inst: LibraryRegistry


func _init(reg: LibraryRegistry) -> void:
	LR_inst = reg


func data_transfer(data: Dictionary) -> void:
	var builder: ShaderBuilder = build_from_graph_data(data)
	if builder:
		builder_ready.emit(builder)


func build_from_graph_data(data: Dictionary) -> ShaderBuilder:
	var assembler: GraphAssembler = GraphAssembler.new()
	var collector: Collector = Collector.new()
	var builder: ShaderBuilder = ShaderBuilder.new()
	var result: GraphBuildResult = assembler.assemble(data, LR_inst)
	var graph: ModuleGraph = result.graph

	builder.uniform_resources = result.uniform_resource_paths.duplicate(true)
	collector.configure(builder, graph)
	return builder

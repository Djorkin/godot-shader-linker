@tool
class_name ShaderPipeline
extends RefCounted

signal builder_ready(builder : ShaderBuilder)

var LR_inst: LibraryRegistry


func _init(reg: LibraryRegistry) -> void:
	LR_inst = reg


func data_transfer(data: Dictionary) -> void:
	var builder: ShaderBuilder = build_from_data(data)
	if builder:
		builder_ready.emit(builder)


func build_from_data(data: Dictionary) -> ShaderBuilder:
	# backend
	var collector: Collector = Collector.new()
	var builder: ShaderBuilder = ShaderBuilder.new()
	# IR
	var assembler: GraphAssembler = GraphAssembler.new()
	var graph: Graph = assembler.assemble(data, LR_inst)
	# backend
	builder.uniform_resources = graph.uniform_resource_paths.duplicate(true)
	collector.configure(builder, graph)
	return builder

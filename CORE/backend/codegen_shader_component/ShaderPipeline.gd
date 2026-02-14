@tool
class_name ShaderPipeline
extends RefCounted

signal builder_ready(builder)

var Assembler_inst: GraphAssembler = GraphAssembler.new()
var Collector_inst: Collector = Collector.new()
var Builder_inst: ShaderBuilder = ShaderBuilder.new()
var Registry_inst: LibraryRegistry

func _init(reg: LibraryRegistry) -> void:
	Registry_inst = reg

func build_from_graph_data(data: Dictionary) -> ShaderBuilder:
	Builder_inst = ShaderBuilder.new()
	var graph: ModuleGraph = Assembler_inst.assemble(data, Registry_inst)
	var modules: Array[BaseModule] = graph.modules
	Builder_inst.uniform_resources = graph.uniform_resource_paths.duplicate(true)

	Collector_inst.registered_modules.clear()
	for module in modules:
		if module != null:
			Collector_inst.register_module(module)
	Collector_inst.configure(Builder_inst)
	return Builder_inst

func data_transfer(data: Dictionary) -> void:
	var Builder_inst: ShaderBuilder = build_from_graph_data(data)
	if Builder_inst:
		builder_ready.emit(Builder_inst)

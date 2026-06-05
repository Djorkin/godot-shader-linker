@tool
class_name ShaderPipeline
extends GSLPipeline


var lib := LibraryRegistry.new()


func _init() -> void:
	lib.load_libraries()


func build_from_data(data: Dictionary) -> GSLBuilder:
	var collector := ShaderCollector.new()
	var builder := ShaderBuilder.new()
	var assembler := GraphAssembler.new()
	var ctx := ShaderContext.new()
	
	var graph: Graph = assembler.assemble(data, lib)
	var root: BaseNode = graph.select_active_root()
	var active_subgraph: Graph = graph.upstream_subgraph(root)
	
	collector.setup(active_subgraph, ctx)
	collector.collect()
	collector.apply(builder)
	
	return builder

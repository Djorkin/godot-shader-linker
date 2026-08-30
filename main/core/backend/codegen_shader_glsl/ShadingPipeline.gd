@tool
class_name ShadingPipeline
extends GSLPipeline




func build_from_data(data: Dictionary) -> GSLBuilder:
	var graph: GSLGraph = create_graph_from_data(data)
	
	collect_fragments(graph)
	
	var builder := ShaderBuilder.new()
	
	return builder


func collect_fragments(graph: GSLGraph) -> void:
	var collector := Collector.new()
	collector.setup(graph)
	collector.collect()
	var assembler := ProgramAssembler.new()
	assembler.assemble(collector.sub.fragments_pool)

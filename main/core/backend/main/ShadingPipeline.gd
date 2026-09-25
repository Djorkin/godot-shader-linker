@tool
class_name ShadingPipeline
extends GSLPipeline




func build_from_data(data: Dictionary) -> GSLBuilder:
	var gir: GSLSocketGraph = create_gir_from_data(data)
	var pir_graph: Array[GSLBlock] = create_pir_from_gir(gir)
	var generator := GSLGenerator.new()
	var struct := GLSLStruct.new()
	generator.generate(pir_graph, struct)
	
	var builder := ShaderBuilder.new()
	builder.build_shader(struct)
	
	return builder




func create_gir_from_data(data: Dictionary) -> GSLSocketGraph:
	var assembler_gir := GraphAssembler.new()
	var graph: GSLSocketGraph = assembler_gir.assemble(data, lib)
	
	#var active_subgraph: GSLSocketGraph = graph.upstream_subgraph(graph.select_active_root())
	
	return graph


func create_pir_from_gir(_graph: GSLSocketGraph) -> Array[GSLBlock]:
	var assembler_pir := ProgramAssembler.new()
	var graph: Array[GSLBlock] = assembler_pir.assemble(_graph)
	
	return graph

@tool
class_name ShadingPipeline
extends GSLPipeline




func build_from_data(data: Dictionary) -> GSLBuilder:
	var gir: GSLSocketGraph = create_gir_from_data(data)
	var pir: Array[Vertex] = create_pir_from_gir(gir)
	var bir: Array[GSLBlock] = create_bir_from_pir(pir)
	
	var generator := GSLGenerator.new()
	var struct := GLSLStruct.new()
	
	generator.generate(bir, struct)
	
	var builder := ShaderBuilder.new()
	builder.build_shader(struct)
	
	return builder



func create_gir_from_data(data: Dictionary) -> GSLSocketGraph:
	var assembler_gir := GraphAssembler.new()
	var graph: GSLSocketGraph = assembler_gir.assemble(data, lib)
	
	#var active_subgraph: GSLSocketGraph = graph.upstream_subgraph(graph.select_active_root())
	
	return graph


func create_pir_from_gir(_graph: GSLSocketGraph) -> Array[Vertex]:
	var assembler_pir := ProgramAssembler.new()
	var pir: Array[Vertex] = assembler_pir.assemble(_graph)
	
	return pir


func create_bir_from_pir(pir: Array[Vertex]) -> Array[GSLBlock]:
	var assembler_bir := BlockAssembler.new()
	var bir: Array[GSLBlock] = assembler_bir.assemble(pir)
	
	return bir

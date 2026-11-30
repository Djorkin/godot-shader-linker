@tool
class_name ShadingPipeline
extends GSLPipeline




func build_from_data(data: Dictionary) -> GSLBuilder:
	var struct := GLSLStruct.new()
	var generator := GSLGenerator.new()
	var builder := ShaderBuilder.new()
	
	var gir: GSLSocketGraph = create_gir_from_data(data)
	var pir: Array[Vertex] = create_pir_from_gir(gir)
	var bir: Array[GSLBlock] = create_bir_from_pir(pir, struct.get_blocks())
	
	generator.generate(bir, struct)
	builder.build_shader(struct)
	
	return builder



func create_gir_from_data(data: Dictionary) -> GSLSocketGraph:
	var assembler_gir := GraphAssembler.new()
	var gir: GSLSocketGraph = assembler_gir.assemble(data, lib)
	
	#var active_subgraph: GSLSocketGraph = graph.upstream_subgraph(graph.select_active_root())
	
	return gir


func create_pir_from_gir(_graph: GSLSocketGraph) -> Array[Vertex]:
	var assembler_pir := ProgramAssembler.new()
	var pir: Array[Vertex] = assembler_pir.assemble(_graph)
	
	return pir


func create_bir_from_pir(pir: Array[Vertex], blocks: Array[GSLBlock]) -> Array[GSLBlock]:
	var assembler_bir := BlockAssembler.new()
	var bir: Array[GSLBlock] = assembler_bir.assemble(pir, blocks)
	
	return bir

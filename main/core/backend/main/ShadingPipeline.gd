@tool
class_name ShadingPipeline
extends GSLPipeline




func build_from_data(data: Dictionary) -> ShaderBuilder:
	var started := Time.get_ticks_usec()
	var struct := GLSLStruct.new(lib)
	var generator := GSLGenerator.new()
	var builder := ShaderBuilder.new()
	
	var gir_started := Time.get_ticks_usec()
	var gir: GSLSocketGraph = create_gir_from_data(data)
	var pir_started := Time.get_ticks_usec()
	var pir: GSLProgram = create_pir_from_gir(gir)
	var bir_started := Time.get_ticks_usec()
	var bir: Array[GSLBlock] = create_bir_from_pir(pir, struct.get_blocks())
	
	var glsl_started := Time.get_ticks_usec()
	generator.generate(bir, struct)
	builder.build_shader(struct)
	
	measure_time(gir_started, pir_started, bir_started, glsl_started, started)
	
	return builder



func create_gir_from_data(data: Dictionary) -> GSLSocketGraph:
	var assembler_gir := GraphAssembler.new()
	var gir: GSLSocketGraph = assembler_gir.assemble(data, lib)
	
	#var active_subgraph: GSLSocketGraph = graph.upstream_subgraph(graph.select_active_root())
	
	return gir


func create_pir_from_gir(_graph: GSLSocketGraph) -> GSLProgram:
	var assembler_pir := ProgramAssembler.new()
	var pir: GSLProgram = assembler_pir.assemble(_graph)
	GLSLSubgraphPass.new().extract(pir)
	
	return pir


func create_bir_from_pir(pir: GSLProgram, blocks: Array[GSLBlock]) -> Array[GSLBlock]:
	var assembler_bir := BlockAssembler.new()
	var bir: Array[GSLBlock] = assembler_bir.assemble(pir, blocks)
	
	return bir


func measure_time(gir_started: int, pir_started: int, bir_started: int, glsl_started: int, started: int) -> void:
	var finished := Time.get_ticks_usec()
	var total_ms := (finished - started) / 1000.0
	logger.log_info("Shader build → %.3f ms" % total_ms)
	if not logger.dump_enabled:
		return
	logger.dump_info("Shader generation: %.3f ms (setup %.3f, GIR %.3f, PIR %.3f, BIR %.3f, GLSL %.3f)" % [
		total_ms,
		(gir_started - started) / 1000.0,
		(pir_started - gir_started) / 1000.0,
		(bir_started - pir_started) / 1000.0,
		(glsl_started - bir_started) / 1000.0,
		(finished - glsl_started) / 1000.0,
	])

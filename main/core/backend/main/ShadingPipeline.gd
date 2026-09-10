@tool
class_name ShadingPipeline
extends GSLPipeline




func build_from_data(data: Dictionary) -> GSLBuilder:
	var graph: GSLSocketDAGGraph = create_gir_from_data(data)
	var pir_graph: GSLVertexDAGGraph = create_pir_from_gir(graph)
	
	var builder := ShaderBuilder.new()
	
	return builder

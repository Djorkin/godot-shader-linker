@tool
@abstract
class_name GSLPipeline
extends RefCounted

signal builder_ready(builder: GSLBuilder)

var lib := LibraryRegistry.new()


func _init() -> void:
	lib.load_libraries()


func data_transfer(data: Dictionary) -> void:
	var gsl_builder: GSLBuilder = build_from_data(data)
	if gsl_builder:
		builder_ready.emit(gsl_builder)


@abstract
func build_from_data(data: Dictionary) -> GSLBuilder


func create_gir_from_data(data: Dictionary) -> GSLSocketDAGGraph:
	var assembler_gir := GraphAssembler.new()
	var graph: GSLSocketDAGGraph = assembler_gir.assemble(data, lib)
	
	#var active_subgraph: GSLSocketDAGGraph = graph.upstream_subgraph(graph.select_active_root())
	
	return graph


func create_pir_from_gir(_graph: GSLSocketDAGGraph) -> GSLVertexDAGGraph:
	var assembler_pir := ProgramAssembler.new()
	var graph: GSLVertexDAGGraph = assembler_pir.assemble(_graph)
	
	return graph

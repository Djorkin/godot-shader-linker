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

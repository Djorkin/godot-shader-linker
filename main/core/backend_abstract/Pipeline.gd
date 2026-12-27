@tool
@abstract
class_name GSLPipeline
extends RefCounted

signal builder_ready(builder: ShaderBuilder)

var lib := LibraryRegistry.new()
var logger: GSLLogger = GSLLogger.get_logger()


func _init() -> void:
	lib.load_libraries()


func data_transfer(data: Dictionary) -> void:
	logger.begin_dump(str(data.get("material", "material")))
	logger.dump_info("Input data:" + GSLLogger.pretty_debug(data))
	var gsl_builder: ShaderBuilder = build_from_data(data)
	
	if gsl_builder:
		builder_ready.emit(gsl_builder)


@abstract
func build_from_data(data: Dictionary) -> ShaderBuilder

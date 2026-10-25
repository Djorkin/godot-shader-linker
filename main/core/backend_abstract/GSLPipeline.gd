@tool
@abstract
class_name GSLPipeline
extends RefCounted

signal builder_ready(builder: GSLBuilder)

var lib := LibraryRegistry.new()
var logger: GSLLogger = GSLLogger.get_logger()


func _init() -> void:
	lib.load_libraries()


func data_transfer(data: Dictionary) -> void:
	#region R-dump
	logger.begin_dump(str(data.get("material", "material")))
	logger.dump_info("Input data:" + GSLLogger.pretty_debug(data))
	#endregion
	var gsl_builder: GSLBuilder = build_from_data(data)
	
	if gsl_builder:
		builder_ready.emit(gsl_builder)


@abstract
func build_from_data(data: Dictionary) -> GSLBuilder

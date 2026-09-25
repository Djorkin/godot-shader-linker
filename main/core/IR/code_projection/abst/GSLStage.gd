@tool
@abstract
class_name GSLStage
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()


@abstract
func transform(pool: Array[Vertex]) -> Array[Vertex]



func debug(pool_in: Array[Vertex], pool_out: Array[Vertex]) -> void:
	logger.log_debug("\n-------------------------------------------------\n")
	logger.log_debug("in - out\n")
	for frag in pool_in.size():
		logger.log_debug("%s >> %s" % [pool_in[frag].get_script().get_global_name(), pool_out[frag].get_script().get_global_name()])
	
	logger.log_debug("\n-------------------------------------------------\n")

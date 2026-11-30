@tool 
extends RefCounted
class_name BlockAssembler

var logger: GSLLogger = GSLLogger.get_logger()


func assemble(pir: Array[Vertex], blocks: Array[GSLBlock]) -> Array[GSLBlock]:
	for block in blocks:
		block.capture(pir)
	
	return blocks

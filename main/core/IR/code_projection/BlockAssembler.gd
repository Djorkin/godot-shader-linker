@tool 
extends RefCounted
class_name BlockAssembler

var logger: GSLLogger = GSLLogger.get_logger()


func assemble(linearized_fragments: Array[GSLFragment], blocks: Array[GSLBlock]) -> Array[GSLBlock]:
	var pool := linearized_fragments.duplicate()
	for block in blocks:
		block.capture(pool)
	
	return blocks

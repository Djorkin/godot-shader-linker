@tool 
extends RefCounted
class_name BlockAssembler

var logger: GSLLogger = GSLLogger.get_logger()


func assemble(linearized_fragments: Array[GSLFragment], blocks: Array[GSLBlock]) -> Array[GSLBlock]:
	for block in blocks:
		block.capture(linearized_fragments)
	
	return blocks

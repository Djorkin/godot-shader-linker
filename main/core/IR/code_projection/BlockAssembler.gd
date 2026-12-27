@tool 
extends RefCounted
class_name BlockAssembler

var logger: GSLLogger = GSLLogger.get_logger()


func assemble(program: GSLProgram, blocks: Array[GSLBlock]) -> Array[GSLBlock]:
	var pool := program.roots.duplicate()
	
	for block in blocks:
		block.program = program
		block.capture(pool)
	
	return blocks

@tool 
extends RefCounted
class_name BlockAssembler

var logger: GSLLogger = GSLLogger.get_logger()

var blocks: Array[GSLBlock] = [
	IncBlock.new(),
	UniformBlock.new(),
	FragmentBlock.new()
]



func assemble(pir: Array[Vertex]) -> Array[GSLBlock]:
	var blocker := GSLFragmentBlocker.new()
	var bir: Array[GSLBlock] = blocker.build_blocks(blocks, pir)
	
	return bir
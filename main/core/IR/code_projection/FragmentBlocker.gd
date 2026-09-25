@tool 
extends RefCounted
class_name GSLFragmentBlocker






func build_blocks(backend_blocks: Array, frag_pool: Array[Vertex]) -> Array[GSLBlock]:
	
	for block in backend_blocks:
		block.capture(frag_pool)
	
	return backend_blocks

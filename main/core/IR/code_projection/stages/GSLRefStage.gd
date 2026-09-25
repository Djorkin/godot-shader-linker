@tool
extends GSLStage
class_name GSLRefStage





func transform(pool: Array[Vertex]) -> Array[Vertex]:
	var transformed_pool: Array[Vertex] = []
	
	for frag in pool: 
		if frag is GSLOperation:
			transform_operation(frag)
			transformed_pool.append(frag)
			continue
		
		if frag is not GSLRef:
			transformed_pool.append(frag)
			continue
		
		frag = reveal_reference(frag)
		transformed_pool.append(frag)
	
	debug(pool, transformed_pool)
	return transformed_pool


func reveal_reference(ref: GSLRef) -> GSLFragment:
	var source := ref.source
	
	while source is GSLRef:
		source = source.source
	
	if source is Socket:
		source = source.source
	
	return source


func transform_operation(operation: GSLOperation) -> void:
	var children := operation.get_children()
	
	for i in children.size():
		var child := children[i]
		
		if child is GSLRef:
			child = reveal_reference(child)
		
		if child is Socket:
			child = child.source
		
		if child is GSLOperation:
			transform_operation(child)
		
		operation.set_child(i, child)

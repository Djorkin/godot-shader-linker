@tool
extends GSLStage
class_name GSLDefStage




func transform(pool: Array[Vertex]) -> Array[Vertex]:
	var transformed_pool: Array[Vertex] = []
	
	for frag in pool: 
		if frag is GSLOperation:
			transform_operation(frag)
			transformed_pool.append(frag)
			continue
		
		transformed_pool.append(frag)
	
	debug(pool, transformed_pool)
	return transformed_pool


func transform_operation(operation: GSLOperation) -> void:
	for i in operation.get_children().size():
		var child := operation.get_children()[i]
		
		if child is GSLOperation:
			transform_operation(child)
		
		operation.get_children()[i] = child

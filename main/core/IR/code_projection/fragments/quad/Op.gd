@tool 
@abstract
class_name GSLOperation
extends GSLFragment



@abstract
func get_children() -> Array[GSLFragment]


func recurse(refunc: Callable) -> void:
	refunc.call(self)
	
	for child in get_children():
		child.recurse(refunc)


@abstract
func with_children(children: Array[GSLFragment]) -> GSLOperation


func copy_identity_to(operation: GSLOperation) -> GSLOperation:
	operation.set_id(get_id())
	operation.set_owner_node_id(owner_node_id)
	return operation

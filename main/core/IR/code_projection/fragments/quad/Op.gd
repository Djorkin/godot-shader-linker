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

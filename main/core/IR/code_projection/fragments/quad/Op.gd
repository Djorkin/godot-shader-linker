@tool 
@abstract
class_name GSLOperation
extends ModuleFragment



@abstract
func get_children() -> Array[ModuleFragment]


func recurse(refunc: Callable) -> void:
	refunc.call(self)
	
	for child in get_children():
		child.recurse(refunc)

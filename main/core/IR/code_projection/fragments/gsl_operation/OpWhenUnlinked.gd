@tool
extends GSLOperation
## Условие относится к одному использованию ссылки в выражении.
class_name OpWhenUnlinked

var input_ref: GSLRef
var fallback: GSLFragment


func _init(ref: GSLRef, expression: GSLFragment) -> void:
	input_ref = ref
	fallback = expression


func get_children() -> Array[GSLFragment]:
	return [input_ref, fallback]


func get_dependencies() -> Array[GSLFragment]:
	return get_children()


func with_children(children: Array[GSLFragment]) -> GSLOperation:
	return copy_identity_to(OpWhenUnlinked.new(children[0] as GSLRef, children[1]))

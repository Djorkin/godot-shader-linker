@tool
extends GSLRef
class_name RefUnlinked

var fallback: GSLFragment


func _init(_source: GSLRef, _fallback: GSLFragment) -> void:
	super(_source)
	fallback = _fallback


func get_children() -> Array[GSLFragment]:
	return [source, fallback]


func get_dependencies() -> Array[GSLFragment]:
	return get_children()


func with_children(children: Array[GSLFragment]) -> GSLFragment:
	return copy_identity_to(RefUnlinked.new(children[0], children[1]))

@tool 
extends Vertex
class_name FragmentBlock



var block_fragments: Array[GSLFragment] = []


func _init(typed_frag: Array[GSLFragment]) -> void:
	block_fragments = typed_frag

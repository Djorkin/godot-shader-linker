@tool
class_name InputSocket
extends GSLSocket

var value: Variant


func replace_socket_value(new_value: Variant) -> void:
	value = new_value


func when_unlinked_(frag: GSLFragment) -> GSLFragment:
	source = frag
	return self

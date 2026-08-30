@tool
@abstract
class_name GSLFragment
extends RefCounted



var mark := NodeMark.new()
var bind: SocketBind 


func bind_to_socket(
		input_socket_index: int = SocketBind.ANY_SOCKET,
		is_input_active: bool = true,
		output_socket_index: int = SocketBind.ANY_SOCKET,
		is_output_active: bool = true
		) -> GSLFragment:
	
	bind = SocketBind.new()
	
	bind.input_socket_index = input_socket_index
	bind.input_active = is_input_active
	
	bind.output_socket_index = output_socket_index
	bind.output_active = is_output_active
	
	return self


## Hook called during recursive traversal of fragment trees. (e.g., GSLOperation)
func recurse(refunc: Callable) -> void:
	refunc.call(self)

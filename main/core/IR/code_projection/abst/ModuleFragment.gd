@tool
@abstract
class_name ModuleFragment
extends RefCounted



var mark := NodeMark.new()
var bind: SocketBind
var stage: int = -1

func bind_to_socket(
		input_socket_index: int = SocketBind.ANY_SOCKET,
		is_input_active: bool = true,
		output_socket_index: int = SocketBind.ANY_SOCKET,
		is_output_active: bool = true
		) -> ModuleFragment:
	
	bind = SocketBind.new()
	
	bind.input_socket_index = input_socket_index
	bind.input_active = is_input_active
	
	bind.output_socket_index = output_socket_index
	bind.output_active = is_output_active
	
	return self


func recurse(refunc: Callable) -> void:
	refunc.call(self)

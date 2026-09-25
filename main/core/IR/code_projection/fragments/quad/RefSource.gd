@tool
class_name GSLRef
extends GSLFragment

var source: GSLFragment

var bind: SocketBind 


func _init(_source: GSLFragment) -> void:
	super()
	source = _source


func bind_to_socket(
		input_socket_index: int = SocketBind.ANY_SOCKET,
		is_input_active: bool = true,
		output_socket_index: int = SocketBind.ANY_SOCKET,
		is_output_active: bool = true
		) -> GSLRef:
	
	bind = SocketBind.new()
	
	bind.input_socket_index = input_socket_index
	bind.input_active = is_input_active
	
	bind.output_socket_index = output_socket_index
	bind.output_active = is_output_active
	
	return self


func convert_into_evaluation() -> String:
	return source.convert_into_evaluation()

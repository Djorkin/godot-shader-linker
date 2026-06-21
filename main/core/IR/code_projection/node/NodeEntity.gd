@tool
@abstract
class_name NodeEntity
extends RefCounted

var bind: SocketBind
var mark: NodeMark


func bind_to_socket(
		input_socket_index: int = SocketBind.ANY_SOCKET,
		is_input_active: bool = true,
		output_socket_index: int = SocketBind.ANY_SOCKET,
		is_output_active: bool = true
		) -> Variant:
	
	bind = SocketBind.new()
	
	bind.input_socket_index = input_socket_index
	bind.input_active = is_input_active
	
	bind.output_socket_index = output_socket_index
	bind.output_active = is_output_active
	
	return self


func set_mark(_mark: NodeMark) -> void: 
	mark = _mark

## -> node_id:key
func get_mark_key() -> String:
	return "%s:%s" % [mark.node_id, mark.key]

func get_entity_key() -> String:
	return str(get_instance_id())

func get_hash_key() -> Variant:
	return null

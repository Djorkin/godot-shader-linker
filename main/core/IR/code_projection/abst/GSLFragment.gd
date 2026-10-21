@tool
@abstract
class_name GSLFragment
extends Vertex

var owner_node_id: String = ""
var socket_bind: SocketBind = null


func bind_to_socket(
	input_socket_index: int = SocketBind.ANY_SOCKET, 
	input_active: bool = true,
	output_socket_index: int = SocketBind.ANY_SOCKET, 
	output_active: bool = true
	)-> GSLFragment:
	
	socket_bind = SocketBind.new()
	
	socket_bind.input_socket_index = input_socket_index
	socket_bind.output_socket_index = output_socket_index
	socket_bind.input_active = input_active
	socket_bind.output_active = output_active
	return self



func set_owner_node_id(node_id: String) -> void:
	owner_node_id = node_id


func build_edges(graph: GenericGraph) -> void:
	# Переопределяемый метод для построения рёбер в локальном графе
	pass

## Хук для рекурсивных вызовов по дереву(нужно для фрагментов "операций")
func recurse(refunc: Callable) -> void:
	refunc.call(self)


func convert_into_declaration() -> String:
	# Переопределяемый метод для конвертации фрагмента в кодовую строку
	return "null %s %s" % [get_script().get_global_name(), get_id()]


func convert_into_evaluation() -> String:
	# Переопределяемый метод для конвертации фрагмента в кодовую строку
	return "null %s %s" % [get_script().get_global_name(), get_id()]


func get_dependencies() -> Array[GSLFragment]:
	return []

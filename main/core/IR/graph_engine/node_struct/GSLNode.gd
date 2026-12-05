@tool
@abstract
class_name GSLNode
extends Vertex

signal request_rebuild(node: GSLNode)

var node_name: String = "Unnamed"
var registry : LibraryRegistry
var node_selector: GSLNodeSelector

# Страховка от накопительного эффекта состояний
var _is_setup_done_interface := false 
var _is_setup_done_eval_graph := false 

var input_sockets: Array[InputSocket] = []
var output_sockets: Array[OutputSocket] = []

var input_by_name: Dictionary[StringName, InputSocket] = {}
var output_by_name: Dictionary[StringName, OutputSocket] = {}

@abstract
func node_interface()

@abstract
func eval_graph()


func select() -> GSLNodeSelector:
	return null


func selector_(key: StringName, default_value: int, options: Array[SelectorOption]) -> GSLNodeSelector:
	return GSLNodeSelector.new(key, default_value, options)


func option_(value: int, label: String, script: GDScript) -> SelectorOption:
	return SelectorOption.new(value, label, script)


func ensure_setup_interface() -> void:
	if not _is_setup_done_interface:
		set_node_name()
		node_interface()
		_is_setup_done_interface = true


func ensure_setup_eval_graph() -> void: 
	if not _is_setup_done_eval_graph:
		eval_graph()
		_is_setup_done_eval_graph = true


func set_registry(_registry: LibraryRegistry) -> void: 
	registry = _registry


func set_node_name(name: String = "") -> void:
	if name == "": 
		node_name = self.get_script().get_global_name()
	else:
		node_name = name


func create_socket(socket: GSLSocket) -> void:
	if socket is InputSocket:
		input_sockets.append(socket)
		input_by_name[socket.get_name()] = socket
	if socket is OutputSocket:
		output_sockets.append(socket)
		output_by_name[socket.get_name()] = socket


func create_in_socket(source: GSLDefinition) -> void:
	var socket := InputSocket.new(source)
	create_socket(socket)


func create_out_socket(source: GSLDefinition) -> void:
	var socket := OutputSocket.new(source)
	create_socket(socket)


func get_node_name() -> String:
	return node_name


func get_input_socket_by_name(name: StringName) -> InputSocket:
	return input_by_name.get(name)


func get_input_socket_by_index(index: int) -> InputSocket:
	return input_sockets[index]


func get_output_socket_by_name(name: StringName) -> OutputSocket:
	return output_by_name.get(name)


func get_output_socket_by_index(index: int) -> OutputSocket:
	return output_sockets[index]


func get_input_sockets() -> Array[InputSocket]:
	return input_sockets


func get_output_sockets() -> Array[OutputSocket]:
	return output_sockets


func need_rebuild() -> void:
	request_rebuild.emit(self)


func rebuild():
	input_sockets.clear()
	output_sockets.clear()
	_is_setup_done_interface = false 
	ensure_setup_interface()
	
	_is_setup_done_eval_graph = false 
	ensure_setup_eval_graph()

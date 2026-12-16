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

var frag_counter: int = 0
var instance_space: Dictionary[String, GSLFragment] = {}


@abstract
func node_interface() -> Array[GSLSocket]


func set_registry(_registry: LibraryRegistry) -> void: 
	registry = _registry


func set_node_name(name: String = "") -> void:
	if name == "": 
		node_name = self.get_script().get_global_name()
	else:
		node_name = name


func interface_(...sockets: Array) -> Array[GSLSocket]:
	var result: Array[GSLSocket] = []
	result.assign(sockets)
	
	return result


func ensure_setup_interface() -> void:
	if not _is_setup_done_interface:
		set_node_name()
		
		for socket in node_interface():
			register_socket(socket)
		
		_is_setup_done_interface = true


func select() -> GSLNodeSelector:
	return null


func selector_(key: StringName, default_value: int, options: Array[SelectorOption]) -> GSLNodeSelector:
	return GSLNodeSelector.new(key, default_value, options)


func option_(value: int, label: String, script: GDScript) -> SelectorOption:
	return SelectorOption.new(value, label, script)


func register_socket(socket: GSLSocket) -> void:
	if instance_space.get(socket.get_id()) == socket:
		return
	
	add_vertex(socket)
	add_vertex(socket.source)
	
	if socket is InputSocket:
		input_sockets.append(socket)
		input_by_name[socket.get_name()] = socket
	
	if socket is OutputSocket:
		output_sockets.append(socket)
		output_by_name[socket.get_name()] = socket


func create_in_socket(source: GSLDefinition) -> InputSocket:
	return InputSocket.new(source)


func create_out_socket(source: GSLDefinition) -> OutputSocket:
	return OutputSocket.new(source)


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
	frag_counter = 0
	
	instance_space.clear()
	input_sockets.clear()
	output_sockets.clear()
	input_by_name.clear()
	output_by_name.clear()
	
	_is_setup_done_interface = false 
	ensure_setup_interface()


func stamp(frag: GSLFragment) -> void:
	frag.set_owner_node_id(get_id())
	frag_counter += 1
	frag.set_id("%s/%d" % [get_id(), frag_counter])


func add_vertex(frag: GSLFragment) -> void:
	if instance_space.get(frag.get_id()) == frag:
		return
	
	stamp(frag)
	instance_space[frag.get_id()] = frag
	
	for child in frag.get_children():
		add_vertex(child)

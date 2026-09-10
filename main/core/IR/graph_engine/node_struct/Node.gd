@tool
@abstract
class_name GSLNode
extends Vertex

signal request_rebuild(node: GSLNode)

var node_name: String = "Unnamed"
var registry : LibraryRegistry

var _is_setup_done := false # Страховка от накопительного эффекта состояний 

var input_sockets: Array[InputSocket] = []
var output_sockets: Array[OutputSocket] = []

var input_definitions: Dictionary[StringName, GSLDefinition] = {}
var output_definitions: Dictionary[StringName, GSLDefinition] = {}

@abstract
func node_interface()

@abstract
func eval_graph_declaration()


func ensure_setup() -> void:
	if not _is_setup_done:
		set_node_name()
		node_interface()
		eval_graph_declaration()
		_is_setup_done = true


func set_registry(_registry: LibraryRegistry) -> void: 
	registry = _registry


func set_node_name(name: String = "") -> void:
	if name == "": 
		node_name = self.get_script().get_global_name()
	else:
		node_name = name


func create_socket(socket: Socket) -> void:
	if socket is InputSocket:
		input_sockets.append(socket)
	if socket is OutputSocket:
		output_sockets.append(socket)


func create_in_socket(
	socket_name: StringName, 
	type: Socket.Type, 
	default: Variant = null,
	socket_semantic: Socket.Semantic = Socket.Semantic.NONE
	) -> void:
	
	var socket := InputSocket.new(socket_name, type, default, socket_semantic)
	input_sockets.append(socket)
	input_definitions[socket.name] = socket


func create_out_socket(
	socket_name: StringName, 
	type: Socket.Type, 
	socket_semantic: Socket.Semantic = Socket.Semantic.NONE
	) -> void:
	
	var socket := OutputSocket.new(socket_name, type, socket_semantic)
	output_sockets.append(socket)
	output_definitions[socket.name] = socket



func get_node_name() -> String:
	return node_name


func get_input_sockets() -> Array[InputSocket]:
	return input_sockets


func get_output_sockets() -> Array[OutputSocket]:
	return output_sockets


func is_root_node() -> bool:
	return false


func need_rebuild() -> void:
	request_rebuild.emit(self)


func rebuild():
	input_sockets.clear()
	output_sockets.clear()
	_is_setup_done = false
	ensure_setup()

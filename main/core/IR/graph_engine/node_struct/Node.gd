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
var params: Array = [] # Заготовка под UI

@abstract
func graph_interface()

@abstract
func build()


func _init() -> void:
	id = generate_uuid()


func ensure_setup() -> void:
	if not _is_setup_done:
		graph_interface()
		build()
		_is_setup_done = true


func set_registry(_registry: LibraryRegistry) -> void: 
	registry = _registry


func set_node_name(name: String) -> void: 
	node_name = name


func get_node_name() -> String:
	return node_name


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


func create_out_socket(
	socket_name: StringName, 
	type: Socket.Type, 
	socket_semantic: Socket.Semantic = Socket.Semantic.NONE
	) -> void:
	
	var socket := OutputSocket.new(socket_name, type, socket_semantic)
	output_sockets.append(socket)


# На текущий момент заглушка
func create_param(param_name: String = "") -> void: 
	params.append(param_name)


func get_input_sockets() -> Array[InputSocket]:
	return input_sockets


func get_output_sockets() -> Array[OutputSocket]:
	return output_sockets

# С очень маленькой вероятностью может создать коллизию
# TODO: Перейти на более детерминированный подход
func generate_uuid() -> String:
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	return "%08x" % rng.randi()


func is_root_node() -> bool:
	return false


func need_rebuild() -> void:
	request_rebuild.emit(self)


func rebuild():
	input_sockets.clear()
	output_sockets.clear()
	_is_setup_done = false
	ensure_setup()

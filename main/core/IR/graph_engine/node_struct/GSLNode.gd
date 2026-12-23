@tool
@abstract
class_name GSLNode
extends Vertex

signal request_rebuild(node: GSLNode)

var logger: GSLLogger = GSLLogger.get_logger()

var node_name: String = "Unnamed"
var registry : LibraryRegistry

var node_parameters: Dictionary[StringName, GSLParameter] = {}
var node_interface: GSLNodeInterface

var frag_counter: int = 0


func parameters() -> Array[GSLParameter]:
	return []


func param_(key: StringName, default_value: Variant) -> GSLParameter:
	return GSLParameter.new(key, default_value)


func setup_parameters(params: Dictionary) -> void:
	node_parameters.clear()
	for parameter in parameters():
		var key := parameter.name
		var requested: Variant = params.get(key, params.get(String(key).to_snake_case(), parameter.value))
		parameter.replace_value(requested)
		node_parameters[key] = parameter


func get_param(key: StringName) -> Variant:
	return node_parameters[key].value


@abstract
func interface() -> GSLNodeInterface


func interface_(...sockets: Array) -> GSLNodeInterface:
	var result: Array[GSLSocket] = []
	result.assign(sockets)
	
	return GSLNodeInterface.new(result)


func setup_interface(params: Dictionary = {}) -> void:
	if node_interface != null:
		return
	
	if node_parameters.is_empty():
		setup_parameters(params)
	
	node_interface = interface()
	
	for socket in node_interface.get_sockets():
		stamp(socket)


func input_(type: GSLDefinition.Type, name: StringName, value: Variant = null, semantic := GSLDefinition.Semantic.NONE) -> InputSocket:
	var socket := InputSocket.new(type, name, semantic)
	socket.value = value
	return socket


func output_(type: GSLDefinition.Type, name: StringName, semantic := GSLDefinition.Semantic.NONE) -> OutputSocket:
	return OutputSocket.new(type, name, semantic)


func set_node_name(name: String = "") -> void:
	if name == "":
		node_name = self.get_script().get_global_name()
	else:
		node_name = name


func get_node_name() -> String:
	return node_name


func stamp(frag: GSLFragment) -> void:
	if not frag.get_id().is_empty():
		return
	
	frag.set_owner_node_id(get_id())
	frag_counter += 1
	frag.set_id("%s/%d" % [get_id(), frag_counter])
	
	for child in frag.get_children():
		stamp(child)


func need_rebuild() -> void:
	request_rebuild.emit(self)


func rebuild() -> void:
	frag_counter = 0
	node_interface = null
	setup_interface()

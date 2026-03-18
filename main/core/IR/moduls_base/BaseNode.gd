@tool
@abstract
class_name BaseNode
extends Resource

var node_name: String = "Unnamed"
var registry : LibraryRegistry

var unique_id: String
var input_sockets: Array[InputSocket] = []
var output_sockets: Array[OutputSocket] = []



func _init() -> void:
	unique_id = generate_uuid()


## Инъекция приходит из GraphAssembler
func set_registry(_registry: LibraryRegistry) -> void: 
	registry = _registry


func get_input_sockets() -> Array[InputSocket]:
	return input_sockets


func get_output_sockets() -> Array[OutputSocket]:
	return output_sockets


func get_output_vars() -> Dictionary:
	var outputs = {}
	for socket in get_output_sockets():
		outputs[socket.socket_name] = "output_%s_%s" % [unique_id.replace("-", "_"), socket.socket_name.to_lower()]
	return outputs


func get_prefixed_name(param: String) -> String:
	return "u_%s_%s" % [unique_id.replace("-", "_"), param]


func generate_uuid() -> String:
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	return "%08x" % rng.randi()

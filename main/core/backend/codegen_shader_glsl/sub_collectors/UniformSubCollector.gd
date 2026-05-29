@tool
extends SubCollector
class_name UniformSubCollector

var logger: GslLogger = GslLogger.get_logger()
var uniform_block: Array[GLSLUniform] = []



func apply(builder: ShaderBuilder) -> void:
	for uniform in uniform_block:
		if uniform == null: continue
	
		builder.add_uniform(uniform)


func collect(node: NodeShading) -> void:
	collect_requested_uniforms(node)
	for socket in node.get_input_sockets():
		collect_socket_uniform(node, socket)


func collect_socket_uniform(node: NodeShading, socket: InputSocket) -> void:
	if socket == null:
		return
	
	if not should_create_uniform_from_socket(socket):
		return
	
	var uniform_key := normalize_socket_name(socket.socket_name)
	var uniform_name := get_uniform_name(node, uniform_key)
	
	var default_value = socket.default
	var override_value = node.get_uniform_override(uniform_key)
	if override_value != null:
		default_value = override_value
	
	var uniform_hint = GLSLUniform.Hint.NONE
	var uniform_hint_params = null
	
	if socket.uniform_hint != GLSLUniform.Hint.NONE:
		uniform_hint = socket.uniform_hint
		uniform_hint_params = socket.uniform_hint_params
	
	var uniform := GLSLUniform.new(socket.type, uniform_name, default_value, uniform_hint, uniform_hint_params)
	
	uniform_block.append(uniform)


func collect_requested_uniforms(node: NodeShading) -> void:
	for uniform in node.get_requested_uniforms():
		if uniform == null: continue
	
		var uniform_key := normalize_socket_name(uniform.name)
		var uniform_name := get_uniform_name(node, uniform_key)
	
		var default_value = uniform.default_value
		var override_value = node.get_uniform_override(uniform_key)
		if override_value != null:
			default_value = override_value

	
		uniform_block.append(
			GLSLUniform.new(
				uniform.type,
				uniform_name,
				default_value,
				uniform.hint,
				uniform.hint_params
			)
		)


func should_create_uniform_from_socket(socket: InputSocket) -> bool:
	match socket.type:
		Socket.Type.SHADER:
			return false
		_:
			return true


func normalize_socket_name(socket_name: String) -> String:
	return socket_name.to_lower().replace(" ", "_")


func get_uniform_name(node: BaseNode, key: String) -> String:
	return "u_%s_%s" % [node.unique_id.replace("-", "_"), key]


func reset() -> void:
	uniform_block.clear()

@tool
class_name InputSocket
extends Socket


var default: Variant
var uniform_hint: GLSLUniform.Hint 
var uniform_hint_params: Variant


func _init(
	_socket_name: StringName, 
	_type: Socket.Type, 
	_default: Variant = null,
	_socket_semantic: Socket.Semantic = Socket.Semantic.NONE
	) -> void:
	
	socket_name = _socket_name
	type = _type
	socket_semantic = _socket_semantic
	default = _default


func to_uniform() -> Dictionary:
	return {"type": get_type_name(), "default": default}


func with_uniform_hint(_hint: GLSLUniform.Hint = GLSLUniform.Hint.NONE, _params = null) -> InputSocket:
	uniform_hint = _hint
	uniform_hint_params = _params
	return self
